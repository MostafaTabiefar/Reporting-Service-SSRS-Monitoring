/* =============================================================================
   Slow Datasets Inside Reports
   -----------------------------------------------------------------------------
   resource-consuming-reports.sql shows which report is slow. This query shows
   which dataset inside the report causes it, so you know which query or stored
   procedure to tune. The numbers come from the AdditionalInfo column of the
   execution log.

   Run against : the Report Server catalog database (default: ReportServer)
   Requires    : read access (db_datareader) on that database
   Note        : If the result is empty, your version writes dataset details only
                 when the server property ExecutionLogLevel is set to verbose.
   ============================================================================= */

SET QUOTED_IDENTIFIER ON;         -- Needed to read XML; sqlcmd and SQL Agent turn it off by default

DECLARE @DaysBack INT = 7;

DECLARE @From   DATETIME = DATEADD(DAY, -@DaysBack, GETDATE());
-- First log row of the period: keeps the query fast when the log has millions of rows (FORCESEEK = use the index on TimeStart)
DECLARE @FromId BIGINT   = (SELECT MIN(LogEntryId) FROM dbo.ExecutionLogStorage WITH (NOLOCK, FORCESEEK) WHERE TimeStart >= @From);

WITH DataSets AS
(
    SELECT
         E.ReportID
        ,E.TimeStart
        ,D.X.value('(Name/text())[1]',                   'NVARCHAR(256)') AS DataSetName
        ,D.X.value('(RowsRead/text())[1]',               'BIGINT')        AS RowsRead
        ,D.X.value('(TotalTimeDataRetrieval/text())[1]', 'BIGINT')        AS Ms
    FROM dbo.ExecutionLogStorage AS E WITH (NOLOCK)
    CROSS APPLY E.AdditionalInfo.nodes('/AdditionalInfo/Connections/Connection/DataSets/DataSet') AS D(X)
    WHERE E.LogEntryId >= @FromId
      AND E.TimeStart  >= @From
      AND E.[Status]    = 'rsSuccess'
)
SELECT
     C.[Name]                                               AS [Report Name]
    ,C.[Path]                                               AS [Report Path]
    ,DS.DataSetName                                         AS [Dataset]
    ,COUNT(*)                                               AS [Executions]
    ,CAST(AVG(DS.Ms) / 1000.0 AS DECIMAL(12,1))             AS [Avg Time (sec)]
    ,CAST(MAX(DS.Ms) / 1000.0 AS DECIMAL(12,1))             AS [Max Time (sec)]
    ,CAST(SUM(DS.Ms) / 3600000.0 AS DECIMAL(12,2))          AS [Total Time (h)]
    ,AVG(DS.RowsRead)                                       AS [Avg Rows]
    ,MAX(DS.RowsRead)                                       AS [Max Rows]
    ,CAST(MAX(DS.TimeStart) AS SMALLDATETIME)               AS [Last Run]
FROM DataSets      AS DS
JOIN dbo.[Catalog] AS C ON C.ItemID = DS.ReportID
GROUP BY C.[Name], C.[Path], DS.DataSetName
ORDER BY SUM(DS.Ms) DESC;                                   -- Datasets that keep the data sources busy the longest
