/* =============================================================================
   Unused SSRS Reports
   -----------------------------------------------------------------------------
   Lists paginated (SSRS) reports that have not been executed successfully for
   more than @DaysSinceLastExecution days, including reports with no execution
   at all inside the execution log retention window
   (Days Since Last Execution = NULL).
   Use it to find candidates for archiving or clean-up.

   Run against : the Report Server catalog database (default: ReportServer)
   Requires    : read access (db_datareader) on that database
   Note        : Subscription deliveries count as usage; cache refreshes do not.
                 "Never executed" only means "not executed within the period
                 kept in the execution log" — see docs/execution-log-retention.md
   ============================================================================= */

DECLARE @DaysSinceLastExecution INT = 30;   -- Change to your threshold

WITH LastExecution AS
(
    SELECT
         EL.ReportID
        ,MAX(EL.TimeStart) AS LastExecution
    FROM dbo.ExecutionLogStorage AS EL WITH (NOLOCK)
    WHERE EL.[Status]     = 'rsSuccess'
      AND EL.RequestType <> 2      -- Exclude cache refreshes (0 = Interactive, 1 = Subscription)
      AND EL.ReportAction = 1      -- Render: viewing or exporting the report
    GROUP BY EL.ReportID
)
SELECT
     R.[Name]                                       AS [Report Name]
    ,F.[Name]                                       AS [Folder Name]
    ,R.[Path]                                       AS [Report Path]
    ,UC.UserName                                    AS [Created By]
    ,CAST(R.CreationDate AS SMALLDATETIME)          AS [Created Date]
    ,UM.UserName                                    AS [Modified By]
    ,CAST(LE.LastExecution AS SMALLDATETIME)        AS [Last Execution]
    ,DATEDIFF(DAY, LE.LastExecution, GETDATE())     AS [Days Since Last Execution]   -- NULL = no execution in the log
FROM dbo.[Catalog]      AS R
LEFT JOIN dbo.[Catalog] AS F  ON F.ItemID  = R.ParentID         -- Parent folder
LEFT JOIN dbo.Users     AS UC ON UC.UserID = R.CreatedByID
LEFT JOIN dbo.Users     AS UM ON UM.UserID = R.ModifiedByID
LEFT JOIN LastExecution AS LE ON LE.ReportID = R.ItemID         -- Match on ID, not name (names are not unique across folders)
WHERE R.[Type] = 2                                              -- Paginated (SSRS) reports only
  AND (
        LE.LastExecution IS NULL
     OR DATEDIFF(DAY, LE.LastExecution, GETDATE()) > @DaysSinceLastExecution
      )
ORDER BY
     CASE WHEN LE.LastExecution IS NULL THEN 0 ELSE 1 END       -- Never-executed reports first
    ,LE.LastExecution;
