Dashboard
=========

This is a simple static dashboard for the Data Warehouse project.

How to open
-----------
- Open `web/dashboard.html` in your web browser (double-click or right-click → Open With).
- The page contains an embedded summary of the latest ETL + quality-check run.

Notes
-----
- The dashboard is static: the summary is embedded in the HTML from the last run. To refresh values, re-run the ETL and checks, then update the embedded `summary` object in `dashboard.html` (or I can automate this step for you).
- For an interactive web app (live queries against SQL Server), I can scaffold a small Flask or Node.js API next. (Would require installing dependencies.)