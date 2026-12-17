/* =============================================================================
   Reports That Became Slower
   -----------------------------------------------------------------------------
   Compares the median run time of every report in the last @DaysBack days with
   the same number of days before it, and shows which part became slower: data
   retrieval, processing or rendering. The median is used because one very slow
   run would distort an average.

   Run against : the Report Server catalog database (default: ReportServer)
   Requires    : read access (db_datareader) on that database
   ============================================================================= */

DECLARE @DaysBack      INT = 14;
DECLARE @MinExecutions INT = 10;    -- Ignore reports with fewer runs in either period
DECLARE @MinSeconds    INT = 2;     -- Ignore reports that are still faster than this

DECLARE @PeriodStart DATETIME = DATEADD(DAY, -@DaysBack, GETDATE());
DECLARE @From        DATETIME = DATEADD(DAY, -2 * @DaysBack, GETDATE());
-- First log row of the period: keeps the query fast when the log has millions of rows (FORCESEEK = use the index on TimeStart)
DECLARE @FromId      BIGINT   = (SELECT MIN(LogEntryId) FROM dbo.ExecutionLogStorage WITH (NOLOCK, FORCESEEK) WHERE TimeStart >= @From);

WITH Executions AS
(
    SELECT
         E.ReportID
        ,CASE WHEN E.TimeStart >= @PeriodStart THEN 1 ELSE 0 END AS IsCurrent
        ,CAST(E.TimeDataRetrieval AS BIGINT)                     AS DataMs
        ,CAST(E.TimeProcessing    AS BIGINT)                     AS ProcessingMs
        ,CAST(E.TimeRendering     AS BIGINT)                     AS RenderingMs
        ,CAST(E.TimeDataRetrieval AS BIGINT) + E.TimeProcessing + E.TimeRendering AS TotalMs
        ,E.[RowCount]                                            AS RowCnt
    FROM dbo.ExecutionLogStorage AS E WITH (NOLOCK)
    WHERE E.LogEntryId  >= @FromId
      AND E.TimeStart   >= @From
      AND E.[Status]     = 'rsSuccess'
      AND E.ReportAction = 1             -- Render: viewing or exporting the report
      AND E.[Source]     = 1             -- Live: the data was really queried, not taken from cache or session
),
Ranked AS
(
    SELECT
         *
        ,ROW_NUMBER() OVER (PARTITION BY ReportID, IsCurrent ORDER BY TotalMs) AS Rn
        ,COUNT(*)     OVER (PARTITION BY ReportID, IsCurrent)                  AS Cnt
    FROM Executions
),
PerPeriod AS
(
    SELECT
         ReportID
        ,IsCurrent
        ,COUNT(*)                                        AS Runs
        ,MIN(CASE WHEN Rn >= 0.5 * Cnt THEN TotalMs END) AS P50
        ,AVG(DataMs)                                     AS DataMs
        ,AVG(ProcessingMs)                               AS ProcessingMs
        ,AVG(RenderingMs)                                AS RenderingMs
        ,AVG(RowCnt)                                     AS AvgRows
    FROM Ranked
    GROUP BY ReportID, IsCurrent
)
SELECT
     C.[Name]                                                               AS [Report Name]
    ,C.[Path]                                                               AS [Report Path]
    ,B.Runs                                                                 AS [Runs Before]
    ,N.Runs                                                                 AS [Runs Now]
    ,CAST(B.P50 / 1000.0 AS DECIMAL(12,1))                                  AS [Median Before (sec)]
    ,CAST(N.P50 / 1000.0 AS DECIMAL(12,1))                                  AS [Median Now (sec)]
    ,CAST(100.0 * (N.P50 - B.P50) / NULLIF(B.P50, 0) AS DECIMAL(12,1))      AS [Change %]
    ,CAST((N.DataMs       - B.DataMs)       / 1000.0 AS DECIMAL(12,1))      AS [Avg Data Retrieval Change (sec)]
    ,CAST((N.ProcessingMs - B.ProcessingMs) / 1000.0 AS DECIMAL(12,1))      AS [Avg Processing Change (sec)]
    ,CAST((N.RenderingMs  - B.RenderingMs)  / 1000.0 AS DECIMAL(12,1))      AS [Avg Rendering Change (sec)]
    ,B.AvgRows                                                              AS [Avg Rows Before]
    ,N.AvgRows                                                              AS [Avg Rows Now]           -- Many more rows: the data grew or the filters changed
    ,CAST(C.ModifiedDate AS SMALLDATETIME)                                  AS [Report Modified]        -- Was the report changed in this period?
FROM PerPeriod     AS N
JOIN PerPeriod     AS B ON B.ReportID = N.ReportID AND B.IsCurrent = 0
JOIN dbo.[Catalog] AS C ON C.ItemID   = N.ReportID
WHERE N.IsCurrent = 1
  AND N.Runs     >= @MinExecutions
  AND B.Runs     >= @MinExecutions
  AND N.P50      >= @MinSeconds * 1000
  AND N.P50      >  B.P50
ORDER BY (N.P50 - B.P50) * N.Runs DESC;            -- Extra waiting time of all runs together
