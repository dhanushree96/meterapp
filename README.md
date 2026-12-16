# Meter Reports Portal (TNPDCL / TNGECL)

A server-rendered PHP and MySQL/MariaDB web application for storing, searching, creating, and printing official electricity meter commissioning, defective-meter replacement, and meter-change calculation reports in standardized TNGECL / TNPDCL formats.

It replaces manual word-processor formatting of complex 36-register energy meter tables, multi-party letter headers, bulk-feeder attachments, and Time-of-Day (C1–C5) calculation sheets with a structured database-backed workflow and print-ready official report views (`window.print()`).

---

## System Architecture

The application follows a classic monolithic LAMP/XAMPP architecture where PHP scripts handle session authentication, server-side HTML rendering, and `mysqli` prepared-statement queries against a single `meter_db` database.

```mermaid
flowchart TD
    Client["Browser Client<br/>(HTML5 / CSS3 / Print CSS / Vanilla JS)"]

    subgraph Auth["Authentication & Routing"]
        Login["login.php<br/>(Session Auth)"]
        Logout["logout.php<br/>(Session Destroy)"]
        Index["index.php<br/>(5-Tab Filter & Service Lookup)"]
    end

    subgraph Workflows["Entry & Report Modules"]
        NewReport["new_report.php<br/>(Transactional New Entry Form)"]
        Admin["admin.php<br/>(Backend Service & Record Upsert)"]
        Viewer["meter_database.php<br/>(Layout Dispatcher & PDF Print View)"]
    end

    subgraph Data["Database & Assets"]
        DB["db.php<br/>(mysqli / utf8mb4 Connection)"]
        MySQL[("MySQL / MariaDB: meter_db<br/>users, services, meter_records,<br/>bulk_meter_records,<br/>released_meter_readings,<br/>meter_change_calcs")]
        Assets["signatures/*.png<br/>(Scanned Signatures)"]
    end

    Client --> Login
    Client --> Logout
    Login -->|Authenticated Session| Index
    Index -->|Select Existing Report| Viewer
    Index -->|Create New Service Report| NewReport
    Client -->|Direct Admin Access| Admin
    NewReport -->|Redirect with service_id| Viewer
    Viewer -->|Loads Signature Images| Assets

    Login --> DB
    Index --> DB
    NewReport --> DB
    Admin --> DB
    Viewer --> DB
    DB --> MySQL
```

### Report Layout Dispatching
`index.php` filters records by `meter_records.category` (which determines the UI tab), while `meter_database.php?service_id=<id>` renders the document structure from `meter_records.report_type`:

| `meter_records.category` (Tab) | `meter_records.report_type` (Layout) | Data Tables Used |
|---|---|---|
| `new_commission` | `COMMISSIONING`, `COMMISSIONING_BULK_MF_CHANGE` | `services`, `meter_records`, `bulk_meter_records` |
| `new_commission` | `NEW_ENTRY` | `services`, `meter_records`, `released_meter_readings` |
| `defective_replacement` | `DEFECTIVE_METER_REPLACEMENT` | `services`, `meter_records`, `released_meter_readings` |
| `meter_change` | `METER_CHANGE_CALC` | `services`, `meter_records`, `meter_change_calcs` |
| `metering_set_change` | — *(No reports added yet)* | `services`, `meter_records` |
| `meter_calibration` | — *(No reports added yet)* | `services`, `meter_records` |

---

## Key Features

- **Session-Based Authentication (`login.php`, `logout.php`)**
  - Authenticates users via prepared statements against `users`.
  - Supports both `password_verify()` bcrypt hashes and legacy plain-text passwords.
  - Protects `index.php`, `new_report.php`, `meter_database.php`, and `admin.php` via `$_SESSION['user_id']`.
- **5-Tab Report Browser & Smart Filtering (`index.php`)**
  - Organizes reports into **New Commissioned**, **Defective Meter Replacement**, **Metering Set Change**, **Meter Calibration**, and **Meter Change**.
  - On **New Commissioned**, populates a rolling 5-year dropdown (current year down to 4 years prior), all 12 months, and `<datalist>` inputs so users can select an existing service or type a new service number and name to create a report.
  - On archive tabs, dynamically filters Year, Month, Service Number, and Service Name from saved records and displays an empty-state banner when no reports exist.
