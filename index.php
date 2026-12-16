<?php
session_start();

if (!isset($_SESSION['user_id'])) {
    header("Location: login.php");
    exit();
}

include 'db.php';

// The five tabs: key (stored in meter_records.category) => label
$tabs = [
    'new_commission' => 'New Commissioned',
    'defective_replacement' => 'Defective Meter Replacement',
    'metering_set_change' => 'Metering Set Change',
    'meter_calibration' => 'Meter Calibration',
    'meter_change' => 'Meter Change',
];

$tab = $_GET['tab'] ?? 'new_commission';
if (!isset($tabs[$tab]))
    $tab = 'new_commission';
$is_new_tab = ($tab === 'new_commission');   // this tab lets the user ADD a service number/name

$selected_year = trim($_GET['year'] ?? '');
$selected_month = trim($_GET['month'] ?? '');
$service_number = trim($_GET['service_number'] ?? '');
$service_name = trim($_GET['service_name'] ?? '');

function run($conn, $sql, $types, $params)
{
    $st = $conn->prepare($sql);
    $st->bind_param($types, ...$params);
    $st->execute();
    $res = $st->get_result();
    $out = [];
    while ($row = $res->fetch_assoc())
        $out[] = reset($row);
    $st->close();
    return $out;
}

$base = "FROM services s JOIN meter_records m ON m.service_id = s.id WHERE m.category = ?";

$all_months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

if ($is_new_tab) {
    $current_year = (int) date('Y');
    $years = array_map('strval', range($current_year, $current_year - 4));
    $months = $all_months;
} else {
    $years = run($conn, "SELECT DISTINCT s.year $base ORDER BY s.year DESC", 's', [$tab]);

    $months = [];
    if ($selected_year !== '') {
        $months = run($conn, "SELECT DISTINCT s.month $base AND s.year = ?", 'ss', [$tab, $selected_year]);
    }
}

$service_numbers = [];
$service_names = [];
if ($is_new_tab) {
    // suggestions: every service already saved in this tab (user can still type a new one)
    $service_numbers = run($conn, "SELECT DISTINCT s.service_number $base ORDER BY s.service_number", 's', [$tab]);
    $service_names = run($conn, "SELECT DISTINCT s.service_name $base ORDER BY s.service_name", 's', [$tab]);
} elseif ($selected_year !== '' && $selected_month !== '') {
    $service_numbers = run($conn, "SELECT DISTINCT s.service_number $base AND s.year = ? AND s.month = ?", 'sss', [$tab, $selected_year, $selected_month]);
    $service_names = run($conn, "SELECT DISTINCT s.service_name $base AND s.year = ? AND s.month = ?", 'sss', [$tab, $selected_year, $selected_month]);
}

// Does the chosen/typed combination match a saved report?
$resolved_service_id = '';
$can_resolve = $is_new_tab
    ? ($service_number !== '' || $service_name !== '')
    : ($selected_year !== '' && $selected_month !== '' && ($service_number !== '' || $service_name !== ''));
if ($can_resolve) {
    $sql = "SELECT s.id $base";
    $types = 's';
    $params = [$tab];
    if ($selected_year !== '') {
        $sql .= " AND s.year = ?";
        $types .= 's';
        $params[] = $selected_year;
    }
    if ($selected_month !== '') {
        $sql .= " AND s.month = ?";
        $types .= 's';
        $params[] = $selected_month;
    }
    if ($service_number !== '') {
        $sql .= " AND s.service_number = ?";
        $types .= 's';
        $params[] = $service_number;
    }
    if ($service_name !== '') {
        $sql .= " AND s.service_name = ?";
        $types .= 's';
        $params[] = $service_name;
    }
    $sql .= " ORDER BY s.id DESC LIMIT 1";
    $found = run($conn, $sql, $types, $params);
    if (!empty($found))
        $resolved_service_id = $found[0];
}

