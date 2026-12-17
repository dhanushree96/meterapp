# Meter Reports Portal (TNPDCL / TNGECL)

A PHP and MySQL/MariaDB web application for storing, searching, creating, and printing official electricity meter commissioning, defective-meter replacement, and meter-change calculation reports in standardized TNGECL / TNPDCL formats.

* **Live App:** [https://meterapp.infinityfreeapp.com/login.php](https://meterapp.infinityfreeapp.com/login.php)
* **Stack:** PHP 8.2 (`mysqli`, `utf8mb4`), MySQL/MariaDB, HTML5/CSS3 (`@media print`), Vanilla JS

---

## Key Features

* **Authentication (`login.php`, `logout.php`):** Session-based login supporting `password_verify()` bcrypt hashes and legacy plain-text passwords.
* **5-Tab Report Browser (`index.php`):** Filters by **New Commissioned**, **Defective Meter Replacement**, **Metering Set Change**, **Meter Calibration**, and **Meter Change** using Year, Month, Service Number, and Service Name.
* **Official Report Renderer & PDF Export (`meter_database.php`):** Dispatches letter and C1–C5 calculation layouts, 36 import/export registers, bulk-feeder attachments, and scanned signatures (`signatures/*.png`) with print-ready PDF export (`window.print()`).
* **New Report Form (`new_report.php`):** Transactional entry form with duplicate checks on `(service_number, month, year)`, editable **CL/CTR/PTR/MF** fields, and automatic Service Number sync.
* **Admin Panel (`admin.php`):** Direct backend form to add `services` and insert/update `meter_records`.

---

## Report Layout Mapping

| Tab (`category`) | Layout (`report_type`) | Tables Used |
|---|---|---|
| `new_commission` | `COMMISSIONING`, `COMMISSIONING_BULK_MF_CHANGE` | `services`, `meter_records`, `bulk_meter_records` |
| `new_commission` | `NEW_ENTRY` | `services`, `meter_records`, `released_meter_readings` |
| `defective_replacement` | `DEFECTIVE_METER_REPLACEMENT` | `services`, `meter_records`, `released_meter_readings` |
| `meter_change` | `METER_CHANGE_CALC` | `services`, `meter_records`, `meter_change_calcs` |
| `metering_set_change` / `meter_calibration` | — *(No reports added yet)* | `services`, `meter_records` |

---

## Project Structure

```text
meterapp/
├── db.php                 # Shared mysqli connection (local XAMPP or live host)
├── login.php / logout.php # Session auth and cleanup
├── index.php              # 5-tab portal and service lookup
├── new_report.php         # Transactional new report entry
├── meter_database.php     # Official report view & PDF print
├── admin.php              # Backend service & record upsert
├── signatures/            # Scanned signature PNGs (eclouds, natesan, oceanic)
├── sql/                   # Schema, full dump, and migrations (keep off live server)
└── screenshots/           # UI walkthrough screenshots (local/docs only)
