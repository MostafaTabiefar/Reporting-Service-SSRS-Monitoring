/* =============================================================================
   Resource-Consuming SSRS Reports (slow reports)
   -----------------------------------------------------------------------------
   Ranks reports by their average load time over the last @DaysBack days and
   shows where the time is spent (data retrieval, processing or rendering) and
   how many rows they return on average.
   Use it to find the reports that put the most load on the Report Server and
   on their data sources.

   Run against : the Report Server catalog database (default: ReportServer)
   Requires    : read access (db_datareader) on that database
   Feeds page  : "Reports Detail" (Median Returned Rows, Median Loading Duration)
   ============================================================================= */

DECLARE @DaysBack INT = 30;   -- Period to analyse

SELECT
     C.[Name]                                                       AS [Report Name]
    ,C.[Path]                                                       AS [Report Path]
    ,COUNT(*)                                                       AS [Executions]
    ,CAST(AVG(CAST(E.TimeDataRetrieval AS BIGINT)
            + CAST(E.TimeProcessing    AS BIGINT)
            + CAST(E.TimeRendering     AS BIGINT)) / 1000.0
          AS DECIMAL(12,1))                                         AS [Avg Load Time (sec)]
    ,CAST(AVG(CAST(E.TimeDataRetrieval AS BIGINT)) / 1000.0 AS DECIMAL(12,1)) AS [Avg Data Retrieval (sec)]
    ,CAST(AVG(CAST(E.TimeProcessing    AS BIGINT)) / 1000.0 AS DECIMAL(12,1)) AS [Avg Processing (sec)]
    ,CAST(AVG(CAST(E.TimeRendering     AS BIGINT)) / 1000.0 AS DECIMAL(12,1)) AS [Avg Rendering (sec)]
    ,AVG(E.[RowCount])                                              AS [Avg Row Count]
    -- ,E.UserName                                                  -- Uncomment (and add to GROUP BY) to see which users run the heavy reports
FROM dbo.ExecutionLogStorage AS E WITH (NOLOCK)
JOIN dbo.[Catalog]           AS C WITH (NOLOCK) ON C.ItemID = E.ReportID
WHERE E.[Status]     = 'rsSuccess'
  AND E.RequestType <> 2                                   -- Exclude cache refreshes
  AND E.ReportAction = 1                                   -- Render: viewing or exporting the report
  AND E.TimeStart   >= DATEADD(DAY, -@DaysBack, GETDATE())
GROUP BY C.[Name], C.[Path]
ORDER BY [Avg Load Time (sec)] DESC, [Avg Row Count] DESC;