// link to the "add new report" form, carrying whatever the user already typed/selected
$new_link = 'new_report.php?' . http_build_query(array_filter([
    'service_number' => $service_number,
    'service_name' => $service_name,
    'month' => $selected_month,
    'year' => $selected_year,
], function ($v) {
    return $v !== ''; }));
?>
<!DOCTYPE html>
<html>

<head>
    <meta charset="utf-8">
    <title>Meter Reports</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #eef2f5;
            margin: 40px;
        }

        .card {
            background: white;
            padding: 30px;
            border-radius: 8px;
            max-width: 640px;
            margin: auto;
            box-shadow: 0 4px 10px rgba(0, 0, 0, 0.1);
        }

        .header-bar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }

        .logout-btn {
            background: #dc3545;
            color: white;
            padding: 6px 12px;
            text-decoration: none;
            border-radius: 4px;
            font-size: 13px;
            font-weight: bold;
        }

        .tabs {
            display: flex;
            flex-wrap: wrap;
            gap: 6px;
            margin-bottom: 22px;
            border-bottom: 2px solid #007bff;
            padding-bottom: 8px;
        }

        .tabs a {
            padding: 8px 12px;
            background: #e9ecef;
            color: #333;
            text-decoration: none;
            border-radius: 4px 4px 0 0;
            font-size: 13px;
            font-weight: bold;
        }

        .tabs a.active {
            background: #007bff;
            color: white;
        }

        select,
        input[type=text],
        button {
            width: 100%;
            padding: 10px;
            margin: 10px 0 20px 0;
            border-radius: 4px;
            border: 1px solid #ccc;
            box-sizing: border-box;
            font-size: 14px;
        }

        label {
            font-weight: bold;
        }

        .hint {
            font-size: 12px;
            color: #666;
            margin: -14px 0 18px 0;
        }

        .btn {
            background: #28a745;
            color: white;
            border: none;
            cursor: pointer;
            font-size: 16px;
            font-weight: bold;
        }

        .link-box {
            text-align: center;
            margin-top: 20px;
        }

        .link-box a {
            color: white;
            padding: 12px 20px;
            text-decoration: none;
            border-radius: 4px;
            display: inline-block;
            font-weight: bold;
        }

        .link-open {
            background: #007bff;
        }

        .link-new {
            background: #fd7e14;
        }

        .add-top {
            display: block;
            text-align: center;
            background: #fd7e14;
            color: #fff;
            padding: 10px;
            border-radius: 4px;
            text-decoration: none;
            font-weight: bold;
            margin-bottom: 18px;
        }

        .empty {
            background: #fff3cd;
            color: #856404;
            padding: 12px;
            border-radius: 4px;
            text-align: center;
            margin-bottom: 14px;
        }
    </style>
</head>

