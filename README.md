<div align="center">

# SSRS Monitoring Dashboard for SQL Server Reporting Services

**A Power BI dashboard and T-SQL queries that show who uses your SSRS reports, how often, how fast they load, who can access them and which subscriptions fail.**

[![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?logo=powerbi&logoColor=black)](https://github.com/MostafaTabiefar/Reporting-Service-SSRS-Monitoring/tree/main/dashboard)
[![SSRS](https://img.shields.io/badge/SSRS-Reporting%20Services-CC2927?logo=microsoftsqlserver&logoColor=white)](https://learn.microsoft.com/sql/reporting-services/)
[![T-SQL](https://img.shields.io/badge/T--SQL-21%20queries-CC2927?logo=microsoftsqlserver&logoColor=white)](https://github.com/MostafaTabiefar/Reporting-Service-SSRS-Monitoring/tree/main/queries)
[![Version](https://img.shields.io/badge/version-1.01-1E88E5)](https://github.com/MostafaTabiefar/Reporting-Service-SSRS-Monitoring/tree/main/dashboard)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

**English** · [فارسی](README.fa.md)

<img src="assets/screenshots/03-usage-overview.png" alt="SSRS monitoring dashboard in Power BI: daily trend of report executions split into views and exports, execution heat map by weekday and hour, and the top 10 SSRS reports" width="900">

</div>

---

## Why this dashboard?

SQL Server Reporting Services (SSRS) records every report execution, subscription
and permission in its `ReportServer` catalog database, but the web portal has no
built-in usage reporting. This SSRS monitoring dashboard reads the execution log
and the catalog tables and turns them into answers for report server
administrators and BI teams:

- **Adoption:** Which SSRS reports are actually used, by how many people and when? Are they viewed or exported?
- **Performance:** Which reports are slow, and how many rows do they return?
- **Clean-up:** Which reports has nobody opened in months?
- **Security:** Who has access to which report, and which items are open to `Everyone`?
- **Reliability:** Which subscriptions and cache refresh plans fail?

## Features

| | Feature | Description |
|---|---|---|
| 📊 | **Usage analytics** | Executions, active users and active reports, with a daily trend and a weekday × hour heat map |
| 👁️ | **Views vs. exports** | Separate interactive views from exports to PDF, Excel, Word and other formats |
| ⏱️ | **Report performance** | Median loading duration, median returned rows and % unsuccessful executions per report |
| 👥 | **User behaviour** | Executions per user, distinct users per hour, and each user's last execution per report |
| 🔐 | **Access audit** | Users with access per report, active vs. inactive users, and reports shared with `Everyone` |
| 📬 | **Subscription monitoring** | Event type, last status and last run time of every subscription and cache refresh plan |
| 📅 | **Flexible periods** | One-click filters for Today, 7, 30 and 90 days, last 6 months and year-to-date |
| 🌐 | **Two languages** | English and Persian versions of the report |

## Screenshots

> All screenshots use generated test data. Dates are shown in the Persian (Shamsi) calendar.

<table>
  <tr>
    <td width="50%"><img src="assets/screenshots/01-home.png" alt="SSRS monitoring dashboard home page with goals, metric definitions and navigation buttons"><p align="center"><b>Home:</b> goals, metric definitions and navigation</p></td>
    <td width="50%"><img src="assets/screenshots/02-kpi-overview.png" alt="SSRS KPI tiles: active users, active reports, executions, successful execution rate, reports with Everyone access and subscription errors"><p align="center"><b>KPI overview:</b> health of the report server at a glance</p></td>
  </tr>
  <tr>
    <td><img src="assets/screenshots/03-usage-overview.png" alt="SSRS usage overview with execution trend, heat map and top 10 reports"><p align="center"><b>Usage overview:</b> trend, heat map and top reports</p></td>
    <td><img src="assets/screenshots/04-report-visits.png" alt="SSRS reports by execution count and by unsuccessful execution, with execution trend and heat map"><p align="center"><b>Report executions:</b> most used and most failing reports</p></td>
  </tr>
  <tr>
    <td><img src="assets/screenshots/05-users-activity.png" alt="SSRS users by execution count, reports by users with access and distinct users by hour"><p align="center"><b>Users &amp; access:</b> users by executions, access vs. activity</p></td>
    <td><img src="assets/screenshots/06-reports-detail.png" alt="SSRS report inventory with owner, users, exports, views, last execution, median rows and median loading duration"><p align="center"><b>Reports detail:</b> usage and performance per report</p></td>
  </tr>
  <tr>
    <td><img src="assets/screenshots/07-execution-detail.png" alt="SSRS execution log detail: report, execution date, user, success flag, view or export and row count"><p align="center"><b>Execution detail:</b> every view and export</p></td>
    <td><img src="assets/screenshots/08-subscription-monitoring.png" alt="SSRS subscription monitoring: folder, report, owner, event type, last status and last run time"><p align="center"><b>Subscription monitoring:</b> subscriptions and cache refreshes</p></td>
  </tr>
</table>

## Quick start

1. **Download** a `.pbix` file from [`dashboard/`](https://github.com/MostafaTabiefar/Reporting-Service-SSRS-Monitoring/tree/main/dashboard) (English or Persian) and open it in Power BI Desktop.
2. **Set the parameters:** *Home → Transform data → Edit parameters* → enter your **Server** and **Database** (e.g. `ReportServer`).
3. **Refresh** to load your data.

Full guide, including prerequisites, publishing and troubleshooting: **[How to use the dashboard](docs/how-to-use.md)**

> **Tip:** SSRS keeps only **60 days** of execution history by default. To make the
> 6-month and year-to-date views useful, raise it to 366 days. See
> [Execution log retention](docs/execution-log-retention.md).

## Metrics

| Metric | Definition |
|---|---|
| **Execution** | One run of a report by a user: viewing it in the browser or exporting it to a file (PDF, Excel, Word …) |
| **Views / Exports** | Executions split into interactive views and exports |
| **Active Users** | Distinct users who executed at least one report in the selected period |
| **Active Reports** | Distinct reports executed at least once in the selected period |
| **Total Users With Access** | Distinct users with a role assignment on the report |
| **% Successful Execution** | Share of executions that finished without an error |
| **Average Execution Per Day** | Execution count ÷ number of days in the period |
| **Median Loading Duration** | Median time a report takes to load: data retrieval + processing + rendering |
| **Reports With Everyone Access** | Reports whose permissions include the `Everyone` group. Review these for over-sharing. |
| **Reports With Subscription** | Reports with at least one subscription or cache refresh plan |
| **Errors in Subscription** | Subscriptions and cache refresh plans whose last run failed |

## Data model

The report uses a star schema built on top of the SSRS catalog tables.

<img src="assets/data-model.png" alt="SSRS monitoring star schema: Fact_Execution, Fact_User_Access and Fact_Subscription linked to Date, Time, User, Report, Folder, Event Type and Error Status dimensions" width="850">

| Fact table | Grain | Source |
|---|---|---|
| `Fact_Execution` | One row per report execution (view or export) | `ExecutionLogStorage` |
| `Fact_User_Access` | One row per user and report, with the last execution | `PolicyUserRole`, `ExecutionLogStorage` |
| `Fact_Subscription` | One row per subscription / cache refresh plan | `Subscriptions` |

## SQL queries

Need the data without Power BI? The [`queries/`](queries/README.md) folder contains
stand-alone T-SQL you can run in SSMS against the `ReportServer` database:

| Query | Answers |
|---|---|
| [Subscription monitoring](queries/subscription-monitoring.sql) | Which subscriptions and cache refreshes fail? |
| [Resource-consuming reports](queries/resource-consuming-reports.sql) | Which reports are slowest, and is the time spent on data, processing or rendering? |
| [Unused reports](queries/unused-reports.sql) | Which reports has nobody run in *N* days? |
| [User access](queries/user-access.sql) | Who can open each item, and when did they last run it? |
| [Execution log retention](queries/execution-log-retention.sql) | How much history does the server keep? |

**For the DBA** (start with the health check):

| Query | Answers |
|---|---|
| [Server health check](queries/server-health-check.sql) | Is anything wrong on the report server right now? |
| [Running now](queries/running-now.sql) | Which reports are running, and is the subscription queue stuck? |
| [Failed executions](queries/failed-executions.sql) | What fails, for whom, and why? |
| [E-mail failed jobs](queries/email-failed-jobs.sql) | Can I get one e-mail with every failed SQL Agent job, and with the failed subscriptions and cache refresh plans? |
| [Create the e-mail job](queries/create-email-job.sql) | How do I get that e-mail automatically every hour? |
| [Subscriptions and Agent jobs](queries/subscription-schedules.sql) | Which SQL Agent job belongs to which report, and why did it not run? |
| [Orphaned Agent jobs](queries/orphaned-agent-jobs.sql) | Which Report Server jobs can be removed from SQL Agent? |
| [Peak load](queries/peak-load.sql) | When is the server busiest, and when is the best maintenance window? |
| [Catalog storage](queries/catalog-storage.sql) | Why is the catalog database so large? |
| [Permission audit](queries/permission-audit.sql) | Who is an administrator, and what is open to `Everyone`? |
| [Recent changes](queries/recent-changes.sql) | What was changed before the problem started? |
| [Data sources](queries/data-sources.sql) | Which reports use a data source, and which references are broken? |
| [Slow datasets](queries/slow-datasets.sql) | Which dataset makes a report slow? |
| [Performance regression](queries/performance-regression.sql) | Which reports became slower than before? |
| [Cache candidates](queries/cache-candidates.sql) | Which reports should be cached? |
| [Heavy exports](queries/heavy-exports.sql) | Who uses reports as a data feed? |

## FAQ

### Which SSRS versions are supported?

The dashboard and queries read the standard SSRS catalog tables (`Catalog`,
`ExecutionLogStorage`, `Subscriptions`, `PolicyUserRole`, `Users`). They were written
for SQL Server Reporting Services 2016 and later. Older versions may need small changes.

### Does it change anything on the report server?

No. Everything is read-only, except the optional `UPDATE` in
[`execution-log-retention.sql`](queries/execution-log-retention.sql) that you run yourself.

### How is this different from the built-in `ExecutionLog3` view?

`ExecutionLog3` gives you raw rows. This project models them into a star schema with
users, reports, folders, dates and subscriptions, and adds measures for adoption,
performance, access and reliability, so you get answers without writing queries.

### Can I monitor Power BI reports on Power BI Report Server?

Use the sibling project **[Report Server Monitoring](https://github.com/MostafaTabiefar/Report-Server-Monitoring)**,
which is built for Power BI reports (`.pbix`) on Power BI Report Server.

### Why do I see only the last two months?

SSRS deletes execution log entries older than 60 days by default. See
[Execution log retention](docs/execution-log-retention.md).

## Repository structure

```text
├── dashboard/      Power BI files (English and Persian), without data
├── queries/        Stand-alone T-SQL queries on the SSRS catalog database
├── docs/           Setup guide and execution log retention notes
├── assets/         Screenshots, data model diagram and social preview
├── README.md       This file (English)
└── README.fa.md    Persian README
```

## Requirements

- SQL Server Reporting Services (SSRS) 2016 or later
- Power BI Desktop
- Read access (`db_datareader`) to the SSRS catalog database (`ReportServer`)

## Related projects

- **[Report Server Monitoring](https://github.com/MostafaTabiefar/Report-Server-Monitoring)**: the same idea for Power BI reports on Power BI Report Server
- **[Shamsi (Persian) Calendar for Power Query](https://github.com/MostafaTabiefar/Shamsi-Persian-Calendar-in-Power-Query)**: Persian / Jalali date table for Power BI and Excel
- **[DAX Best Practices](https://github.com/MostafaTabiefar/DAX-Best-Practices)**: copy-paste DAX patterns for Power BI

## Contributing

Ideas, bug reports and improvements are welcome. Open an
[issue](https://github.com/MostafaTabiefar/Reporting-Service-SSRS-Monitoring/issues) or send a pull request.

## Author

**Mostafa Tabiefar**

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Mostafa%20Tabiefar-0A66C2?logo=linkedin&logoColor=white)](https://linkedin.com/in/mostafa-tabiefar)
[![GitHub](https://img.shields.io/badge/GitHub-MostafaTabiefar-181717?logo=github)](https://github.com/MostafaTabiefar)

## Install the agent skill

```bash
npx skills add MostafaTabiefar/Reporting-Service-SSRS-Monitoring
```

This adds the skill to Claude Code, Codex, Cursor, Gemini CLI or another agent through the open [skills CLI](https://skills.sh). The skill uses this repository's tools and docs, so also clone the repository (`git clone https://github.com/MostafaTabiefar/Reporting-Service-SSRS-Monitoring`) and open your agent in that folder.

## License

Released under the [MIT License](LICENSE).

## Use with AI agents

Use the repository skill [$ssrs-monitoring](.agents/skills/ssrs-monitoring/SKILL.md) from this checkout with ChatGPT/Codex tools. For a chat without filesystem access, attach the selected instructions and task files instead.

See [AI usage and an example request](docs/using-with-ai.md) for setup, scope and validation limits.
