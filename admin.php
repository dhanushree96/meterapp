<?php
session_start();
if (!isset($_SESSION['user_id'])) {
    header("Location: login.php");
    exit();
}

include 'db.php';

function esc($v) {
    return htmlspecialchars((string)$v, ENT_QUOTES, 'UTF-8');
}

$categories = [
    'new_commission'        => ['New Commissioned', 'COMMISSIONING'],
    'defective_replacement' => ['Defective Meter Replacement', 'DEFECTIVE_METER_REPLACEMENT'],
    'metering_set_change'   => ['Metering Set Change', 'COMMISSIONING'],
    'meter_calibration'     => ['Meter Calibration', 'COMMISSIONING'],
    'meter_change'          => ['Meter Change', 'METER_CHANGE_CALC'],
];

$reading_cols = [
    'kwh_imp_main', 'kwh_imp_chk',
    'rate_a_imp_main', 'rate_a_imp_chk', 'rate_b_imp_main', 'rate_b_imp_chk',
    'rate_c_imp_main', 'rate_c_imp_chk', 'rate_d_imp_main', 'rate_d_imp_chk',
    'rate_e_imp_main', 'rate_e_imp_chk',
    'kvarh_imp_lag_main', 'kvarh_imp_lag_chk', 'kvarh_imp_lead_main', 'kvarh_imp_lead_chk',
    'kvah_imp_main', 'kvah_imp_chk',
    'kwh_exp_main', 'kwh_exp_chk',
    'rate_a_exp_main', 'rate_a_exp_chk', 'rate_b_exp_main', 'rate_b_exp_chk',
    'rate_c_exp_main', 'rate_c_exp_chk', 'rate_d_exp_main', 'rate_d_exp_chk',
    'rate_e_exp_main', 'rate_e_exp_chk',
    'kvarh_exp_lag_main', 'kvarh_exp_lag_chk', 'kvarh_exp_lead_main', 'kvarh_exp_lead_chk',
    'kvah_exp_main', 'kvah_exp_chk',
];

$msg = "";
$is_error = false;

// Handle adding a new Service with Month and Year
if (isset($_POST['add_service'])) {
    $srv_no   = trim($_POST['service_number'] ?? '');
    $srv_name = trim($_POST['service_name'] ?? '');
    $month    = trim($_POST['month'] ?? '');
    $year     = trim($_POST['year'] ?? '');

    try {
        $stmt = $conn->prepare("INSERT INTO services (service_number, service_name, month, year) VALUES (?, ?, ?, ?)");
        $stmt->bind_param('ssss', $srv_no, $srv_name, $month, $year);
        $stmt->execute();
        $stmt->close();
        $msg = "Service added successfully!";
    } catch (mysqli_sql_exception $ex) {
        $is_error = true;
        $msg = "Error: " . $ex->getMessage();
    }
}

// Handle adding or updating a Meter Record
if (isset($_POST['add_record'])) {
    $service_id   = (int)($_POST['service_id'] ?? 0);
    $reading_date = trim($_POST['reading_date'] ?? '');
    $cl           = trim($_POST['cl'] ?? '');
    $ctr          = trim($_POST['ctr'] ?? '');
    $ptr          = trim($_POST['ptr'] ?? '');
    $mf           = trim($_POST['mf'] ?? '');
    $meter_make   = trim($_POST['meter_make'] ?? '');
    $modem_make   = trim($_POST['modem_make'] ?? '');
    $modem_serial = trim($_POST['modem_serial'] ?? '');
    $category     = $_POST['category'] ?? 'new_commission';
    if (!isset($categories[$category])) {
        $category = 'new_commission';
    }
    $report_type = $categories[$category][1];

    try {
        $srv_st = $conn->prepare("SELECT month, year FROM services WHERE id = ? LIMIT 1");
        $srv_st->bind_param('i', $service_id);
        $srv_st->execute();
        $srv_data = $srv_st->get_result()->fetch_assoc();
        $srv_st->close();

        if (!$srv_data) {
            throw new RuntimeException("Selected service was not found.");
        }
        $month = $srv_data['month'];
        $year  = $srv_data['year'];

        $reading_vals = [];
        foreach ($reading_cols as $col) {
            $raw = trim($_POST[$col] ?? '');
            $reading_vals[] = ($raw === '') ? null : $raw;
        }

        $chk_st = $conn->prepare("SELECT id FROM meter_records WHERE service_id = ? LIMIT 1");
        $chk_st->bind_param('i', $service_id);
        $chk_st->execute();
        $exists = $chk_st->get_result()->num_rows > 0;
        $chk_st->close();

        if ($exists) {
            $set_parts = [
                "category = ?",
                "report_type = ?",
                "reading_date = ?",
                "cl = ?",
                "ctr = ?",
                "ptr = ?",
                "mf = ?",
                "meter_make = ?",
                "modem_make = ?",
                "modem_serial = ?",
            ];
            foreach ($reading_cols as $col) {
                $set_parts[] = "$col = ?";
            }
            $sql = "UPDATE meter_records SET " . implode(', ', $set_parts) . " WHERE service_id = ?";
            $params = array_merge(
                [$category, $report_type, $reading_date, $cl, $ctr, $ptr, $mf, $meter_make, $modem_make, $modem_serial],
                $reading_vals,
                [$service_id]
            );
            $types = str_repeat('s', 10 + count($reading_vals)) . 'i';
        } else {
            $cols = array_merge(
                ['service_id', 'month', 'year', 'category', 'report_type', 'reading_date', 'cl', 'ctr', 'ptr', 'mf', 'meter_make', 'modem_make', 'modem_serial'],
                $reading_cols
            );
            $ph = implode(', ', array_fill(0, count($cols), '?'));
            $sql = "INSERT INTO meter_records (" . implode(', ', $cols) . ") VALUES ($ph)";
            $params = array_merge(
                [$service_id, $month, $year, $category, $report_type, $reading_date, $cl, $ctr, $ptr, $mf, $meter_make, $modem_make, $modem_serial],
                $reading_vals
            );
            $types = 'i' . str_repeat('s', count($params) - 1);
        }

        $stmt = $conn->prepare($sql);
        $stmt->bind_param($types, ...$params);
        $stmt->execute();
        $stmt->close();
        $msg = "Meter record saved successfully!";
    } catch (Throwable $ex) {
        $is_error = true;
        $msg = "Error: " . $ex->getMessage();
    }
}
?>

