<div dir="rtl">

<div align="center">

# داشبورد مانیتورینگ SSRS (SQL Server Reporting Services)

**داشبورد Power BI و کوئری‌های T-SQL برای اینکه بدانید چه کسانی از گزارش‌های SSRS استفاده می‌کنند، هر گزارش چقدر اجرا می‌شود و چقدر طول می‌کشد، چه کسانی به آن دسترسی دارند و کدام Subscriptionها خطا می‌دهند.**

[![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?logo=powerbi&logoColor=black)](https://github.com/MostafaTabiefar/Reporting-Service-SSRS-Monitoring/tree/main/dashboard)
[![SSRS](https://img.shields.io/badge/SSRS-Reporting%20Services-CC2927?logo=microsoftsqlserver&logoColor=white)](https://learn.microsoft.com/sql/reporting-services/)
[![T-SQL](https://img.shields.io/badge/T--SQL-21%20queries-CC2927?logo=microsoftsqlserver&logoColor=white)](https://github.com/MostafaTabiefar/Reporting-Service-SSRS-Monitoring/tree/main/queries)
[![Version](https://img.shields.io/badge/version-1.01-1E88E5)](https://github.com/MostafaTabiefar/Reporting-Service-SSRS-Monitoring/tree/main/dashboard)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

[English](README.md) · **فارسی**

<img src="assets/screenshots/03-usage-overview.png" alt="داشبورد مانیتورینگ SSRS در Power BI: روند اجرای گزارش‌ها به تفکیک مشاهده و خروجی، Heat Map روز و ساعت و ۱۰ گزارش پرکاربرد" width="900">

</div>

---

## چرا این داشبورد؟

SQL Server Reporting Services (SSRS) همه‌ی اجراهای گزارش، Subscriptionها و دسترسی‌ها را در دیتابیس `ReportServer` ثبت می‌کند، ولی پرتال وب آن هیچ گزارشی از میزان استفاده نمی‌دهد. این داشبورد مانیتورینگ SSRS، لاگ اجرا و جدول‌های Catalog را می‌خواند و آن‌ها را به جواب سؤال‌های مدیران سرور گزارش و تیم‌های BI تبدیل می‌کند:

- **میزان استفاده:** کدام گزارش‌های SSRS واقعاً استفاده می‌شوند، توسط چند نفر و در چه ساعت‌هایی؟ مشاهده می‌شوند یا خروجی گرفته می‌شوند؟
- **کارایی:** کدام گزارش‌ها کند هستند و چند ردیف داده برمی‌گردانند؟
- **پاک‌سازی:** کدام گزارش‌ها ماه‌هاست که اجرا نشده‌اند؟
- **امنیت:** چه کسی به کدام گزارش دسترسی دارد و کدام آیتم‌ها برای `Everyone` باز هستند؟
- **پایداری:** کدام Subscriptionها و Cache Refreshها خطا می‌دهند؟

## امکانات

| | امکان | توضیح |
|---|---|---|
| 📊 | **تحلیل استفاده** | تعداد اجرا، کاربران فعال و گزارش‌های فعال، روند روزانه و Heat Map روز هفته × ساعت |
| 👁️ | **مشاهده در مقابل خروجی** | تفکیک مشاهده‌ی گزارش از خروجی گرفتن به PDF، Excel، Word و فرمت‌های دیگر |
| ⏱️ | **کارایی گزارش‌ها** | میانه‌ی زمان بارگذاری، میانه‌ی تعداد ردیف‌ها و درصد اجرای ناموفق هر گزارش |
| 👥 | **رفتار کاربران** | تعداد اجرای هر کاربر، تعداد کاربران یکتا در هر ساعت و آخرین اجرای هر کاربر از هر گزارش |
| 🔐 | **بررسی دسترسی‌ها** | کاربران دارای دسترسی به هر گزارش، کاربران فعال در مقابل غیرفعال، و گزارش‌های قابل دسترس برای `Everyone` |
| 📬 | **مانیتورینگ Subscription** | نوع رویداد، آخرین وضعیت و زمان آخرین اجرای هر Subscription و Cache Refresh |
| 📅 | **بازه‌ی زمانی منعطف** | فیلتر یک‌کلیکی برای امروز، ۷، ۳۰ و ۹۰ روز، ۶ ماه اخیر و از ابتدای سال |
| 🌐 | **دو زبانه** | نسخه‌ی فارسی و انگلیسی گزارش (نسخه‌ی فارسی یک صفحه‌ی اضافه برای گزارش‌های بدون استفاده دارد) |

## تصاویر

> همه‌ی تصاویر با داده‌ی تستی تهیه شده‌اند و تاریخ‌ها شمسی هستند. توضیح هر تصویر در [README انگلیسی](README.md#screenshots) آمده است.

<table>
  <tr>
    <td width="50%"><img src="assets/screenshots/01-home.png" alt="صفحه‌ی اصلی داشبورد مانیتورینگ SSRS"><p align="center"><b>صفحه‌ی اصلی</b></p></td>
    <td width="50%"><img src="assets/screenshots/02-kpi-overview.png" alt="شاخص‌های کلیدی SSRS"><p align="center"><b>شاخص‌های کلیدی</b></p></td>
  </tr>
  <tr>
    <td><img src="assets/screenshots/03-usage-overview.png" alt="نمای کلی استفاده از گزارش‌های SSRS"><p align="center"><b>نمای کلی استفاده</b></p></td>
    <td><img src="assets/screenshots/04-report-visits.png" alt="گزارش‌ها بر اساس تعداد اجرا و اجرای ناموفق"><p align="center"><b>اجرای گزارش‌ها</b></p></td>
  </tr>
  <tr>
    <td><img src="assets/screenshots/05-users-activity.png" alt="کاربران و دسترسی‌ها در SSRS"><p align="center"><b>کاربران و دسترسی‌ها</b></p></td>
    <td><img src="assets/screenshots/06-reports-detail.png" alt="جزئیات و کارایی گزارش‌های SSRS"><p align="center"><b>جزئیات گزارش‌ها</b></p></td>
  </tr>
  <tr>
    <td><img src="assets/screenshots/07-execution-detail.png" alt="جزئیات اجرای گزارش‌ها"><p align="center"><b>جزئیات اجرا</b></p></td>
    <td><img src="assets/screenshots/08-subscription-monitoring.png" alt="مانیتورینگ Subscriptionهای SSRS"><p align="center"><b>مانیتورینگ Subscription</b></p></td>
  </tr>
</table>

## شروع سریع

۱. یکی از فایل‌های `.pbix` را از پوشه‌ی [`dashboard/`](https://github.com/MostafaTabiefar/Reporting-Service-SSRS-Monitoring/tree/main/dashboard) دانلود کنید (نسخه‌ی `FA` فارسی است) و با Power BI Desktop باز کنید.

۲. از مسیر *Home ← Transform data ← Edit parameters* مقدار **Server** و **Database** (مثلاً `ReportServer`) را وارد کنید.

۳. روی **Refresh** بزنید تا داده‌های سرور شما بارگذاری شود.

راهنمای کامل، شامل پیش‌نیازها، انتشار و رفع اشکال: **[How to use the dashboard](docs/how-to-use.md)** (انگلیسی)

> **نکته:** SSRS به‌طور پیش‌فرض فقط **۶۰ روز** از تاریخچه‌ی اجرا را نگه می‌دارد. برای اینکه نمای ۶ ماهه و سالانه کامل باشد، این مقدار را به ۳۶۶ روز افزایش دهید. توضیحات در [Execution log retention](docs/execution-log-retention.md).

## تعریف شاخص‌ها

| شاخص | تعریف |
|---|---|
| **اجرا (Execution)** | هر بار اجرای یک گزارش توسط کاربر، یعنی مشاهده‌ی آن در مرورگر یا خروجی گرفتن از آن (PDF، Excel، Word و …) |
| **مشاهده / خروجی** | تفکیک اجراها به مشاهده‌ی تعاملی و خروجی گرفتن |
| **کاربران فعال** | تعداد کاربران یکتایی که در بازه‌ی انتخابی دست‌کم یک گزارش را اجرا کرده‌اند |
| **گزارش‌های فعال** | تعداد گزارش‌های یکتایی که در بازه‌ی انتخابی دست‌کم یک بار اجرا شده‌اند |
| **کاربران دارای دسترسی** | تعداد کاربران یکتایی که روی گزارش نقش (Role) دارند |
| **درصد اجرای موفق** | سهم اجراهایی که بدون خطا انجام شده‌اند |
| **میانگین اجرای روزانه** | تعداد اجرا تقسیم بر تعداد روزهای بازه |
| **میانه‌ی زمان بارگذاری** | میانه‌ی زمان بارگذاری گزارش: دریافت داده + پردازش + رندر |
| **گزارش‌های با دسترسی Everyone** | گزارش‌هایی که گروه `Everyone` روی آن‌ها دسترسی دارد. این موارد را از نظر اشتراک‌گذاری بیش از حد بررسی کنید. |
| **گزارش‌های دارای Subscription** | گزارش‌هایی که دست‌کم یک Subscription یا Cache Refresh دارند |
| **خطا در Subscription** | Subscriptionها و Cache Refreshهایی که آخرین اجرای آن‌ها ناموفق بوده است |

## مدل داده

<img src="assets/data-model.png" alt="مدل داده‌ی ستاره‌ای داشبورد مانیتورینگ SSRS" width="850">

## کوئری‌های SQL

اگر داده‌ها را بدون Power BI لازم دارید، پوشه‌ی [`queries/`](queries/README.md) شامل کوئری‌های T-SQL مستقلی است که می‌توانید در SSMS روی دیتابیس `ReportServer` اجرا کنید:

| کوئری | پاسخ به |
|---|---|
| [Subscription monitoring](queries/subscription-monitoring.sql) | کدام Subscriptionها و Cache Refreshها خطا می‌دهند؟ |
| [Resource-consuming reports](queries/resource-consuming-reports.sql) | کدام گزارش‌ها کندترند و زمان صرف دریافت داده، پردازش یا رندر می‌شود؟ |
| [Unused reports](queries/unused-reports.sql) | کدام گزارش‌ها در *N* روز اخیر اجرا نشده‌اند؟ |
| [User access](queries/user-access.sql) | چه کسی به هر آیتم دسترسی دارد و آخرین بار کی آن را اجرا کرده؟ |
| [Execution log retention](queries/execution-log-retention.sql) | سرور چند روز تاریخچه نگه می‌دارد؟ |

**برای DBA** (از بررسی سلامت سرور شروع کنید):

| کوئری | پاسخ به |
|---|---|
| [Server health check](queries/server-health-check.sql) | الان چه مشکلی روی سرور گزارش وجود دارد؟ |
| [Running now](queries/running-now.sql) | کدام گزارش‌ها در حال اجرا هستند و آیا صف Subscriptionها گیر کرده؟ |
| [Failed executions](queries/failed-executions.sql) | چه چیزی، برای چه کسی و چرا خطا می‌دهد؟ |
| [E-mail failed jobs](queries/email-failed-jobs.sql) | چطور Jobهای خطاخورده‌ی SQL Agent و Subscriptionهای ناموفق را در یک ایمیل دریافت کنم؟ |
| [Create the e-mail job](queries/create-email-job.sql) | چطور این ایمیل هر ساعت به‌صورت خودکار ارسال شود؟ |
| [Subscriptions and Agent jobs](queries/subscription-schedules.sql) | هر Job در SQL Agent مربوط به کدام گزارش است و چرا اجرا نشده؟ |
| [Orphaned Agent jobs](queries/orphaned-agent-jobs.sql) | کدام Jobهای Report Server در SQL Agent بی‌صاحب مانده‌اند و قابل حذف‌اند؟ |
| [Peak load](queries/peak-load.sql) | سرور چه ساعت‌هایی شلوغ‌تر است و بهترین زمان نگهداری کی است؟ |
| [Catalog storage](queries/catalog-storage.sql) | چرا دیتابیس Report Server بزرگ شده؟ |
| [Permission audit](queries/permission-audit.sql) | چه کسانی ادمین‌اند و چه چیزهایی برای `Everyone` باز است؟ |
| [Recent changes](queries/recent-changes.sql) | قبل از شروع مشکل چه چیزی تغییر کرده؟ |
| [Data sources](queries/data-sources.sql) | هر گزارش از کدام Data Source استفاده می‌کند و کدام ارجاع‌ها خراب‌اند؟ |
| [Slow datasets](queries/slow-datasets.sql) | کدام Dataset باعث کندی گزارش است؟ |
| [Performance regression](queries/performance-regression.sql) | کدام گزارش‌ها نسبت به قبل کندتر شده‌اند؟ |
| [Cache candidates](queries/cache-candidates.sql) | کدام گزارش‌ها بهتر است Cache شوند؟ |
| [Heavy exports](queries/heavy-exports.sql) | چه کسانی از گزارش‌ها به‌عنوان منبع داده خروجی می‌گیرند؟ |

## پرسش‌های متداول

**این داشبورد با کدام نسخه‌های SSRS کار می‌کند؟**

داشبورد و کوئری‌ها جدول‌های استاندارد Catalog در SSRS را می‌خوانند و برای SQL Server Reporting Services 2016 و بالاتر نوشته شده‌اند. نسخه‌های قدیمی‌تر ممکن است به تغییرات جزئی نیاز داشته باشند.

**آیا چیزی روی سرور گزارش تغییر می‌کند؟**

خیر. همه‌چیز فقط خواندنی است، به‌جز دستور اختیاری `UPDATE` در [`execution-log-retention.sql`](queries/execution-log-retention.sql) که خودتان اجرا می‌کنید.

**برای گزارش‌های Power BI روی Power BI Report Server چه کنم؟**

از پروژه‌ی **[Report Server Monitoring](https://github.com/MostafaTabiefar/Report-Server-Monitoring)** استفاده کنید که مخصوص گزارش‌های Power BI روی Power BI Report Server است.

## پیش‌نیازها

- SQL Server Reporting Services (SSRS) نسخه‌ی ۲۰۱۶ یا بالاتر
- Power BI Desktop
- دسترسی خواندن (`db_datareader`) روی دیتابیس `ReportServer`

## پروژه‌های مرتبط

- **[Report Server Monitoring](https://github.com/MostafaTabiefar/Report-Server-Monitoring)**: داشبورد مانیتورینگ برای گزارش‌های Power BI روی Power BI Report Server
- **[تقویم شمسی در Power Query](https://github.com/MostafaTabiefar/Shamsi-Persian-Calendar-in-Power-Query)**: جدول تاریخ شمسی برای Power BI و Excel
- **[DAX Best Practices](https://github.com/MostafaTabiefar/DAX-Best-Practices)**: الگوهای آماده‌ی DAX برای Power BI

## مشارکت

پیشنهاد، گزارش باگ و بهبود با کمال میل پذیرفته می‌شود. یک [Issue](https://github.com/MostafaTabiefar/Reporting-Service-SSRS-Monitoring/issues) باز کنید یا Pull Request بفرستید.

## سازنده

**Mostafa Tabiefar**

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Mostafa%20Tabiefar-0A66C2?logo=linkedin&logoColor=white)](https://linkedin.com/in/mostafa-tabiefar)
[![GitHub](https://img.shields.io/badge/GitHub-MostafaTabiefar-181717?logo=github)](https://github.com/MostafaTabiefar)

## مجوز

این پروژه تحت [مجوز MIT](LICENSE) منتشر شده است.

</div>
