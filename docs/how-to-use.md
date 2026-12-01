# How to Use the SSRS Monitoring Dashboard

Connecting the dashboard to your own SQL Server Reporting Services (SSRS)
instance takes about five minutes. You only need to change two parameters;
every visual and measure is calculated from your data after the first refresh.

## Prerequisites

| Requirement | Details |
|---|---|
| **Power BI Desktop** | A recent version. If you plan to publish to Power BI Report Server, use the Power BI Desktop build that matches your Report Server release. |
| **Read access to the SSRS catalog database** | A login with `db_datareader` on the report server database (default name `ReportServer`). |
| **Enough execution history** | SSRS keeps 60 days of logs by default. For year-to-date views, see [Execution Log Retention](execution-log-retention.md). |

## Step 1: Pick a version and open it

Download one of the files in [`dashboard/`](https://github.com/MostafaTabiefar/Reporting-Service-SSRS-Monitoring/tree/main/dashboard) and open it in Power BI Desktop:

| File | Language |
|---|---|
| [`Reporting-Service-Monitoring-EN-v1.01.pbix`](../dashboard/Reporting-Service-Monitoring-EN-v1.01.pbix) | English |
| [`Reporting-Service-Monitoring-FA-v1.01.pbix`](../dashboard/Reporting-Service-Monitoring-FA-v1.01.pbix) | Persian (includes an extra *Unused Reports* page) |

Both files ship **without data**, so the visuals are empty until you refresh.

## Step 2: Point the parameters at your server

1. On the **Home** tab, open the **Transform data** drop-down and choose **Edit parameters**.
2. Fill in the two parameters:

   | Parameter | Example |
   |---|---|
   | **Server** | `SSRSHOST` or `SQLHOST\INSTANCE` (the SQL Server that hosts the catalog database) |
   | **Database** | `ReportServer` |

3. Click **OK**, then **Apply changes** when Power BI asks.

## Step 3: Refresh

Click **Refresh** on the **Home** tab. Power BI connects to the catalog database
and loads the data. If it asks for credentials, choose **Windows** (or **Database**)
authentication with the login from the prerequisites.

## Step 4: Explore

- Start on the **Introduction** page; the buttons under *Detail Contents* open each detail page.
- Use the period buttons (**Today, 7 Days, 30 Days, 90 Days, Last 6 Months, YTD**) to change the time window. The default is the last 30 days.
- Use the **View / Export** switch on the overview page to separate report views from exports.
- Most pages have slicers for report path, folder, report and user.

## Step 5 (optional): Publish and schedule

- **Power BI Report Server:** *File → Save as → Power BI Report Server*, then add a daily
  **Scheduled refresh** plan in the web portal.
- **Power BI Service:** publish the report and configure an on-premises data gateway that can
  reach the SQL Server hosting the catalog database.

In both cases, make sure the stored credentials can read the catalog database.

## Troubleshooting

| Symptom | What to check |
|---|---|
| *Cannot connect to the server* | The **Server** parameter (including instance name) points to the SQL Server instance that hosts the SSRS catalog, not to the report server URL. |
| *Login failed* or *permission denied* | The login has `db_datareader` on the catalog database, not only on `master`. |
| Visuals show only the last ~60 days | The execution log retention is still at its default. See [Execution Log Retention](execution-log-retention.md). |
| The *Subscription Monitoring* page is empty | No subscriptions or cache refresh plans exist on the server yet. |
