<?php
session_start();
if (!isset($_SESSION['user_id'])) {
    header("Location: login.php");
    exit();
}
include 'db.php';
mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);

function e($v) { return htmlspecialchars((string)$v, ENT_QUOTES, 'UTF-8'); }
function val($k, $d = '') {
    if (isset($_POST[$k])) return trim($_POST[$k]);
    if (isset($_GET[$k])) return trim($_GET[$k]);
    return $d;
}
function insert_row($conn, $table, $data) {
    $cols = array_keys($data);
    $ph = implode(',', array_fill(0, count($cols), '?'));
    $st = $conn->prepare("INSERT INTO $table (" . implode(',', $cols) . ") VALUES ($ph)");
    $vals = array_values($data);
    $st->bind_param(str_repeat('s', count($vals)), ...$vals);
    $st->execute();
    $id = $conn->insert_id;
    $st->close();
    return $id;
}

$months = ['January','February','March','April','May','June','July','August','September','October','November','December'];
$years  = range(2024, 2028);

// legend label, column key, indented?
$legends = [
    ['Kwh Import', 'kwh_imp', 0], ['Rate A Kwh Import', 'rate_a_imp', 1], ['Rate B Kwh Import', 'rate_b_imp', 1],
    ['Rate C Kwh Import', 'rate_c_imp', 1], ['Rate D Kwh Import', 'rate_d_imp', 1], ['Rate E Kwh Import', 'rate_e_imp', 1],
    ['Import Kvarh Lag &nbsp; Q1', 'kvarh_imp_lag', 0], ['Import Kvarh Lead &nbsp; Q4', 'kvarh_imp_lead', 0], ['Kvah Import', 'kvah_imp', 0],
    ['Kwh Export', 'kwh_exp', 0], ['Rate A Kwh Export', 'rate_a_exp', 1], ['Rate B Kwh Export', 'rate_b_exp', 1],
    ['Rate C Kwh Export', 'rate_c_exp', 1], ['Rate D Kwh Export', 'rate_d_exp', 1], ['Rate E Kwh Export', 'rate_e_exp', 1],
    ['Export Kvarh Lag &nbsp; Q3', 'kvarh_exp_lag', 0], ['Export Kvarh Lead &nbsp; Q2', 'kvarh_exp_lead', 0], ['Kvah Export', 'kvah_exp', 0],
];

// Parts the professor asked to keep exactly as in the Natesan report (not editable)
$FIXED = [
    'released_make' => 'L&T (Party)', 'released_serial' => '22000079', 'released_class' => '0.2s, DLMS',
    'released_ctr' => '-/5A', 'released_ptr' => '-/110V/√3', 'nature_of_defect' => 'INTERMITENT METER DISPLAY.',
    'meter_make' => 'Schneider (Party)', 'main_meter_sno' => '26003644', 'meter_class' => '0.2s', 'meter_type' => 'DLMS',
    'meter_wiring' => 'CTR : -/5A, PTR : -/110V/√3', 'nabl_lab' => 'Sine waves', 'nabl_test_date' => '06.06.2026',
    'met_set_make' => 'ASCOTT (Party)', 'met_set_sno' => '115257', 'met_set_ctr' => '15/5A', 'met_set_ptr' => '11000/110V', 'met_set_mf' => '300',
];

$default_from = "Assistant Executive Enginner,\nRenewable Energy Zone-III,\nNCES/Tirunelveli-11.";
$default_end  = "Date: " . date('d.m.Y') . "\nAssistant Executive Enginner\nRenewable Energy Zone-III, NCES/Tirunelveli-11.\nCopy submitted to the Superintending Engineer/TEDC/Tirunelveli (AO/HT)\nCopy to the Assistant Executive Engineer/Distribution/Panagudi.";

$service_number = val('service_number');
$service_name   = val('service_name');
$month = val('month', date('F'));
$year  = val('year', date('Y'));
$default_body = "The energy meter readings of released meter and new meter provided in WEG HTSC no. " . ($service_number !== '' ? $service_number : '________') . " are furnished below.";

