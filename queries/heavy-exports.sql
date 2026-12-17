/* =============================================================================
   Heavy Exports
   -----------------------------------------------------------------------------
   Who uses reports as a data feed: exports per report, user and format, with
   the number of rows, the size and the time they cost. Frequent large exports
   are usually better served by a file share subscription or direct access to a
   table, and they are also worth a look for data leakage.

   Run against : the Report Server catalog database (default: ReportServer)
   Requires    : read access (db_datareader) on that database
   Note        : [Max Rows] counts the rows the report read from its data source.
                 It can be 0 when the user exported a report that was already open.
   ============================================================================= */

DECLARE @DaysBack INT = 14;

DECLARE @From   DATETIME = DATEADD(DAY, -@DaysBack, GETDATE());
-- First log row of the period: keeps the query fast when the log has millions of rows (FORCESEEK = use the index on TimeStart)
DECLARE @FromId BIGINT   = (SELECT MIN(LogEntryId) FROM dbo.ExecutionLogStorage WITH (NOLOCK, FORCESEEK) WHERE TimeStart >= @From);

SELECT
     C.[Name]                                                               AS [Report Name]
    ,C.[Path]                                                               AS [Report Path]
    ,LOWER(E.UserName)                                                      AS [User Name]
    ,E.[Format]                                                             AS [Format]
    ,COUNT(*)                                                               AS [Exports]
    ,CAST(1.0 * COUNT(*) / COUNT(DISTINCT CAST(E.TimeStart AS DATE)) AS DECIMAL(12,1)) AS [Exports per Active Day]
    ,SUM(CASE WHEN E.[Status] <> 'rsSuccess' THEN 1 ELSE 0 END)             AS [Failed]
    ,MAX(E.[RowCount])                                                      AS [Max Rows]
    ,CAST(SUM(E.ByteCount) / 1048576.0 AS DECIMAL(14,1))                    AS [Total Size (MB)]
    ,CAST(MAX(E.ByteCount) / 1048576.0 AS DECIMAL(14,1))                    AS [Max Size (MB)]
    ,CAST(SUM(DATEDIFF_BIG(MILLISECOND, E.TimeStart, E.TimeEnd)) / 3600000.0 AS DECIMAL(12,2)) AS [Total Time (h)]
    ,CAST(MAX(E.TimeStart) AS SMALLDATETIME)                                AS [Last Export]
FROM dbo.ExecutionLogStorage AS E WITH (NOLOCK)
JOIN dbo.[Catalog]           AS C ON C.ItemID = E.ReportID
WHERE E.LogEntryId  >= @FromId
  AND E.TimeStart   >= @From
  AND E.RequestType  = 0                                    -- Interactive: subscriptions are not counted
  AND E.ReportAction = 1                                    -- Render
  AND E.[Format] NOT IN ('RPL', 'RGDI', 'HTML4.0', 'HTML5') -- These formats are used for viewing, not for exporting
GROUP BY C.[Name], C.[Path], LOWER(E.UserName), E.[Format]
ORDER BY SUM(E.ByteCount) DESC;