<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>Admin - Entry Panel</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; background: #f9f9f9; }
        .box { background: white; padding: 20px; border-radius: 8px; margin-bottom: 20px; box-shadow: 0 0 5px rgba(0,0,0,0.1); }
        .grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 10px; }
        label { font-weight: bold; font-size: 13px; }
        input, select { width: 100%; padding: 6px; margin: 4px 0 10px 0; box-sizing: border-box; }
        button { background: #007bff; color: white; padding: 10px 15px; border: none; cursor: pointer; border-radius: 4px; }
        .alert { background: #d4edda; color: #155724; padding: 10px; margin-bottom: 15px; border-radius: 4px; }
        .alert.error { background: #f8d7da; color: #721c24; }
    </style>
</head>
<body>
    <p><a href="index.php">&larr; Back to Meter Reports</a></p>
    <h1>Backend Data Entry Panel</h1>

    <?php if(!empty($msg)): ?>
        <div class="alert <?php echo $is_error ? 'error' : ''; ?>"><?php echo esc($msg); ?></div>
    <?php endif; ?>

    <div class="box">
        <h2>1. Add Service (Service Number, Name, Month & Year)</h2>
        <form method="POST">
            <div class="grid">
                <div><label>Service Number:</label><input type="text" name="service_number" required></div>
                <div><label>Service Name:</label><input type="text" name="service_name" required></div>
                <div>
                    <label>Month:</label>
                    <select name="month" required>
                        <option value="">-- Choose --</option>
                        <option value="January">January</option><option value="February">February</option>
                        <option value="March">March</option><option value="April">April</option>
                        <option value="May">May</option><option value="June">June</option>
                        <option value="July">July</option><option value="August">August</option>
                        <option value="September">September</option><option value="October" selected>October</option>
                        <option value="November">November</option><option value="December">December</option>
                    </select>
                </div>
                <div>
                    <label>Year:</label>
                    <select name="year" required>
                        <option value="2024">2024</option>
                        <option value="2025">2025</option>
                        <option value="2026" selected>2026</option>
                        <option value="2027">2027</option>
                    </select>
                </div>
            </div>
            <button type="submit" name="add_service">Save Service</button>
        </form>
    </div>

    <div class="box">
        <h2>2. Add Meter Database Entry</h2>
        <form method="POST">
            <div class="grid">
                <div>
                    <label>Select Service:</label>
                    <select name="service_id" required>
                        <option value="">-- Select Service --</option>
                        <?php
                        $res = $conn->query("SELECT id, service_number, service_name, month, year FROM services ORDER BY id DESC");
                        while($r = $res->fetch_assoc()) {
                            echo "<option value='".(int)$r['id']."'>".esc($r['service_number'])." - ".esc($r['service_name'])." (".esc($r['month'])." ".esc($r['year']).")</option>";
                        }
                        ?>
                    </select>
                </div>
                <div>
                    <label>Category Tab:</label>
                    <select name="category" required>
                        <?php foreach ($categories as $key => $info): ?>
                            <option value="<?php echo esc($key); ?>"><?php echo esc($info[0]); ?></option>
                        <?php endforeach; ?>
                    </select>
                </div>
                <div><label>Reading Date:</label><input type="date" name="reading_date" required></div>
            </div>

            <h3>Top Parameters</h3>
            <div class="grid">
                <div><label>CL:</label><input type="text" name="cl" value="0.2s"></div>
                <div><label>CTR:</label><input type="text" name="ctr" value="100/5A"></div>
                <div><label>PTR:</label><input type="text" name="ptr" value="110V"></div>
                <div><label>MF:</label><input type="text" name="mf" value="1"></div>
            </div>

            <h3>Meter Details Header Info</h3>
            <div class="grid">
                <div><label>Make:</label><input type="text" name="meter_make" value="Secure"></div>
                <div><label>Modem Make:</label><input type="text" name="modem_make" value="L&T"></div>
                <div><label>Modem SNo:</label><input type="text" name="modem_serial" value="MD982341"></div>
            </div>

            <h3>Reading Table Data (Main / Check)</h3>
            <div class="grid">
                <div><label>KWH Import (Main/Check):</label><input type="number" step="0.01" name="kwh_imp_main" value="0.12"><input type="number" step="0.01" name="kwh_imp_chk" value="0.12"></div>
                <div><label>Rate A Imp (Main/Check):</label><input type="number" step="0.01" name="rate_a_imp_main" value="0.09"><input type="number" step="0.01" name="rate_a_imp_chk" value="0.09"></div>
                <div><label>Rate B Imp (Main/Check):</label><input type="number" step="0.01" name="rate_b_imp_main" value="0.00"><input type="number" step="0.01" name="rate_b_imp_chk" value="0.00"></div>
                <div><label>Rate C Imp (Main/Check):</label><input type="number" step="0.01" name="rate_c_imp_main" value="0.00"><input type="number" step="0.01" name="rate_c_imp_chk" value="0.00"></div>
                <div><label>Rate D Imp (Main/Check):</label><input type="number" step="0.01" name="rate_d_imp_main" value="0.02"><input type="number" step="0.01" name="rate_d_imp_chk" value="0.02"></div>
                <div><label>Rate E Imp (Main/Check):</label><input type="number" step="0.01" name="rate_e_imp_main" value="0.00"><input type="number" step="0.01" name="rate_e_imp_chk" value="0.00"></div>
                <div><label>KVArh Imp Lag (Main/Check):</label><input type="number" step="0.01" name="kvarh_imp_lag_main" value="0.07"><input type="number" step="0.01" name="kvarh_imp_lag_chk" value="0.06"></div>
                <div><label>KVArh Imp Lead (Main/Check):</label><input type="number" step="0.01" name="kvarh_imp_lead_main" value="0.01"><input type="number" step="0.01" name="kvarh_imp_lead_chk" value="0.01"></div>
                <div><label>KVAh Imp (Main/Check):</label><input type="number" step="0.01" name="kvah_imp_main" value="0.17"><input type="number" step="0.01" name="kvah_imp_chk" value="0.17"></div>

                <div><label>KWH Export (Main/Check):</label><input type="number" step="0.01" name="kwh_exp_main" value="0.21"><input type="number" step="0.01" name="kwh_exp_chk" value="0.21"></div>
                <div><label>Rate A Exp (Main/Check):</label><input type="number" step="0.01" name="rate_a_exp_main" value="0.21"><input type="number" step="0.01" name="rate_a_exp_chk" value="0.21"></div>
                <div><label>Rate B Exp (Main/Check):</label><input type="number" step="0.01" name="rate_b_exp_main" value="0.00"><input type="number" step="0.01" name="rate_b_exp_chk" value="0.00"></div>
                <div><label>Rate C Exp (Main/Check):</label><input type="number" step="0.01" name="rate_c_exp_main" value="0.00"><input type="number" step="0.01" name="rate_c_exp_chk" value="0.00"></div>
                <div><label>Rate D Exp (Main/Check):</label><input type="number" step="0.01" name="rate_d_exp_main" value="0.00"><input type="number" step="0.01" name="rate_d_exp_chk" value="0.00"></div>
                <div><label>Rate E Exp (Main/Check):</label><input type="number" step="0.01" name="rate_e_exp_main" value="0.00"><input type="number" step="0.01" name="rate_e_exp_chk" value="0.00"></div>
                <div><label>KVArh Exp Lag (Main/Check):</label><input type="number" step="0.01" name="kvarh_exp_lag_main" value="0.02"><input type="number" step="0.01" name="kvarh_exp_lag_chk" value="0.02"></div>
                <div><label>KVArh Exp Lead (Main/Check):</label><input type="number" step="0.01" name="kvarh_exp_lead_main" value="0.15"><input type="number" step="0.01" name="kvarh_exp_lead_chk" value="0.15"></div>
                <div><label>KVAh Exp (Main/Check):</label><input type="number" step="0.01" name="kvah_exp_main" value="0.30"><input type="number" step="0.01" name="kvah_exp_chk" value="0.30"></div>
            </div>

            <button type="submit" name="add_record" style="margin-top: 15px;">Save Complete Record</button>
        </form>
    </div>
</body>
</html>