$errors = [];
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $required = [
        'service_number' => 'Service Number', 'service_name' => 'Service Name', 'month' => 'Month', 'year' => 'Year',
        'from_block' => 'From', 'to_address' => 'To', 'lr_no' => 'Lr No', 'subject_text' => 'Sub', 'ref_text' => 'Ref',
        'body_text' => 'Readings paragraph', 'end_block' => 'Ending block',
    ];
    foreach ($required as $k => $label) {
        if (val($k) === '') $errors[] = $label . ' is required.';
    }
    foreach ($legends as $l) {
        foreach (['r_', 'n_'] as $pfx) {
            $v = val($pfx . $l[1]);
            if ($v !== '' && !is_numeric($v)) $errors[] = 'Reading "' . strip_tags(str_replace('&nbsp;', ' ', $l[0])) . '" must be a number.';
        }
    }

    if (!$errors) {
        $dup = $conn->prepare("SELECT id FROM services WHERE service_number = ? AND month = ? AND year = ? LIMIT 1");
        $dup->bind_param('sss', $service_number, $month, $year);
        $dup->execute();
        $existing = $dup->get_result()->fetch_assoc();
        $dup->close();
        if ($existing) {
            $errors[] = 'A report for this service number in ' . e($month) . ' ' . e($year) . ' already exists (<a href="meter_database.php?service_id=' . (int)$existing['id'] . '">open it</a>).';
        }
    }

    if (!$errors) {
        try {
            $conn->begin_transaction();
            $sid = insert_row($conn, 'services', [
                'service_number' => $service_number, 'service_name' => $service_name, 'month' => $month, 'year' => $year,
            ]);

            $mr = array_merge([
                'service_id' => $sid, 'month' => $month, 'year' => $year,
                'report_type' => 'NEW_ENTRY', 'category' => 'new_commission',
                'reading_date' => date('Y-m-d'),
                'lr_no' => val('lr_no'), 'from_block' => val('from_block'), 'to_address' => val('to_address'),
                'subject_text' => val('subject_text'), 'ref_text' => val('ref_text'),
                'body_text' => val('body_text'), 'end_block' => val('end_block'),
                'cl' => val('cl'), 'ctr' => val('ctr'), 'ptr' => val('ptr'), 'mf' => val('mf'),
            ], $FIXED);

            $rel = ['service_id' => $sid];
            foreach ($legends as $l) {
                $k = $l[1];
                $n = val('n_' . $k);
                $rv = val('r_' . $k);
                $mr[$k . '_main'] = ($n === '') ? null : $n;      // new meter initial readings
                $rel[$k] = ($rv === '') ? null : $rv;             // released meter final readings
            }
            insert_row($conn, 'meter_records', $mr);
            insert_row($conn, 'released_meter_readings', $rel);
            $conn->commit();

            header("Location: meter_database.php?service_id=" . (int)$sid);
            exit();
        } catch (Throwable $ex) {
            $conn->rollback();
            $errors[] = 'Could not save the report: ' . e($ex->getMessage());
        }
    }
}
?>
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>Add New Report</title>
    <style>
        body { font-family: Arial, sans-serif; background: #eef2f5; margin: 30px; }
        .card { background: #fff; max-width: 900px; margin: auto; padding: 30px; border-radius: 8px; box-shadow: 0 4px 10px rgba(0,0,0,0.1); }
        h2 { margin-top: 0; }
        .org { text-align: center; font-weight: bold; text-transform: uppercase; border-bottom: 2px solid #000; padding-bottom: 6px; margin: 18px 0; }
        label { font-weight: bold; font-size: 13px; display: block; margin-top: 12px; }
        input[type=text], input[type=number], textarea, select { width: 100%; padding: 8px; margin-top: 4px; border: 1px solid #bbb; border-radius: 4px; box-sizing: border-box; font-family: inherit; font-size: 13px; }
        textarea { min-height: 70px; }
        .grid4 { display: grid; grid-template-columns: repeat(4, 1fr); gap: 10px; }
        .grid2 { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }
        .fixed { background: #f6f6f6; border: 1px solid #bbb; border-radius: 4px; padding: 10px 14px; margin-top: 14px; font-size: 13px; line-height: 1.6; }
        .fixed .tag { font-size: 11px; color: #666; font-weight: bold; }
        .params { display: flex; justify-content: space-between; font-weight: bold; }
        table { width: 100%; border-collapse: collapse; margin-top: 12px; }
        th, td { border: 1px solid #000; padding: 4px 8px; font-size: 13px; }
        th { background: #eaeaea; }
        td.l { text-align: left; } td.ind { padding-left: 26px; }
        td input { border: 1px solid #ccc; text-align: right; margin: 0; }
        .btn { margin-top: 20px; width: 100%; padding: 12px; background: #28a745; color: #fff; border: none; border-radius: 4px; font-size: 16px; font-weight: bold; cursor: pointer; }
        .err { background: #f8d7da; color: #721c24; padding: 10px 14px; border-radius: 4px; margin-bottom: 12px; font-size: 13px; }
        a.back { display: inline-flex; align-items: center; justify-content: center; width: 34px; height: 34px; margin-bottom: 12px; background: #f6f6f6; color: #333; border: 1px solid #bbb; border-radius: 6px; text-decoration: none; transition: background 0.15s ease, border-color 0.15s ease, color 0.15s ease; }
        a.back:hover { background: #e9ecef; border-color: #888; color: #000; }
    </style>
</head>
<body>
<div class="card">
    <a class="back" href="index.php?tab=new_commission" title="Back" aria-label="Back"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><line x1="19" y1="12" x2="5" y2="12"></line><polyline points="12 19 5 12 12 5"></polyline></svg></a>
    <h2>Add New Report</h2>

    <?php foreach ($errors as $er): ?><div class="err"><?php echo $er; /* already escaped / contains our own link */ ?></div><?php endforeach; ?>

    <form method="POST">
        <div class="grid4">
            <div><label>Service Number</label><input type="text" name="service_number" id="service_number" value="<?php echo e($service_number); ?>" required></div>
            <div><label>Service Name</label><input type="text" name="service_name" value="<?php echo e($service_name); ?>" required></div>
            <div><label>Month</label>
                <select name="month">
                    <?php foreach ($months as $m): ?><option <?php if ($month === $m) echo 'selected'; ?>><?php echo $m; ?></option><?php endforeach; ?>
                </select></div>
            <div><label>Year</label>
                <select name="year">
                    <?php foreach ($years as $y): ?><option <?php if ((string)$year === (string)$y) echo 'selected'; ?>><?php echo $y; ?></option><?php endforeach; ?>
                </select></div>
        </div>

        <div class="org">TAMILNADU GREEN ENERGY CORPORATION LTD</div>

        <div class="grid2">
            <div><label>From</label><textarea name="from_block" required><?php echo e(isset($_POST['from_block']) ? val('from_block') : $default_from); ?></textarea></div>
            <div><label>To</label><textarea name="to_address" placeholder="e.g. THE EXECUTIVE ENGINEER,&#10;DISTRIBUTION/TIN EDC,&#10;VALLIYOOR." required><?php echo e(val('to_address')); ?></textarea></div>
        </div>

        <label>Lr No (include the date as in the letter)</label>
        <input type="text" name="lr_no" value="<?php echo e(val('lr_no')); ?>" placeholder="Lr. No. AEE/REZ/NCES/TIN/AE-I/F.HTSC.391-TIN/D.No:93/26, DT:06.08.2026." required>

        <label>Sub</label>
        <textarea name="subject_text" required><?php echo e(val('subject_text')); ?></textarea>

        <label>Ref</label>
        <textarea name="ref_text" style="min-height:110px;" required><?php echo e(val('ref_text')); ?></textarea>

        <div class="grid4">
            <div><label>CL</label><input type="text" name="cl" value="<?php echo e(val('cl')); ?>"></div>
            <div><label>CTR</label><input type="text" name="ctr" value="<?php echo e(val('ctr')); ?>"></div>
            <div><label>PTR</label><input type="text" name="ptr" value="<?php echo e(val('ptr')); ?>"></div>
            <div><label>MF</label><input type="text" name="mf" value="<?php echo e(val('mf')); ?>"></div>
        </div>

        <div class="fixed">
            <span class="tag">FIXED (same as the Natesan report, not editable)</span>
            <div class="grid2" style="margin-top:6px;">
                <div><strong>DETAILS OF DEFECTIVE METER:</strong><br>
                    Make: <?php echo e($FIXED['released_make']); ?><br>SL.No.: <?php echo e($FIXED['released_serial']); ?><br>
                    Accuracy Class: <?php echo e($FIXED['released_class']); ?><br>CTR : <?php echo e($FIXED['released_ctr']); ?><br>
                    PTR : <?php echo e($FIXED['released_ptr']); ?><br>Nature of defect: <strong><?php echo e($FIXED['nature_of_defect']); ?></strong></div>
                <div><strong>DETAILS OF METER PROVIDED :</strong><br>
                    Make: <?php echo e($FIXED['meter_make']); ?><br>SL.No.: <?php echo e($FIXED['main_meter_sno']); ?><br>
                    Accuracy Class : <?php echo e($FIXED['meter_class'] . ', ' . $FIXED['meter_type']); ?><br><?php echo e($FIXED['meter_wiring']); ?><br>
                    NABL LAB: <?php echo e($FIXED['nabl_lab']); ?><br>Tested on <?php echo e($FIXED['nabl_test_date']); ?>.</div>
            </div>
            <div style="margin-top:8px;"><strong>DETAILS OF EXISTING METERING SET</strong><br>
                MAKE: <?php echo e($FIXED['met_set_make']); ?>, SL.No. : <?php echo e($FIXED['met_set_sno']); ?>,
                CTR : <?php echo e($FIXED['met_set_ctr']); ?>, PTR : <?php echo e($FIXED['met_set_ptr']); ?>, MF : <?php echo e($FIXED['met_set_mf']); ?></div>
        </div>

        <label>Readings paragraph</label>
        <textarea name="body_text" id="body_text" required><?php echo e(isset($_POST['body_text']) ? val('body_text') : $default_body); ?></textarea>

        <table>
            <thead><tr><th>Description</th><th>Final download readings of Released Defective meter</th><th>Initial readings of New meter provided</th></tr></thead>
            <tbody>
            <?php foreach ($legends as $l): ?>
                <tr>
                    <td class="l <?php echo $l[2] ? 'ind' : ''; ?>"><?php echo $l[0]; ?></td>
                    <td><input type="number" step="0.01" name="r_<?php echo $l[1]; ?>" value="<?php echo e(val('r_' . $l[1])); ?>"></td>
                    <td><input type="number" step="0.01" name="n_<?php echo $l[1]; ?>" value="<?php echo e(val('n_' . $l[1])); ?>"></td>
                </tr>
            <?php endforeach; ?>
            </tbody>
        </table>

        <label>Ending (date, designation, office, copy lines)</label>
        <textarea name="end_block" style="min-height:120px;" required><?php echo e(isset($_POST['end_block']) ? val('end_block') : $default_end); ?></textarea>

        <button type="submit" class="btn">Save Report</button>
    </form>
</div>

<script>
// keep the service number inside the readings paragraph in sync while typing
var num = document.getElementById('service_number'), body = document.getElementById('body_text'), prev = num.value || '________';
num.addEventListener('input', function () {
    var now = num.value || '________';
    body.value = body.value.split(prev).join(now);
    prev = now;
});
</script>
</body>
</html>