<body>

    <div class="card">
        <div class="header-bar">
            <h2 style="margin: 0;">Meter Reports</h2>
            <a href="logout.php" class="logout-btn">Logout (<?php echo htmlspecialchars($_SESSION['username']); ?>)</a>
        </div>

        <div class="tabs">
            <?php foreach ($tabs as $key => $label): ?>
                <a href="index.php?tab=<?php echo urlencode($key); ?>"
                    class="<?php echo $key === $tab ? 'active' : ''; ?>"><?php echo htmlspecialchars($label); ?></a>
            <?php endforeach; ?>
        </div>

        <h3 style="margin-top:0;"><?php echo htmlspecialchars($tabs[$tab]); ?></h3>

        <?php if (empty($years) && !$is_new_tab): ?>
            <div class="empty">No reports have been added under this tab yet.</div>
        <?php else: ?>
            <form method="GET">
                <input type="hidden" name="tab" value="<?php echo htmlspecialchars($tab); ?>">

                <label>Select Year:</label>
                <select name="year" onchange="this.form.submit()" <?php echo $is_new_tab ? '' : 'required'; ?>>
                    <option value="">-- Choose Year --</option>
                    <?php foreach ($years as $yr): ?>
                        <option value="<?php echo htmlspecialchars($yr); ?>" <?php if ($selected_year == $yr)
                               echo 'selected'; ?>>
                            <?php echo htmlspecialchars($yr); ?></option>
                    <?php endforeach; ?>
                </select>

                <label>Select Month:</label>
                <select name="month" onchange="this.form.submit()" <?php echo $is_new_tab ? '' : 'required'; ?>>
                    <option value="">-- Choose Month --</option>
                    <?php foreach ($months as $m): ?>
                        <option value="<?php echo htmlspecialchars($m); ?>" <?php if ($selected_month == $m)
                               echo 'selected'; ?>>
                            <?php echo htmlspecialchars($m); ?></option>
                    <?php endforeach; ?>
                </select>

                <?php if ($is_new_tab): ?>
                    <label>Add or Select Service Number:</label>
                    <input type="text" name="service_number" list="sn_list"
                        value="<?php echo htmlspecialchars($service_number); ?>"
                        placeholder="Pick from the list or type a new service number" autocomplete="off">
                    <datalist id="sn_list">
                        <?php foreach ($service_numbers as $sn): ?>
                            <option value="<?php echo htmlspecialchars($sn); ?>"><?php endforeach; ?>
                    </datalist>

                    <label>Add or Select Service Name:</label>
                    <input type="text" name="service_name" list="sm_list" value="<?php echo htmlspecialchars($service_name); ?>"
                        placeholder="Pick from the list or type a new service name" autocomplete="off">
                    <datalist id="sm_list">
                        <?php foreach ($service_names as $sm): ?>
                            <option value="<?php echo htmlspecialchars($sm); ?>"><?php endforeach; ?>
                    </datalist>
                    <div class="hint">Type a new service number and name to create a new report.</div>

                    <button type="submit" class="btn">Continue</button>
                <?php else: ?>
                    <label>Select Service Number:</label>
                    <select name="service_number" onchange="this.form.submit()">
                        <option value="">-- Choose Service Number --</option>
                        <?php foreach ($service_numbers as $sn): ?>
                            <option value="<?php echo htmlspecialchars($sn); ?>" <?php if ($service_number == $sn)
                                   echo 'selected'; ?>><?php echo htmlspecialchars($sn); ?></option>
                        <?php endforeach; ?>
                    </select>

                    <label>Select Service Name:</label>
                    <select name="service_name" onchange="this.form.submit()">
                        <option value="">-- Choose Service Name --</option>
                        <?php foreach ($service_names as $sm): ?>
                            <option value="<?php echo htmlspecialchars($sm); ?>" <?php if ($service_name == $sm)
                                   echo 'selected'; ?>>
                                <?php echo htmlspecialchars($sm); ?></option>
                        <?php endforeach; ?>
                    </select>

                    <button type="submit" class="btn">Generate Report Link</button>
                <?php endif; ?>
            </form>
        <?php endif; ?>

        <?php if (!empty($resolved_service_id)): ?>
            <div class="link-box">
                <p><strong>Selection Ready!</strong></p>
                <a class="link-open" href="meter_database.php?service_id=<?php echo (int) $resolved_service_id; ?>"
                    target="_blank">&#128073; Open Official Meter Report</a>
            </div>
        <?php elseif ($is_new_tab && $service_number !== '' && $service_name !== ''): ?>
            <div class="link-box">
                <p><strong>This service is not saved yet.</strong></p>
                <a class="link-new" href="<?php echo htmlspecialchars($new_link); ?>">&#10133; Create New Report for
                    <?php echo htmlspecialchars($service_number); ?></a>
            </div>
        <?php endif; ?>

        <?php if ($is_new_tab): ?>
            <a class="add-top" style="margin-top: 16px; margin-bottom: 0;" href="new_report.php">&#10133; Add New Report</a>
        <?php endif; ?>
    </div>

</body>

</html>