- **Multi-Format Official Report Renderer & PDF Export (`meter_database.php`)**
  - Renders official TNGECL letters (`COMMISSIONING`, `COMMISSIONING_BULK_MF_CHANGE`, `DEFECTIVE_METER_REPLACEMENT`, `NEW_ENTRY`) as well as multi-block C1–C5 unit calculation sheets (`METER_CHANGE_CALC`).
  - Displays 36 import/export register columns (kWh, Rates A–E, kVArh Lag/Lead, kVAh across Main and Check meters), optional bulk-feeder attachments, and scanned signature PNGs (`signatures/*.png`) or `Sd/-` blocks.
  - Formats missing (`NULL` or empty) readings as an em-dash (`—`) rather than substituting `0.00`.
  - Includes `@media print` styling and a **Download Official PDF** button (`window.print()`).
- **Transactional New Report Entry Form (`new_report.php`)**
  - Pre-fills service details passed from `index.php` and performs duplicate checks on `(service_number, month, year)`.
  - Includes manually editable **CL**, **CTR**, **PTR**, and **MF** fields alongside standard Natesan-style defective/new meter and metering-set specifications.
  - Automatically syncs the typed Service Number into the readings paragraph via JavaScript.
  - Inserts into `services`, `meter_records`, and `released_meter_readings` inside a MySQL transaction (`begin_transaction()` / `commit()`) and redirects straight to the generated report.
- **Backend Data Entry Panel (`admin.php`)**
  - Provides a direct form to add rows to `services` and insert or update `meter_records` (category tab, mapped `report_type`, reading date, CL/CTR/PTR/MF, meter/modem info, and all 36 main/check reading values) using prepared statements.

---

## Tech Stack

- **Backend:** PHP 8.2 (`mysqli` extension with `utf8mb4` encoding, native PHP sessions)
- **Database:** MariaDB 10.4 / MySQL (`meter_db`, InnoDB engine, `utf8mb4`)
- **Frontend:** HTML5, CSS3 (embedded stylesheets + `@media print`), Vanilla JavaScript
- **Web Server / Local Tooling:** XAMPP (Apache 2.4 + MariaDB + phpMyAdmin)

---

## Project Structure

```text
meterapp/
├── README.md                  # Project documentation
├── access_links.txt           # Quick reference URLs and SQL snippets
├── db.php                     # Shared mysqli connection (localhost, root, meter_db, utf8mb4)
├── login.php                  # User login form and session initialization
├── logout.php                 # Session cleanup and redirect to login
├── index.php                  # 5-tab report portal with filters and new-report routing
├── new_report.php             # Transactional entry form for new reports (NEW_ENTRY)
├── meter_database.php         # Official report renderer and print-to-PDF view
├── admin.php                  # Backend data entry panel for services and meter_records
├── signatures/                # Scanned signature PNGs linked by meter_records.sign_image
│   ├── eclouds.png
│   ├── natesan.png
│   └── oceanic.png
├── sql/                       # Database schema, full export, and incremental migration scripts
│   ├── init_schema.sql        # Base table definitions (users, services, meter_records)
│   ├── meter_db_export.sql    # Full phpMyAdmin SQL dump of meter_db (tables + data)
│   ├── meter_db_full_inserts.sql # Adds auxiliary tables/columns and inserts 4 source reports
│   ├── category_tabs.sql      # Adds and populates meter_records.category
│   ├── signature_images.sql   # Adds and populates meter_records.sign_image
│   ├── new_entry_support.sql  # Adds meter_records.end_block for new_report.php
│   └── cleanup_old_duplicates.sql # Utility script to deduplicate older service rows
└── screenshots/               # UI walkthrough screenshots (01 through 15)
```

---

## Getting Started (Installation & Setup)

### Prerequisites
- **XAMPP** (Apache + MySQL/MariaDB + PHP 8.x + phpMyAdmin), or PHP 8.x + MySQL/MariaDB installed locally.

### Configuration
Database settings are defined directly in `db.php` (no `.env` file is used):

