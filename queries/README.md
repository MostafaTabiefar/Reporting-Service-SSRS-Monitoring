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

### For the DBA

Start with the health check; its *Next Step* column names the query that shows the details.

| Query | What it returns |
|---|---|
| [`server-health-check.sql`](server-health-check.sql) | One row per check with OK / WARNING / CRITICAL: log retention and size, failures, stuck events, SQL Agent jobs, last backup, open permissions |
| [`running-now.sql`](running-now.sql) | Report requests in progress and the queue of waiting events |
| [`failed-executions.sql`](failed-executions.sql) | Failures per report and error with the usual cause, plus the latest failures with their parameters |
| [`email-failed-jobs.sql`](email-failed-jobs.sql) | One HTML e-mail with the failed SQL Agent jobs, subscriptions and cache refresh plans: error text, number of failures and whether it has recovered. Shows a preview until you set `@SendMail = 1` |
| [`create-email-job.sql`](create-email-job.sql) | Creates an hourly SQL Agent job that sends the e-mail above. **This one changes the server**: set `@Recipients` first |
| [`subscription-schedules.sql`](subscription-schedules.sql) | Subscription → schedule → SQL Agent job, the next run, the reason why one does not run, and the command to run it again |
| [`orphaned-agent-jobs.sql`](orphaned-agent-jobs.sql) | SQL Agent jobs left behind by deleted schedules or old catalog databases |
| [`peak-load.sql`](peak-load.sql) | Executions, users and concurrent requests per weekday and hour |
| [`catalog-storage.sql`](catalog-storage.sql) | Files, largest tables, growth of the execution log and largest items |
| [`permission-audit.sql`](permission-audit.sql) | Server administrators, items open to `Everyone`, and every role above Browser |
| [`recent-changes.sql`](recent-changes.sql) | Who created or changed which item or subscription in the last *N* days |
| [`data-sources.sql`](data-sources.sql) | Which report uses which data source, how it signs in, and broken references |
| [`slow-datasets.sql`](slow-datasets.sql) | Which dataset inside a report takes the time |
| [`performance-regression.sql`](performance-regression.sql) | Reports that became slower than in the period before, and in which phase |
| [`cache-candidates.sql`](cache-candidates.sql) | Reports run again and again with the same parameters, with the time a cache could save |
| [`heavy-exports.sql`](heavy-exports.sql) | Who exports how many rows and megabytes, per report and format |

## Before you run them

- Connect to the **catalog database** (default name `ReportServer`), not to `master`.
- A login with `db_datareader` is enough for everything except the `UPDATE` in `execution-log-retention.sql` and the job created by `create-email-job.sql`.
- `subscription-schedules.sql`, `orphaned-agent-jobs.sql` and `email-failed-jobs.sql` also need `SELECT` on the SQL Agent job tables in `msdb`. `server-health-check.sql` skips those checks when the permission is missing.
- `email-failed-jobs.sql` sends nothing by default. To send, it needs a Database Mail profile and the `msdb` role `DatabaseMailUserRole`. The error texts can contain server names and e-mail addresses, so choose the recipients with care.
- `create-email-job.sql` holds a copy of `email-failed-jobs.sql`. If you change the query, delete the job and create it again.
- Some queries return a ready-made command as text (*Run Again Command*, *Delete Command*). Nothing happens until you copy and run it yourself, so check it first.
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
| | `9` | Execute: for example a cache refresh |
| `Source` | `1` | Live: the data source was queried (other values: cache, snapshot, open session) |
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
| `Schedule` / `ReportSchedule` | Schedules and the subscriptions they start. The SQL Agent job has the `ScheduleID` as its name |
| `Event` / `Notifications` | Queue of events and deliveries waiting to be processed |
| `Policies` / `Roles` | Security policies and role names |
| `DataSource` | Shared and embedded data sources |
| `RunningJobs` | Report requests in progress |
| `msdb` job tables and `backupset` | SQL Agent jobs of the schedules, and the backup history |
