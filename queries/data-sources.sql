/* =============================================================================
   SSRS Data Sources and Broken References
   -----------------------------------------------------------------------------
   Which reports use which data source, how they sign in, and which references
   are broken, for example because the shared data source was deleted or was
   never set after the upload. Broken references are listed first.
   Use it before you move a database, change a password or delete a data source.

   Run against : the Report Server catalog database (default: ReportServer)
   Requires    : read access (db_datareader) on that database
   Note        : Connection strings and user names are encrypted in the catalog,
                 so a query cannot show them. Use the web portal to read them.
   ============================================================================= */

SELECT
     CASE WHEN D.Link IS NULL AND D.Extension IS NULL THEN 'Broken reference' ELSE 'OK' END AS [Check]
    ,C.[Name]                                               AS [Item Name]
    ,C.[Path]                                               AS [Item Path]
    ,CASE C.[Type]
        WHEN 1  THEN 'Folder'
        WHEN 2  THEN 'Paginated Report'
        WHEN 3  THEN 'File'
        WHEN 4  THEN 'Linked Report'
        WHEN 5  THEN 'Data Source'
        WHEN 8  THEN 'Shared Dataset'
        WHEN 9  THEN 'Report Part'
        WHEN 11 THEN 'KPI'
        WHEN 12 THEN 'Mobile Report'
        ELSE 'Other'
     END                                                    AS [Item Type]
    ,D.[Name]                                               AS [Data Source Name]       -- Name used inside the report
    ,CASE
        WHEN C.[Type] = 5          THEN 'Shared data source (definition)'
        WHEN D.Link IS NOT NULL    THEN 'Shared'
        WHEN D.Extension IS NULL   THEN NULL
        ELSE 'Embedded'
     END                                                    AS [Kind]
    ,SC.[Path]                                              AS [Shared Data Source]
    ,ISNULL(D.Extension, SD.Extension)                      AS [Extension]              -- SQL, OLEDB-MD (Analysis Services), ODBC, ...
    ,CASE WHEN D.Link IS NULL AND D.Extension IS NULL THEN NULL ELSE
     CASE ISNULL(SD.CredentialRetrieval, D.CredentialRetrieval)
        WHEN 1 THEN 'Prompt'
        WHEN 2 THEN 'Stored'                                -- Stops working when that password changes
        WHEN 3 THEN 'Windows integrated'                    -- Cannot be used by subscriptions
        WHEN 4 THEN 'None'
     END END                                                AS [Credentials]
FROM dbo.DataSource      AS D
JOIN dbo.[Catalog]       AS C  ON C.ItemID  = D.ItemID
LEFT JOIN dbo.[Catalog]  AS SC ON SC.ItemID = D.Link
LEFT JOIN dbo.DataSource AS SD ON SD.ItemID = D.Link          -- Definition of the shared data source
WHERE D.SubscriptionID IS NULL                                -- Leave out the queries of data-driven subscriptions
ORDER BY
     CASE WHEN D.Link IS NULL AND D.Extension IS NULL THEN 0 ELSE 1 END
    ,SC.[Path]
    ,C.[Path];