```php
$host = 'localhost';
$username = 'root';
$password = '';
$database = 'meter_db';
```

> **Security Note:** Before any non-local deployment, update `db.php` to use a dedicated least-privilege MySQL user with a strong password.

### 1. Place the Project in Your Web Root
- **Windows (XAMPP):** Copy `meterapp` to `C:\xampp\htdocs\meterapp`.
- **macOS (XAMPP):** Copy the folder into `/Applications/XAMPP/htdocs/meterapp` with readable permissions:
  ```bash
  cp -R /path/to/meterapp /Applications/XAMPP/htdocs/meterapp
  chmod -R a+rX /Applications/XAMPP/htdocs/meterapp
  ```
  *(Avoid symlinking directly from `~/Desktop` on macOS, as Apache running as `daemon` cannot traverse Desktop privacy permissions and will return `403 Forbidden`.)*

### 2. Start Apache & MySQL
Open the XAMPP Control Panel (or `/Applications/XAMPP/manager-osx.app` on macOS) and start **Apache** and **MySQL**.

### 3. Initialize the `meter_db` Database
Choose **one** of the following options:

- **Option A — Import the full phpMyAdmin dump (Recommended):**
  1. Open `http://localhost/phpmyadmin/` and create a database named `meter_db` (`utf8mb4_unicode_ci`).
  2. Import `sql/meter_db_export.sql`.

- **Option B — Initialize from scratch via SQL scripts:**
  Run the scripts in order (via phpMyAdmin SQL tab or CLI):
  ```bash
  mysql -u root < sql/init_schema.sql
  mysql -u root meter_db < sql/meter_db_full_inserts.sql
  mysql -u root meter_db < sql/category_tabs.sql
  mysql -u root meter_db < sql/signature_images.sql
  mysql -u root meter_db < sql/new_entry_support.sql
  ```
  *(Do not re-run these incremental scripts if you already imported `sql/meter_db_export.sql`.)*

### 4. Create a Login User
Ensure at least one user exists in `meter_db.users` (using a `password_hash()` bcrypt hash or plain text):

```sql
USE meter_db;
INSERT INTO users (username, password) VALUES ('admin', 'your_password');
```

### 5. Run & Access the App
Open `http://localhost/meterapp/login.php` in your browser.

*(Alternative without Apache: once MySQL is running, run `php -S localhost:8000` inside the project directory and open `http://localhost:8000/login.php`.)*

---

## Usage Workflow

1. **Sign In (`login.php`):** Enter your credentials from the `users` table to start a session and redirect to `index.php`.
2. **Browse & Filter Reports (`index.php`):**
   - Switch between the 5 category tabs at the top.
   - Select **Year**, **Month**, **Service Number**, and **Service Name** to resolve an existing report and click **Open Official Meter Report** (opens `meter_database.php?service_id=<id>` in a new tab).
3. **Create a New Report (`new_report.php`):**
   - In the **New Commissioned** tab, either type an unregistered Service Number and Service Name and click **Continue** → **Create New Report**, or click **➕ Add New Report** at the bottom of the section.
   - Enter the **CL**, **CTR**, **PTR**, and **MF** parameters, letter fields (`From`, `To`, `Lr No`, `Sub`, `Ref`), released/new meter readings, and closing `end_block`, then click **Save Report**.
4. **View & Export Official PDF (`meter_database.php`):**
   - Review the formatted official report or calculation sheet and click **Download Official PDF** to save/print via the browser's print dialog.
5. **Backend Entry (`admin.php`):**
   - Navigate to `http://localhost/meterapp/admin.php` to manually register services or insert/update raw `meter_records` rows across any category tab.
6. **Sign Out (`logout.php`):** Click **Logout** in the top-right header bar of `index.php` to end your session.

---

## Data & Source Notes

- **Original Scan Fidelity:** Spelling in stored source records (e.g., `"Enginner"`, `"INTERMITENT"`, `"Chennaip"`, `"Vadasiruvallur"` vs `"Vadasiruvalur"`) matches the original physical reports intentionally.
- **Data Confidentiality:** Sample records in `sql/` contain real service numbers, company names, and meter readings. Do not publish real customer exports publicly without authorization; use dummy data for public demos.
