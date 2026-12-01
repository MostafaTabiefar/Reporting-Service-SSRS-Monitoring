/* =============================================================================
   SSRS Subscription & Cache Refresh Monitoring
   -----------------------------------------------------------------------------
   Returns one row per subscription or cache refresh plan with its owner,
   target report, delivery method, last status (classified), last run time and
   schedule type.

   Run against : the Report Server catalog database (default: ReportServer)
   Requires    : read access (db_datareader) on that database
   Applies to  : SQL Server Reporting Services (SSRS) 2016 and later
   Feeds page  : "Subscription Monitoring"
   ============================================================================= */

SELECT
     S.SubscriptionID                                       AS [Subscription ID]
    ,LOWER(U.UserName)                                      AS [Created By]          -- Owner of the subscription
    ,F.[Name]                                               AS [Folder Name]
    ,C.[Name]                                               AS [Report Name]
    ,C.[Path]                                               AS [Report Path]
    ,S.[Description]                                        AS [Description]         -- e.g. "Send e-mail to ..."
    ,S.DeliveryExtension                                    AS [Delivery]            -- e.g. Report Server Email, Report Server FileShare
    ,S.EventType                                            AS [Event Type]          -- e.g. TimedSubscription, RefreshCache, DataDrivenSubscription
    ,CASE
        WHEN S.LastStatus LIKE '%Mail sent to%'
          OR S.LastStatus LIKE '%has been saved%'
          OR S.LastStatus LIKE 'Done:%; 0 errors.'                -- Data-driven subscription without errors
          OR S.LastStatus IN ('Cache refresh succeeded.', 'Restore shared data source.')
            THEN 'Successful'
        WHEN S.LastStatus LIKE '%not valid%'
          OR S.LastStatus LIKE '%Failure%'
          OR S.LastStatus LIKE '%Error%'
            THEN 'Error'
        WHEN S.LastStatus = 'Running'
            THEN 'Running'
        WHEN S.LastStatus = 'Disabled'
          OR S.LastStatus LIKE '%not enabled%'
            THEN 'Disabled'
        WHEN S.LastStatus = 'New Subscription'
            THEN 'Not Run Yet'
        ELSE 'Unknown/Other'
     END                                                    AS [Last Status]
    ,S.LastStatus                                           AS [Last Status Detail]  -- Full text of the last run result
    ,CAST(S.LastRunTime AS SMALLDATETIME)                   AS [Last Run Time]
    ,CAST(S.ModifiedDate AS SMALLDATETIME)                  AS [Modified Date]
FROM dbo.Subscriptions          AS S
LEFT JOIN dbo.[Catalog]         AS C ON C.ItemID = S.Report_OID
LEFT JOIN dbo.[Catalog]         AS F ON F.ItemID = C.ParentID    -- Parent folder
LEFT JOIN dbo.Users             AS U ON U.UserID = S.OwnerID
ORDER BY S.LastRunTime DESC;
