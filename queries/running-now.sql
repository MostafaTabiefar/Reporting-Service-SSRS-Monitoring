/* =============================================================================
   Running Now: active work and the waiting queue
   -----------------------------------------------------------------------------
   Use it when the server is slow or subscriptions do not arrive. Returns two
   result sets:
     1) Report requests in progress, with the user and the running time
     2) Events and notifications waiting to be processed (the schedule queue)

   Run against : the Report Server catalog database (default: ReportServer)
   Requires    : read access (db_datareader) on that database
   Note        : The server updates dbo.RunningJobs about once a minute, so short
                 requests may never show up.
   ============================================================================= */

-- 1) Report requests in progress
SELECT
     J.RequestName                                  AS [Report Name]
    ,J.RequestPath                                  AS [Report Path]
    ,LOWER(U.UserName)                              AS [User Name]
    ,J.StartDate                                    AS [Started At]
    ,DATEDIFF(SECOND, J.StartDate, GETDATE())       AS [Running (sec)]
    ,NULLIF(J.[Timeout], -1)                        AS [Timeout (sec)]      -- NULL = no timeout
    ,CASE J.JobType
        WHEN 0 THEN 'User'
        WHEN 1 THEN 'System'                        -- Started by the server itself, e.g. for a schedule
        ELSE CAST(J.JobType AS VARCHAR(10))
     END                                            AS [Started By]
    ,CASE J.JobStatus
        WHEN 0 THEN 'New'
        WHEN 1 THEN 'Running'
        WHEN 2 THEN 'Cancel requested'
        ELSE CAST(J.JobStatus AS VARCHAR(10))
     END                                            AS [Job Status]
    ,J.ComputerName                                 AS [Server]
FROM dbo.RunningJobs AS J
LEFT JOIN dbo.Users  AS U ON U.UserID = J.UserId
ORDER BY J.StartDate;

-- 2) Waiting queue. Rows that stay in 'Waiting' for a long time mean that the Report
--    Server service is down, overloaded or does not handle this event type.
SELECT
     Q.[Queue]
    ,Q.[Type]
    ,Q.[State]
    ,COUNT(*)                                       AS [Items]
    ,MIN(Q.EnteredAt)                               AS [Oldest]
    ,DATEDIFF(MINUTE, MIN(Q.EnteredAt), GETDATE())  AS [Oldest Age (min)]
FROM (
    SELECT
         'Event'                                                             AS [Queue]
        ,EventType                                                           AS [Type]
        ,CASE WHEN ProcessStart IS NULL THEN 'Waiting' ELSE 'Processing' END AS [State]
        ,TimeEntered                                                         AS EnteredAt
    FROM dbo.[Event]
    UNION ALL
    SELECT
         'Notification'                                                      -- Report that has to be delivered
        ,DeliveryExtension
        ,CASE WHEN ProcessStart IS NULL THEN 'Waiting' ELSE 'Processing' END
        ,NotificationEntered
    FROM dbo.Notifications
) AS Q
GROUP BY Q.[Queue], Q.[Type], Q.[State]
ORDER BY [Oldest];
