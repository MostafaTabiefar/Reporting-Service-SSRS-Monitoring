/* =============================================================================
   SSRS User Access & Last Successful Execution
   -----------------------------------------------------------------------------
   Returns, for every catalog item, the users who can access it and the last
   time each of them viewed or exported it successfully.

   [Access Source] tells where the row comes from:
     1 = Direct role assignment  – the user is listed on the item's security
                                   policy (Last Execution is NULL if never run)
     2 = Indirect access         – the user ran the item without a direct
                                   assignment (e.g. through an AD group or an
                                   inherited role)

   Run against : the Report Server catalog database (default: ReportServer)
   Requires    : read access (db_datareader) on that database
   Feeds page  : "Access Detail"
   ============================================================================= */

WITH LastExecution AS
(
    -- Latest successful interactive execution per user and item
    SELECT
         E.UserName
        ,E.ReportID
        ,CAST(MAX(E.TimeStart) AS SMALLDATETIME) AS LastExecution
    FROM dbo.ExecutionLogStorage AS E WITH (NOLOCK)
    WHERE E.[Status]     = 'rsSuccess'
      AND E.RequestType  = 0         -- Interactive (excludes subscriptions and cache refreshes)
      AND E.ReportAction = 1         -- Render: viewing or exporting the report
    GROUP BY E.UserName, E.ReportID
),
CatalogItem AS
(
    SELECT
         C.ItemID
        ,C.PolicyID
        ,C.[Name]  AS [Report Name]
        ,C.[Path]  AS [Report Path]
        ,CASE C.[Type]
            WHEN 1  THEN 'Folder'
            WHEN 2  THEN 'Paginated Report'
            WHEN 3  THEN 'File'
            WHEN 4  THEN 'Linked Report'
            WHEN 5  THEN 'Data Source'
            WHEN 6  THEN 'Model'
            WHEN 7  THEN 'Report Part'
            WHEN 8  THEN 'Shared Dataset'
            WHEN 11 THEN 'KPI'
            WHEN 12 THEN 'Mobile Report'
            ELSE 'Other'
         END AS [Report Type]
    FROM dbo.[Catalog] AS C
)

-- 1) Users with a direct role assignment on the item
SELECT
     LOWER(U.UserName)                                      AS [User Name]
    ,C.[Report Name]
    ,C.[Report Path]
    ,C.[Report Type]
    ,E.LastExecution                                        AS [Last Execution]
    ,ISNULL(DATEDIFF(DAY, E.LastExecution, GETDATE()), -1)  AS [Days Since Last Execution]   -- -1 = never executed
    ,1                                                      AS [Access Source]
FROM dbo.PolicyUserRole AS PU
JOIN dbo.Users          AS U ON U.UserID   = PU.UserID
JOIN CatalogItem        AS C ON C.PolicyID = PU.PolicyID
LEFT JOIN LastExecution AS E ON E.ReportID = C.ItemID
                            AND E.UserName = U.UserName

UNION   -- UNION (not UNION ALL) removes duplicates when a user holds several roles on the same item

-- 2) Users who ran the item without a direct role assignment
SELECT
     LOWER(E.UserName)
    ,C.[Report Name]
    ,C.[Report Path]
    ,C.[Report Type]
    ,E.LastExecution
    ,DATEDIFF(DAY, E.LastExecution, GETDATE())
    ,2
FROM LastExecution AS E
JOIN CatalogItem   AS C ON C.ItemID = E.ReportID
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.PolicyUserRole AS PU
    JOIN dbo.Users          AS U ON U.UserID = PU.UserID
    WHERE PU.PolicyID = C.PolicyID
      AND U.UserName  = E.UserName
);
