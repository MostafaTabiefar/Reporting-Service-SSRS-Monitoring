# SSRS Monitoring SQL Queries

Stand-alone T-SQL queries against the SQL Server Reporting Services (SSRS)
catalog database. You can run them in SSMS or Azure Data Studio without the
dashboard, for ad-hoc checks or for building your own reports.

| Query | What it returns |
|---|---|
| [`subscription-monitoring.sql`](subscription-monitoring.sql) | Every subscription and cache refresh plan: owner, report, delivery method, last status (Successful / Error / Disabled …) and last run time |
| [`resource-consuming-reports.sql`](resource-consuming-reports.sql) | The slowest reports: average load time split into data retrieval, processing and rendering, plus average row count |
| [`unused-reports.sql`](unused-reports.sql) | Paginated reports not executed for more than *N* days, including never-executed ones |
| [`user-access.sql`](user-access.sql) | Who can access each item (directly or indirectly) and when they last ran it |
| [`execution-log-retention.sql`](execution-log-retention.sql) | Check and change how many days of execution history the server keeps |

## Before you run them

- Connect to the **catalog database** (default name `ReportServer`), not to `master`.
- A login with `db_datareader` is enough for everything except the `UPDATE` in `execution-log-retention.sql`.
- The catalog schema is not a documented public API. These queries were written for
  **SSRS 2016 and later** and may need small changes on other versions.
- Queries read `ExecutionLogStorage` with `NOLOCK` to avoid blocking the server; results can be slightly out of date while new rows are being written.

## Execution log codes used

| Column | Value | Meaning |
|---|---|---|
| `RequestType` | `0` | Interactive (a user opened the report) |
| | `1` | Subscription delivery |
| | `2` | Cache refresh |
| `ReportAction` | `1` | Render: viewing the report or exporting it (PDF, Excel, …) |
| `Status` | `rsSuccess` | The execution finished without an error |

## Tables used

| Table | Holds |
|---|---|
| `Catalog` | Reports, folders, data sources and other items, with their path, type and owner |
| `ExecutionLogStorage` | One row per report execution (who, what, when, status, timings, row count) |
| `Users` | User and group names referenced by the other tables |
| `PolicyUserRole` | Role assignments: which user has which role on which security policy |
| `Subscriptions` | Subscriptions and cache refresh plans with their last status |
| `ConfigurationInfo` | Server settings such as `ExecutionLogDaysKept` |
