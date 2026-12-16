# Meter Reports Portal (TNPDCL / TNGECL)

Web app that stores official meter test and commissioning reports and shows them in the
official letter format (print-ready, "Download Official PDF" uses the browser's print dialog).

Stack: HTML, CSS, PHP (mysqli), MySQL/MariaDB on local XAMPP. Database name: `meter_db`.

> **READ FIRST: which files are the latest?**
> The PHP files in this package are the versions last prepared during development.
> If the live copy in `C:\xampp\htdocs\meterapp\` differs (for example the 7-part new commission
> form and the defective-meter entry form shown in `screenshots/`), the live copy is newer.
> Always check against the live folder, and import the live database export
> (`meter_db_export.sql`, exported from phpMyAdmin) instead of re-running the scripts in `sql/`.

## Run it locally
1. Install XAMPP, start **Apache** and **MySQL**.
2. Copy this `meterapp` folder to `C:\xampp\htdocs\meterapp`.
3. In phpMyAdmin (`http://localhost/phpmyadmin/`) create database `meter_db` and import
   `meter_db_export.sql` (full export of the live database).
4. Add a login user (SQL tab):
   `INSERT INTO users (username, password) VALUES ('new_user', 'your_password');`
5. Open `http://localhost/meterapp/login.php`.

## Files
| File | Purpose |
|---|---|
| `db.php` | MySQL connection (host localhost, user root, empty password, DB `meter_db`) |
| `login.php`, `logout.php` | Session login / logout (`$_SESSION['user_id']`, `$_SESSION['username']`) |
| `index.php` | Home page with the 5 category tabs and Year / Month / Service Number / Service Name filters. The New Commissioned tab lets the user type a new service number and name |
| `new_report.php` | Entry form for a new report (Natesan layout: From, To, Lr No, Sub, Ref, readings table, closing lines) |
| `meter_database.php?service_id=N` | Renders one official report. The layout is chosen from `meter_records.report_type` |
| `admin.php` | Older back-end entry panel (see known issues) |
| `access_links.txt` | Useful URLs and SQL snippets |
| `signatures/` | Scanned signature PNGs used on some reports (`meter_records.sign_image`) |
| `sql/` | Scripts used while building the data (see below) |
| `screenshots/` | Screen walkthrough images |

## Tabs (meter_records.category)
| Key | Tab |
|---|---|
| `new_commission` | New Commissioned |
| `defective_replacement` | Defective Meter Replacement |
| `metering_set_change` | Metering Set Change (no reports yet) |
| `meter_calibration` | Meter Calibration (no reports yet) |
| `meter_change` | Meter Change |

## Report layouts (meter_records.report_type)
`category` decides the tab. `report_type` decides the layout drawn by `meter_database.php`. Do not
put tab labels in `report_type`.

| report_type | Layout |
|---|---|
| `COMMISSIONING`, `COMMISSIONING_BULK_MF_CHANGE` | Letter + plant-end meter details and readings + bulk-feeder section (Oceanic Media, Eclouds Eyarthi) |
| `DEFECTIVE_METER_REPLACEMENT` | Defective meter replacement letter (Natesan Synchrocones) |
| `NEW_ENTRY` | Natesan-style layout for reports entered through `new_report.php`; ending text comes from `end_block` |
| `METER_CHANGE_CALC` | Calculation sheet, no letter (Ramco Cements, two services) |

## Database tables
- `services` (id, service_number, service_name, month, year)
- `meter_records` (one row per report, linked by `service_id`): letter fields (`lr_no`, `letter_date`,
  `from_block`, `to_address`, `subject_text`, `ref_text`, `body_text`, `footer_note`, `copy_to`,
  `end_block`), parameters (`cl`, `ctr`, `ptr`, `mf`), meter details, the 36 reading columns
  (`kwh_imp_main`, `kwh_imp_chk`, ... `kvah_exp_chk`), `report_type`, `category`, `sign_image`
- `bulk_meter_records` (bulk-feeder section of commissioning reports)
- `released_meter_readings` (final readings of the released meter, defective-meter reports)
- `meter_change_calcs` (Ramco Initial / Final / Diff / Total Units rows and combined summary)
- `users` (login)

Missing values are stored as NULL and shown as a dash. Never store 0 for a value that is not in the source.

## sql/ scripts (history, in the order they were run)
1. `meter_db_full_inserts.sql` : added columns and tables, inserted the 4 source reports (run once only)
2. `cleanup_old_duplicates.sql` : removed older duplicate rows
3. `category_tabs.sql` : added `category` and filled it from `report_type`
4. `signature_images.sql` : added `sign_image` and linked the 3 signature files
5. `new_entry_support.sql` : added `end_block` for `new_report.php`

If you import the live export, these have already been applied. Do not run them again.

## Known issues / suggested work
- **Security (important before any real deployment):** `admin.php` and parts of `login.php` build SQL from
  user input (SQL injection risk); `login.php` accepts plain-text passwords; `db.php` uses root with no password.
  Use prepared statements (as in `index.php` and `new_report.php`), hash passwords with `password_hash`,
  and create a limited MySQL user.
- `admin.php` is outdated: it does not set `report_type` / `category` and does not know the newer columns.
- `new_report.php` copies fixed meter details from the Natesan report (defective meter L&T 22000079, new meter
  Schneider 26003644, metering set ASCOTT 115257, CL 1x250KW, CTR 15/5A, PTR 11000/110V, MF 300). Make these editable if needed.
- Empty tabs: Metering Set Change and Meter Calibration have no source reports yet.
- Dates in `letter_date` / `sign_date` are stored as text in dd.mm.yyyy.

## Source-data notes (verified against the original PDFs)
- Spelling mistakes in the originals are kept on purpose ("Enginner", "INTERMITENT", "Chennaip", "Vadasiruvallur"
  vs "Vadasiruvalur"). Do not "correct" them if reports must match the originals.
- Unverified readings from blurry scans: Oceanic "From" prefix (stored as "Er."), Eclouds main meter serial
  (stored as TOA01667, the scan may read T0A01667). Check against the paper originals.
- Eclouds is filed under New Commissioned. It also changes the bulk metering set (3098 to 4321), so it could also
  belong under Metering Set Change.

## Data confidentiality
The database contains real service numbers, company names and meter readings from official reports.
Share the export only with people authorised to see it, and use dummy data for demos and screenshots.
