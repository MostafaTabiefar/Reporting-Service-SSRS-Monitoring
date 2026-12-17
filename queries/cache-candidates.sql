/* =============================================================================
   Cache Candidates
   -----------------------------------------------------------------------------
   Finds reports that are run again and again with the same parameters. Each of
   these runs queries the data source for the same result, so caching or a
   snapshot could save most of that time.

   Run against : the Report Server catalog database (default: ReportServer)
   Requires    : read access (db_datareader) on that database
   Note        : [Possible Saving (h)] is an upper limit: it assumes that one run
                 per day and parameter set is enough. Do not cache reports whose
                 data must be live or whose result depends on the user
                 (User!UserID). Caching also needs stored credentials on the data
                 source.
   ============================================================================= */

DECLARE @DaysBack INT = 14;
DECLARE @MinRuns  INT = 10;       -- Minimum number of runs with the same parameters

DECLARE @From   DATETIME = DATEADD(DAY, -@DaysBack, GETDATE());
-- First log row of the period: keeps the query fast when the log has millions of rows (FORCESEEK = use the index on TimeStart)
DECLARE @FromId BIGINT   = (SELECT MIN(LogEntryId) FROM dbo.ExecutionLogStorage WITH (NOLOCK, FORCESEEK) WHERE TimeStart >= @From);

WITH Executions AS
(
    SELECT
         E.ReportID
        ,E.UserName
        ,CAST(E.TimeStart AS DATE)                                                  AS RunDate
        ,CAST(E.[Parameters] AS NVARCHAR(1000))                                     AS Params
        ,HASHBYTES('SHA2_256', ISNULL(CAST(E.[Parameters] AS NVARCHAR(MAX)), N''))  AS ParamsHash
        ,CAST(E.TimeDataRetrieval AS BIGINT) + E.TimeProcessing                     AS Ms    -- Rendering is still needed with a cache
    FROM dbo.ExecutionLogStorage AS E WITH (NOLOCK)
    WHERE E.LogEntryId  >= @FromId
      AND E.TimeStart   >= @From
      AND E.[Status]     = 'rsSuccess'
      AND E.ReportAction = 1             -- Render
      AND E.[Source]     = 1             -- Live: not served from cache, snapshot or session
),
PerParameterSet AS
(
    SELECT
         ReportID
        ,COUNT(*)                   AS Runs
        ,COUNT(DISTINCT UserName)   AS Users
        ,COUNT(DISTINCT RunDate)    AS RunDays
        ,AVG(Ms)                    AS AvgMs
        ,SUM(Ms)                    AS TotalMs
        ,MAX(Params)                AS Params
    FROM Executions
    GROUP BY ReportID, ParamsHash
)
SELECT
     C.[Name]                                                       AS [Report Name]
    ,C.[Path]                                                       AS [Report Path]
    ,P.Runs                                                         AS [Runs]
    ,P.Users                                                        AS [Users]
    ,P.RunDays                                                      AS [Days with Runs]
    ,CAST(1.0 * P.Runs / P.RunDays AS DECIMAL(12,1))                AS [Runs per Day]
    ,CAST(P.AvgMs / 1000.0 AS DECIMAL(12,1))                        AS [Avg Time (sec)]
    ,CAST(P.TotalMs / 3600000.0 AS DECIMAL(12,2))                   AS [Total Time (h)]
    ,CAST((P.TotalMs - P.AvgMs * P.RunDays) / 3600000.0 AS DECIMAL(12,2)) AS [Possible Saving (h)]
    ,P.Params                                                       AS [Parameters]
FROM PerParameterSet AS P
JOIN dbo.[Catalog]   AS C ON C.ItemID = P.ReportID
WHERE P.Runs >= @MinRuns
  AND P.Runs >  P.RunDays
ORDER BY P.TotalMs - P.AvgMs * P.RunDays DESC;
