<?php
session_start();
if (!isset($_SESSION['user_id'])) {
    header("Location: login.php");
    exit();
}
include 'db.php';

/* ---------- helpers ---------- */
function e($v) { return htmlspecialchars((string)$v, ENT_QUOTES, 'UTF-8'); }
function nl($v) { return nl2br(e($v)); }
// NULL is shown as a dash, never as a made-up 0.00
function dec($v, $d = 2) { return ($v === null || $v === '') ? '&mdash;' : number_format((float)$v, $d, '.', ''); }
function dmy($v) { return (!empty($v) && $v !== '0000-00-00') ? date('d.m.Y', strtotime($v)) : ''; }
function has($v) { return $v !== null && trim((string)$v) !== ''; }

function fetch_one($conn, $sql, $id) {
    $st = $conn->prepare($sql);
    $st->bind_param('i', $id);
    $st->execute();
    $row = $st->get_result()->fetch_assoc();
    $st->close();
    return $row;
}
function fetch_all($conn, $sql, $id) {
    $st = $conn->prepare($sql);
    $st->bind_param('i', $id);
    $st->execute();
    $rows = $st->get_result()->fetch_all(MYSQLI_ASSOC);
    $st->close();
    return $rows;
}

$service_id = (int)($_GET['service_id'] ?? 0);
$service = fetch_one($conn, "SELECT * FROM services WHERE id = ?", $service_id);
$r = fetch_one($conn, "SELECT * FROM meter_records WHERE service_id = ? ORDER BY id DESC LIMIT 1", $service_id);
if (!$service || !$r) {
    echo '<!DOCTYPE html><html><head><meta charset="utf-8"><title>Report Not Found</title></head><body style="font-family:Arial,sans-serif;margin:40px;">';
    echo '<p>No report data found for service_id=' . (int)$service_id . '.</p>';
    echo '<p><a href="index.php">&larr; Back to Meter Reports</a></p>';
    echo '</body></html>';
    exit();
}
$type = $r['report_type'] ?? '';
$bulk = fetch_one($conn, "SELECT * FROM bulk_meter_records WHERE service_id = ? ORDER BY id DESC LIMIT 1", $service_id);
$released = fetch_one($conn, "SELECT * FROM released_meter_readings WHERE service_id = ? ORDER BY id DESC LIMIT 1", $service_id);

$paras = has($r['body_text'] ?? null) ? preg_split('/\R\s*\R/', trim($r['body_text'])) : [];
$reading_date = dmy($r['reading_date'] ?? null);

/* ---------- XLSX Excel export ---------- */
function xlsx_col_name($idx) {
    $name = '';
    while ($idx > 0) {
        $idx--;
        $name = chr(65 + ($idx % 26)) . $name;
        $idx = intdiv($idx, 26);
    }
    return $name;
}
function xlsx_xml_escape($v) {
    $clean = preg_replace('/[\x00-\x08\x0B\x0C\x0E-\x1F]/u', '', (string)$v);
    return htmlspecialchars($clean, ENT_XML1 | ENT_QUOTES, 'UTF-8');
}
function xlsx_num($v, $d = 2) {
    return ($v === null || $v === '') ? '—' : (float)number_format((float)$v, $d, '.', '');
}
function output_xlsx($filename, $rows) {
    $sheetRows = '';
    foreach ($rows as $rIdx => $row) {
        $rowNum = $rIdx + 1;
        $cells = $row['cells'];
        $styles = $row['styles'] ?? [];
        $sheetRows .= '<row r="' . $rowNum . '">';
        foreach ($cells as $cIdx => $val) {
            $ref = xlsx_col_name($cIdx + 1) . $rowNum;
            $s = isset($styles[$cIdx]) ? ' s="' . (int)$styles[$cIdx] . '"' : '';
            if (is_int($val) || is_float($val)) {
                $sheetRows .= '<c r="' . $ref . '"' . $s . '><v>' . $val . '</v></c>';
            } else {
                $sheetRows .= '<c r="' . $ref . '" t="inlineStr"' . $s . '><is><t xml:space="preserve">' . xlsx_xml_escape($val) . '</t></is></c>';
            }
        }
        $sheetRows .= '</row>';
    }

    $contentTypes = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        . '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        . '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        . '<Default Extension="xml" ContentType="application/xml"/>'
        . '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
        . '<Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'
        . '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>'
        . '</Types>';

    $rels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        . '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        . '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
        . '</Relationships>';

    $wb = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        . '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
        . '<sheets><sheet name="Meter Report" sheetId="1" r:id="rId1"/></sheets>'
        . '</workbook>';

    $wbRels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        . '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        . '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>'
        . '<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
        . '</Relationships>';

    // Style indexes: 0=default wrap, 1=bold title/section, 2=table header (bold + gray fill + border), 3=bordered text, 4=bordered number
    $styles = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        . '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
        . '<fonts count="2">'
        . '<font><sz val="11"/><name val="Calibri"/></font>'
        . '<font><b/><sz val="11"/><name val="Calibri"/></font>'
        . '</fonts>'
        . '<fills count="3">'
        . '<fill><patternFill patternType="none"/></fill>'
        . '<fill><patternFill patternType="gray125"/></fill>'
        . '<fill><patternFill patternType="solid"><fgColor rgb="FFEAEAEA"/><bgColor indexed="64"/></patternFill></fill>'
        . '</fills>'
        . '<borders count="2">'
        . '<border><left/><right/><top/><bottom/><diagonal/></border>'
        . '<border><left style="thin"/><right style="thin"/><top style="thin"/><bottom style="thin"/><diagonal/></border>'
        . '</borders>'
        . '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
        . '<cellXfs count="5">'
        . '<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"><alignment wrapText="1" vertical="top"/></xf>'
        . '<xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"><alignment wrapText="1" vertical="top"/></xf>'
        . '<xf numFmtId="0" fontId="1" fillId="2" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>'
        . '<xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyBorder="1"><alignment wrapText="1" vertical="top"/></xf>'
        . '<xf numFmtId="2" fontId="0" fillId="0" borderId="1" xfId="0" applyNumberFormat="1" applyBorder="1"><alignment vertical="top" horizontal="right"/></xf>'
        . '</cellXfs>'
        . '</styleSheet>';

    $sheet = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        . '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
        . '<cols>'
        . '<col min="1" max="1" width="36" customWidth="1"/>'
        . '<col min="2" max="2" width="34" customWidth="1"/>'
        . '<col min="3" max="3" width="34" customWidth="1"/>'
        . '<col min="4" max="6" width="20" customWidth="1"/>'
        . '</cols>'
        . '<sheetData>' . $sheetRows . '</sheetData>'
        . '</worksheet>';

    $tmp = tempnam(sys_get_temp_dir(), 'meter_xlsx_');
    $zip = new ZipArchive();
    if ($zip->open($tmp, ZipArchive::OVERWRITE) !== true) {
        die('Could not create Excel file.');
    }
    $zip->addFromString('[Content_Types].xml', $contentTypes);
    $zip->addFromString('_rels/.rels', $rels);
    $zip->addFromString('xl/workbook.xml', $wb);
    $zip->addFromString('xl/_rels/workbook.xml.rels', $wbRels);
    $zip->addFromString('xl/styles.xml', $styles);
    $zip->addFromString('xl/worksheets/sheet1.xml', $sheet);
    $zip->close();

    header('Content-Type: application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
    header('Content-Disposition: attachment; filename="' . $filename . '"');
    header('Content-Length: ' . filesize($tmp));
    header('Cache-Control: max-age=0');
    readfile($tmp);
    @unlink($tmp);
    exit();
}

if (($_GET['export'] ?? '') === 'xlsx') {
    $rows = [];
    $add = function ($cells, $styles = []) use (&$rows) {
        $rows[] = ['cells' => $cells, 'styles' => $styles];
    };
    $nat = [
        ['Kwh Import', 'kwh_imp'], ['Rate A Kwh Import', 'rate_a_imp'], ['Rate B Kwh Import', 'rate_b_imp'],
        ['Rate C Kwh Import', 'rate_c_imp'], ['Rate D Kwh Import', 'rate_d_imp'], ['Rate E Kwh Import', 'rate_e_imp'],
        ['Import Kvarh Lag Q1', 'kvarh_imp_lag'], ['Import Kvarh Lead Q4', 'kvarh_imp_lead'], ['Kvah Import', 'kvah_imp'],
        ['Kwh Export', 'kwh_exp'], ['Rate A Kwh Export', 'rate_a_exp'], ['Rate B Kwh Export', 'rate_b_exp'],
        ['Rate C Kwh Export', 'rate_c_exp'], ['Rate D Kwh Export', 'rate_d_exp'], ['Rate E Kwh Export', 'rate_e_exp'],
        ['Export Kvarh Lag Q3', 'kvarh_exp_lag'], ['Export Kvarh Lead Q2', 'kvarh_exp_lead'], ['Kvah Export', 'kvah_exp'],
    ];

    if ($type === 'METER_CHANGE_CALC') {
        $add([$service['service_name'] ?? ''], [1]);
        $add(['WF HTSC NO', $service['service_number'] ?? '', 'MF', $r['mf'] ?? ''], [1, 3, 1, 3]);
        $add(['Released Meter', ($r['released_make'] ?? '') . ' SL No: ' . ($r['released_serial'] ?? ''), 'Provided Main Meter', ($r['meter_make'] ?? '') . ' SL No: ' . ($r['main_meter_sno'] ?? '')], [1, 3, 1, 3]);
        $calc = [];
        foreach (fetch_all($conn, "SELECT * FROM meter_change_calcs WHERE service_id = ? ORDER BY id", $service_id) as $c) {
            $calc[$c['meter_role']][$c['line_type']] = $c;
        }
        $cols = ['imp_c1','imp_c2','imp_c3','imp_c4','imp_c5','exp_c1','exp_c2','exp_c3','exp_c4','exp_c5','kvah_imp','kvah_exp','rkvah_imp','rkvah_exp'];
        foreach (['RELEASED' => 'RELEASED METER READING', 'PROVIDED' => 'PROVIDED METER READING'] as $role => $title) {
            $add([]);
            $add([$title], [1]);
            $add(['Line', 'IMP C1', 'IMP C2', 'IMP C3', 'IMP C4', 'IMP C5', 'EXP C1', 'EXP C2', 'EXP C3', 'EXP C4', 'EXP C5', 'KVAH IMP', 'KVAH EXP', 'RKVAH IMP', 'RKVAH EXP'], array_fill(0, 15, 2));
            foreach (['Initial', 'Final', 'Diff.', 'Total Units'] as $lt) {
                if (!isset($calc[$role][$lt])) continue;
                $row = $calc[$role][$lt];
                $d = ($lt === 'Total Units') ? 0 : 2;
                $vals = [$lt . (in_array($lt, ['Initial', 'Final']) ? ' ' . dmy($row['reading_date']) : '')];
                $st = [3];
                foreach ($cols as $k) {
                    $v = xlsx_num($row[$k], $d);
                    $vals[] = $v;
                    $st[] = is_string($v) ? 3 : 4;
                }
                $add($vals, $st);
            }
        }
    } else {
        $add(['TAMILNADU GREEN ENERGY CORPORATION LTD'], [1]);
        $add(['Service Number', $service['service_number'] ?? '', 'Service Name', $service['service_name'] ?? ''], [1, 3, 1, 3]);
        $add(['Month', $service['month'] ?? '', 'Year', $service['year'] ?? ''], [1, 3, 1, 3]);
        if ($reading_date !== '') {
            $add(['Reading Date', $reading_date], [1, 3]);
        }
        $add([]);
        $add(['From', $r['from_block'] ?? ''], [1, 3]);
        $add(['To', $r['to_address'] ?? ''], [1, 3]);
        $add(['Lr No', $r['lr_no'] ?? ''], [1, 3]);
        if (has($r['letter_date'] ?? null)) {
            $add(['Dated', $r['letter_date']], [1, 3]);
        }
        $add(['Sub', $r['subject_text'] ?? ''], [1, 3]);
        $add(['Ref', $r['ref_text'] ?? ''], [1, 3]);
        $add([]);
        $add(['CL', $r['cl'] ?? '', 'CTR', $r['ctr'] ?? ''], [1, 3, 1, 3]);
        $add(['PTR', $r['ptr'] ?? '', 'MF', $r['mf'] ?? ''], [1, 3, 1, 3]);
        $add([]);

        if (in_array($type, ['DEFECTIVE_METER_REPLACEMENT', 'NEW_ENTRY'], true)) {
            $add(['DETAILS OF DEFECTIVE METER', '', 'DETAILS OF METER PROVIDED'], [2, 2, 2]);
            $add(['Make', $r['released_make'] ?? '', 'Make: ' . ($r['meter_make'] ?? '')], [1, 3, 3]);
            $add(['SL.No.', $r['released_serial'] ?? '', 'SL.No.: ' . ($r['main_meter_sno'] ?? '')], [1, 3, 3]);
            $add(['Accuracy Class', $r['released_class'] ?? '', 'Accuracy Class: ' . ($r['meter_class'] ?? '')], [1, 3, 3]);
            $add(['CTR', $r['released_ctr'] ?? '', 'Type: ' . ($r['meter_type'] ?? '')], [1, 3, 3]);
            $add(['PTR', $r['released_ptr'] ?? '', 'Wiring: ' . ($r['meter_wiring'] ?? '')], [1, 3, 3]);
            $add(['Nature of defect', $r['nature_of_defect'] ?? '', 'NABL LAB: ' . ($r['nabl_lab'] ?? '')], [1, 3, 3]);
            $add(['', '', 'Tested on: ' . ($r['nabl_test_date'] ?? '')], [3, 3, 3]);
            $add([]);
            $add(['DETAILS OF EXISTING METERING SET'], [2, 2]);
            $add(['MAKE', $r['met_set_make'] ?? ''], [1, 3]);
            $add(['SL.No.', $r['met_set_sno'] ?? ''], [1, 3]);
            $add(['CTR', $r['met_set_ctr'] ?? ''], [1, 3]);
            $add(['PTR', $r['met_set_ptr'] ?? ''], [1, 3]);
            $add(['MF', $r['met_set_mf'] ?? ''], [1, 3]);
            $add([]);
            $add(['Readings Paragraph', $r['body_text'] ?? ''], [1, 3]);
            $add([]);
            $add(['Description', 'Final download readings of Released Defective meter', 'Initial readings of New meter provided'], [2, 2, 2]);
            foreach ($nat as $n) {
                $relVal = xlsx_num($released[$n[1]] ?? null);
                $newVal = xlsx_num($r[$n[1] . '_main'] ?? null);
                $add([$n[0], $relVal, $newVal], [3, is_string($relVal) ? 3 : 4, is_string($newVal) ? 3 : 4]);
            }
            $add([]);
            if ($type === 'NEW_ENTRY') {
                $add(['Ending', $r['end_block'] ?? ''], [1, 3]);
            } else {
                $add(['Footer Note', $r['footer_note'] ?? ''], [1, 3]);
                $add(['Copy To', $r['copy_to'] ?? ''], [1, 3]);
            }
        } else {
            $add(['Meter Details at Solar Power Plant End'], [1]);
            $add(['Metering Set Make', $r['met_set_make'] ?? '', 'Main Meter SL.No', $r['main_meter_sno'] ?? '', 'Check Meter SL.No', $r['check_meter_sno'] ?? ''], [1, 3, 1, 3, 1, 3]);
            $add(['Description (Import)', 'Main', 'Check', 'Description (Export)', 'Main', 'Check'], [2, 2, 2, 2, 2, 2]);
            $gridRows = [
                ['kWh Import', 'kwh_imp', 'kWh Export', 'kwh_exp'],
                ['Rate A kWh Import', 'rate_a_imp', 'Rate A kWh Export', 'rate_a_exp'],
                ['Rate B kWh Import', 'rate_b_imp', 'Rate B kWh Export', 'rate_b_exp'],
                ['Rate C kWh Import', 'rate_c_imp', 'Rate C kWh Export', 'rate_c_exp'],
                ['Rate D kWh Import', 'rate_d_imp', 'Rate D kWh Export', 'rate_d_exp'],
                ['Rate E kWh Import', 'rate_e_imp', 'Rate E kWh Export', 'rate_e_exp'],
                ['kVArh Import (Lag)', 'kvarh_imp_lag', 'kVArh Export (Lag)', 'kvarh_exp_lag'],
                ['kVArh Import (Lead)', 'kvarh_imp_lead', 'kVArh Export (Lead)', 'kvarh_exp_lead'],
                ['kVAh Import', 'kvah_imp', 'kVAh Export', 'kvah_exp'],
            ];
            foreach ($gridRows as $x) {
                $im = xlsx_num($r[$x[1] . '_main'] ?? null);
                $ic = xlsx_num($r[$x[1] . '_chk'] ?? null);
                $em = xlsx_num($r[$x[3] . '_main'] ?? null);
                $ec = xlsx_num($r[$x[3] . '_chk'] ?? null);
                $add([$x[0], $im, $ic, $x[2], $em, $ec], [3, is_string($im)?3:4, is_string($ic)?3:4, 3, is_string($em)?3:4, is_string($ec)?3:4]);
            }
        }
    }

    $safeSvc = preg_replace('/[^A-Za-z0-9_-]+/', '_', (string)($service['service_number'] ?? 'report'));
    $safeSvc = trim($safeSvc, '_') ?: 'report';
    output_xlsx('Meter_Report_' . $safeSvc . '.xlsx', $rows);
}

/* ---------- reusable renderers ---------- */
function top_params($cl, $ctr, $ptr, $mf) {
    echo '<div class="top-params"><span>CL: ' . e($cl) . '</span><span>CTR: ' . e($ctr) . '</span><span>PTR: ' . e($ptr) . '</span><span>MF: ' . e($mf) . '</span></div>';
}

// Main/Check reading grid (column names: kwh_imp_main, kwh_imp_chk ...)
function readings_grid($d, $showCheck = true) {
    $rows = [
        ['kWh Import', 'kwh_imp', 'kWh Export', 'kwh_exp'],
        ['Rate A kWh Import', 'rate_a_imp', 'Rate A kWh Export', 'rate_a_exp'],
        ['Rate B kWh Import', 'rate_b_imp', 'Rate B kWh Export', 'rate_b_exp'],
        ['Rate C kWh Import', 'rate_c_imp', 'Rate C kWh Export', 'rate_c_exp'],
        ['Rate D kWh Import', 'rate_d_imp', 'Rate D kWh Export', 'rate_d_exp'],
        ['Rate E kWh Import', 'rate_e_imp', 'Rate E kWh Export', 'rate_e_exp'],
        ['kVArh Import (Lag)', 'kvarh_imp_lag', 'kVArh Export (Lag)', 'kvarh_exp_lag'],
        ['kVArh Import (Lead)', 'kvarh_imp_lead', 'kVArh Export (Lead)', 'kvarh_exp_lead'],
        ['kVAh Import', 'kvah_imp', 'kVAh Export', 'kvah_exp'],
    ];
    echo '<table><thead><tr><th>LEGENDS (IMPORT)</th><th>MAIN</th><th>CHECK</th><th>LEGENDS (EXPORT)</th><th>MAIN</th><th>CHECK</th></tr></thead><tbody>';
    foreach ($rows as $x) {
        echo '<tr><td class="text-left">' . $x[0] . '</td><td>' . dec($d[$x[1] . '_main']) . '</td><td>' . dec($d[$x[1] . '_chk']) . '</td>';
        echo '<td class="text-left">' . $x[2] . '</td><td>' . dec($d[$x[3] . '_main']) . '</td><td>' . dec($d[$x[3] . '_chk']) . '</td></tr>';
    }
    echo '</tbody></table>';
}

function signature_and_copy($r) {
    echo '<div class="footer-note">' . nl($r['footer_note'] ?? '') . '</div>';
    echo '<div class="signature-wrapper"><div class="signature-box">';
    if (has($r['sign_image'] ?? null)) {
        // the scanned signature already carries the handwritten date, so no printed date line
        echo '<img class="sign-img" src="' . e($r['sign_image']) . '" alt="Signature">';
    } else {
        echo '<div class="sign-script">Sd/-</div>';
        if (has($r['sign_date'] ?? null)) {
            echo '<div class="sign-date">Signed Date: ' . e($r['sign_date']) . '</div>';
        }
    }
    echo '<div class="sign-title">' . e($r['sign_designation'] ?? '') . '<br>' . e($r['sign_zone'] ?? '') . '</div></div></div>';
    if (has($r['copy_to'] ?? null)) {
        echo '<div class="copy-to">' . nl($r['copy_to']) . '</div>';
    }
}

function letter_head($r) {
    echo '<div class="org-header">TAMILNADU GREEN ENERGY CORPORATION LTD</div>';
    echo '<div class="from-to-grid"><div class="from-box"><strong>From</strong><br>' . nl($r['from_block'] ?? '') . '</div>';
    echo '<div class="to-box"><strong>To</strong><br>' . nl($r['to_address'] ?? '') . '</div></div>';
    echo '<div class="lr-bar"><span>' . e($r['lr_no'] ?? '') . '</span>' . (has($r['letter_date'] ?? null) ? '<span>Dated: ' . e($r['letter_date']) . '</span>' : '') . '</div>';
    echo '<div class="subject-block"><p><strong>Sir,</strong></p>';
    echo '<p><strong>Sub:</strong> ' . nl($r['subject_text'] ?? '') . '</p>';
    echo '<p><strong>Ref:</strong> ' . nl($r['ref_text'] ?? '') . '</p></div>';
}
?>
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>Official Meter Commissioning Report</title>
    <style>
        body { font-family: "Times New Roman", Times, serif; background: #f4f4f4; margin: 20px; color: #000; font-size: 13px; line-height: 1.4; }
        .container { max-width: 900px; margin: auto; background: #fff; padding: 35px 45px; border: 1px solid #ccc; box-shadow: 0 0 10px rgba(0,0,0,0.08); }
        .org-header { text-align: center; font-weight: bold; font-size: 15px; text-transform: uppercase; border-bottom: 2px solid #000; padding-bottom: 6px; margin-bottom: 15px; }
        .from-to-grid { display: flex; justify-content: space-between; margin-bottom: 12px; }
        .from-box, .to-box { width: 48%; }
        .lr-bar { display: flex; justify-content: space-between; font-weight: bold; margin-bottom: 12px; border-top: 1px dashed #666; border-bottom: 1px dashed #666; padding: 4px 0; }
        .subject-block { margin-bottom: 12px; text-align: justify; }
        .subject-block p { margin: 4px 0; }
        .body-para { text-align: justify; margin: 10px 0; }
        .top-params { display: flex; justify-content: space-between; font-weight: bold; background: #f9f9f9; border: 1px solid #000; padding: 6px 12px; margin: 12px 0; }
        .section-header { font-size: 14px; font-weight: bold; text-decoration: underline; margin: 18px 0 8px 0; }
        .banner { border: 1px solid #000; font-weight: bold; text-align: center; padding: 6px 10px; margin: 12px 0; }
        table { width: 100%; border-collapse: collapse; margin-bottom: 14px; font-size: 12.5px; }
        th, td { border: 1px solid #000; padding: 5px 8px; text-align: center; }
        th { background: #eaeaea; font-weight: bold; }
        .text-left { text-align: left; }
        .indent { padding-left: 24px; }
        .bold { font-weight: bold; }
        .footer-note { margin-top: 15px; text-align: justify; font-size: 12.5px; }
        .signature-wrapper { display: flex; justify-content: flex-end; margin-top: 35px; margin-bottom: 20px; }
        .signature-box { text-align: center; width: 320px; }
        .sign-script { font-family: "Brush Script MT", "Lucida Handwriting", cursive; font-size: 24px; color: #0b2e59; margin-bottom: -5px; }
        .end-block { margin-top: 25px; font-size: 13px; line-height: 1.6; }
        .sign-img { display: block; max-width: 230px; max-height: 95px; margin: 0 auto -6px auto; }
        .sign-date { font-size: 11px; color: #0b2e59; margin-bottom: 4px; font-weight: bold; }
        .sign-title { font-weight: bold; border-top: 1px solid #000; padding-top: 4px; }
        .copy-to { font-size: 11.5px; margin-top: 15px; border-top: 1px solid #ccc; padding-top: 8px; }
        .period { font-size: 12px; margin: -8px 0 14px 0; font-weight: bold; }
        .btn-back { display: inline-flex; align-items: center; gap: 6px; padding: 7px 14px; background: #f8f9fa; color: #333; border: 1px solid #ccc; border-radius: 4px; font-family: Arial, sans-serif; font-size: 13px; font-weight: bold; text-decoration: none; cursor: pointer; transition: background 0.15s ease, border-color 0.15s ease, color 0.15s ease; }
        .btn-back:hover { background: #e9ecef; border-color: #999; color: #000; }
        .top-nav { margin-bottom: 14px; }
        .btn-pdf { display: block; width: 200px; margin: 25px auto 5px auto; padding: 10px; background: #007bff; color: white; text-align: center; border: none; border-radius: 4px; font-family: Arial, sans-serif; font-size: 14px; font-weight: bold; cursor: pointer; }
        @media print {
            body { background: #fff; margin: 0; }
            .container { border: none; box-shadow: none; padding: 10px 20px; width: 100%; max-width: 100%; }
            .top-nav, .btn-pdf { display: none; }
        }
    </style>
</head>
<body>
<div class="container">
    <div class="top-nav">
        <a class="btn-back" href="<?php echo e('index.php' . (has($r['category'] ?? null) ? '?tab=' . urlencode($r['category']) : '')); ?>" onclick="if (window.history.length > 1) { window.history.back(); return false; }">&larr; Back</a>
    </div>

<?php if ($type === 'METER_CHANGE_CALC'): ?>
<?php
    /* ================= RAMCO : meter change calculation sheet ================= */
    $calc = [];
    foreach (fetch_all($conn, "SELECT * FROM meter_change_calcs WHERE service_id = ? ORDER BY id", $service_id) as $c) {
        $calc[$c['meter_role']][$c['line_type']] = $c;
    }
    function calc_block($title, $lines) {
        echo '<div class="section-header">' . e($title) . '</div>';
        echo '<table><thead><tr><th rowspan="2">&nbsp;</th><th colspan="5">IMPORT</th><th colspan="5">EXPORT</th><th rowspan="2">KVAH IMP</th><th rowspan="2">KVAH EXP</th><th rowspan="2">RKVAH IMP</th><th rowspan="2">RKVAH EXP</th></tr>';
        echo '<tr><th>C1</th><th>C2</th><th>C3</th><th>C4</th><th>C5</th><th>C1</th><th>C2</th><th>C3</th><th>C4</th><th>C5</th></tr></thead><tbody>';
        $cols = ['imp_c1','imp_c2','imp_c3','imp_c4','imp_c5','exp_c1','exp_c2','exp_c3','exp_c4','exp_c5','kvah_imp','kvah_exp','rkvah_imp','rkvah_exp'];
        foreach (['Initial', 'Final', 'Diff.', 'Total Units'] as $lt) {
            if (!isset($lines[$lt])) continue;
            $row = $lines[$lt];
            $label = $lt . (in_array($lt, ['Initial', 'Final']) ? ' ' . dmy($row['reading_date']) : '');
            $d = ($lt === 'Total Units') ? 0 : 2;
            echo '<tr><td class="text-left bold">' . e($label) . '</td>';
            foreach ($cols as $k) echo '<td>' . dec($row[$k], $d) . '</td>';
            echo '</tr>';
        }
        echo '</tbody></table>';
        if (isset($lines['Total Units'])) {
            echo '<div class="period">(' . dmy($lines['Total Units']['period_from']) . ' to ' . dmy($lines['Total Units']['period_to']) . ')</div>';
        }
    }
?>
    <div class="org-header"><?php echo e($service['service_name']); ?></div>
    <div class="top-params">
        <span>WF HTSC NO: <?php echo e($service['service_number']); ?></span>
        <span>MF: <?php echo e($r['mf']); ?></span>
        <span>Released Meter <?php echo e($r['released_make']); ?> SL No: <?php echo e($r['released_serial']); ?></span>
        <span>Provided Main Meter <?php echo e($r['meter_make']); ?> SL No: <?php echo e($r['main_meter_sno']); ?></span>
    </div>
    <?php calc_block('RELEASED METER READING', $calc['RELEASED'] ?? []); ?>
    <?php calc_block('PROVIDED METER READING', $calc['PROVIDED'] ?? []); ?>

    <?php
        $imp = $calc['COMBINED']['Total IMPORT'] ?? null;
        $exp = $calc['COMBINED']['Total EXPORT'] ?? null;
        $net = $calc['COMBINED']['Net Units'] ?? null;
        if ($imp && $exp && $net):
    ?>
    <div class="section-header">SUMMARY (<?php echo dmy($imp['period_from']); ?> to <?php echo dmy($imp['period_to']); ?>)</div>
    <table>
        <thead><tr><th>&nbsp;</th><th>Total IMPORT</th><th>Total EXPORT</th><th>Total Net Units</th></tr></thead>
        <tbody>
        <?php for ($i = 1; $i <= 5; $i++): ?>
            <tr><td class="text-left bold">C<?php echo $i; ?></td>
                <td><?php echo dec($imp['imp_c' . $i], 0); ?></td>
                <td><?php echo dec($exp['exp_c' . $i], 0); ?></td>
                <td><?php echo dec($net['exp_c' . $i], 0); ?></td></tr>
        <?php endfor; ?>
            <tr><td class="text-left bold">Total</td>
                <td class="bold"><?php echo dec($imp['row_total'], 0); ?></td>
                <td class="bold"><?php echo dec($exp['row_total'], 0); ?></td>
                <td class="bold"><?php echo dec($net['row_total'], 0); ?></td></tr>
            <tr><td class="text-left bold">KVAH IMP</td><td><?php echo dec($imp['kvah_imp'], 0); ?></td><td>&nbsp;</td><td>&nbsp;</td></tr>
            <tr><td class="text-left bold">RKVAH IMP</td><td><?php echo dec($imp['rkvah_imp'], 0); ?></td><td>&nbsp;</td><td>&nbsp;</td></tr>
        </tbody>
    </table>
    <?php endif; ?>

<?php elseif (in_array($type, ['DEFECTIVE_METER_REPLACEMENT', 'NEW_ENTRY'], true)): ?>
    <?php /* ================= NATESAN : defective meter replacement ================= */ ?>
    <?php letter_head($r); ?>
    <?php if ($type === 'NEW_ENTRY'): ?>
        <p class="body-para">The details of released energy meter and new meter provided are furnished below.</p>
    <?php else: ?>
        <?php foreach (array_slice($paras, 0, 2) as $p): ?><p class="body-para"><?php echo nl($p); ?></p><?php endforeach; ?>
        <?php if (isset($paras[2])): ?><p class="body-para"><?php echo nl($paras[2]); ?></p><?php endif; ?>
    <?php endif; ?>

    <?php top_params($r['cl'], $r['ctr'], $r['ptr'], $r['mf']); ?>
    <table>
        <tr>
            <td class="text-left" style="width:50%; vertical-align: top;">
                <strong>DETAILS OF DEFECTIVE METER:</strong><br>
                Make: <?php echo e($r['released_make']); ?><br>
                SL.No.: <?php echo e($r['released_serial']); ?><br>
                Accuracy Class: <?php echo e($r['released_class']); ?><br>
                CTR : <?php echo e($r['released_ctr']); ?><br>
                PTR : <?php echo e($r['released_ptr']); ?><br>
                Nature of defect: <strong><?php echo e($r['nature_of_defect']); ?></strong>
            </td>
            <td class="text-left" style="vertical-align: top;">
                <strong>DETAILS OF METER PROVIDED :</strong><br>
                Make: <?php echo e($r['meter_make']); ?><br>
                SL.No.: <?php echo e($r['main_meter_sno']); ?><br>
                Accuracy Class : <?php echo e(implode(', ', array_filter([$r['meter_class'] ?? '', $r['meter_type'] ?? ''], 'has'))); ?><br>
                <?php echo e($r['meter_wiring']); ?><br>
                NABL LAB: <?php echo e($r['nabl_lab']); ?><br>
                Tested on <?php echo e($r['nabl_test_date']); ?>.
            </td>
        </tr>
        <tr>
            <td colspan="2" class="text-left">
                <strong>DETAILS OF EXISTING METERING SET</strong><br>
                MAKE: <?php echo e($r['met_set_make']); ?><br>
                SL.No. : <?php echo e($r['met_set_sno']); ?><br>
                CTR : <?php echo e($r['met_set_ctr']); ?><br>
                PTR : <?php echo e($r['met_set_ptr']); ?><br>
                MF : <?php echo e($r['met_set_mf']); ?>
            </td>
        </tr>
    </table>

    <?php if ($type === 'NEW_ENTRY'): ?><p class="body-para"><?php echo nl($r['body_text']); ?></p>
    <?php elseif (isset($paras[3])): ?><p class="body-para"><?php echo nl($paras[3]); ?></p><?php endif; ?>
    <?php
        $nat = [
            ['Kwh Import', 'kwh_imp', 0], ['Rate A Kwh Import', 'rate_a_imp', 1], ['Rate B Kwh Import', 'rate_b_imp', 1],
            ['Rate C Kwh Import', 'rate_c_imp', 1], ['Rate D Kwh Import', 'rate_d_imp', 1], ['Rate E Kwh Import', 'rate_e_imp', 1],
            ['Import Kvarh Lag &nbsp; Q1', 'kvarh_imp_lag', 0], ['Import Kvarh Lead &nbsp; Q4', 'kvarh_imp_lead', 0], ['Kvah Import', 'kvah_imp', 0],
            ['Kwh Export', 'kwh_exp', 0], ['Rate A Kwh Export', 'rate_a_exp', 1], ['Rate B Kwh Export', 'rate_b_exp', 1],
            ['Rate C Kwh Export', 'rate_c_exp', 1], ['Rate D Kwh Export', 'rate_d_exp', 1], ['Rate E Kwh Export', 'rate_e_exp', 1],
            ['Export Kvarh Lag &nbsp; Q3', 'kvarh_exp_lag', 0], ['Export Kvarh Lead &nbsp; Q2', 'kvarh_exp_lead', 0], ['Kvah Export', 'kvah_exp', 0],
        ];
    ?>
    <table>
        <thead><tr><th>Description</th><th>Final download readings of Released Defective meter</th><th>Initial readings of New meter provided</th></tr></thead>
        <tbody>
        <?php foreach ($nat as $n): ?>
            <tr>
                <td class="text-left <?php echo $n[2] ? 'indent' : ''; ?>"><?php echo $n[0]; ?></td>
                <td><?php echo dec($released[$n[1]] ?? null); ?></td>
                <td><?php echo dec($r[$n[1] . '_main']); ?></td>
            </tr>
        <?php endforeach; ?>
        </tbody>
    </table>
    <?php if ($type === 'NEW_ENTRY'): ?>
        <div class="end-block"><?php echo nl($r['end_block'] ?? ''); ?></div>
    <?php else: ?>
        <?php signature_and_copy($r); ?>
    <?php endif; ?>

<?php else: ?>
    <?php /* ================= COMMISSIONING (Oceanic, Eclouds) ================= */ ?>
    <?php letter_head($r); ?>
    <?php foreach ($paras as $p): ?><p class="body-para"><?php echo nl($p); ?></p><?php endforeach; ?>
    <?php top_params($r['cl'], $r['ctr'], $r['ptr'], $r['mf']); ?>

    <div class="section-header">Meter Details at Solar Power Plant End</div>
    <table>
        <tr>
            <th colspan="2">Details of Metering set</th>
            <th colspan="3">Details of Meter</th>
        </tr>
        <tr>
            <td class="text-left bold">Make</td><td class="text-left"><?php echo e($r['met_set_make']); ?></td>
            <td class="text-left bold">&nbsp;</td><th>Main</th><th>Check</th>
        </tr>
        <tr>
            <td class="text-left bold">SL.No</td><td class="text-left"><?php echo e($r['met_set_sno']); ?></td>
            <td class="text-left bold">Make</td><td><?php echo e($r['meter_make']); ?></td><td><?php echo e($r['meter_make']); ?></td>
        </tr>
        <tr>
            <td class="text-left bold">CTR</td><td class="text-left"><?php echo e($r['met_set_ctr']); ?></td>
            <td class="text-left bold">SL.No</td><td><?php echo e($r['main_meter_sno']); ?></td><td><?php echo e($r['check_meter_sno']); ?></td>
        </tr>
        <tr>
            <td class="text-left bold">PTR</td><td class="text-left"><?php echo e($r['met_set_ptr']); ?></td>
            <td class="text-left bold">Type</td><td><?php echo e($r['meter_type']); ?></td><td><?php echo e($r['meter_type']); ?></td>
        </tr>
        <tr>
            <td class="text-left bold">MF</td><td class="text-left"><?php echo e($r['met_set_mf']); ?></td>
            <td class="text-left bold">Class</td><td><?php echo e($r['meter_class']); ?></td><td><?php echo e($r['meter_class']); ?></td>
        </tr>
        <tr>
            <td class="text-left bold">Class</td><td class="text-left"><?php echo e($r['met_set_class']); ?></td>
            <td class="text-left bold">Wiring</td><td colspan="2"><?php echo e($r['meter_wiring']); ?></td>
        </tr>
        <?php if (has($r['modem_make'] ?? null)): ?>
        <tr>
            <td colspan="2">&nbsp;</td>
            <td class="text-left bold">Modem Make</td><td colspan="2"><?php echo e($r['modem_make']); ?></td>
        </tr>
        <tr>
            <td colspan="2">&nbsp;</td>
            <td class="text-left bold">Modem ID</td><td><?php echo e($r['modem_serial']); ?></td><td><?php echo e($r['modem_serial_chk']); ?></td>
        </tr>
        <?php endif; ?>
    </table>

    <div class="section-header">Meter Initial Reading at Solar Plant end on <?php echo e($reading_date); ?></div>
    <?php readings_grid($r); ?>

    <?php if ($bulk): ?>
        <div class="section-header" style="margin-top:30px;"><?php echo e($bulk['bulk_title']); ?></div>
        <?php top_params($bulk['cl'], $bulk['ctr'], $bulk['ptr'], $bulk['mf']); ?>
        <table>
            <tr><td class="text-left"><?php echo e($bulk['existing_load_label']); ?></td><td><?php echo e($bulk['existing_load']); ?></td></tr>
            <tr><td class="text-left"><?php echo e($bulk['now_load_label']); ?></td><td><?php echo e($bulk['now_load']); ?></td></tr>
            <tr><td class="text-left bold">TOTAL Connected Load</td><td class="bold"><?php echo e($bulk['total_load']); ?></td></tr>
        </table>
        <?php if (has($bulk['banner_mf_change'])): ?><div class="banner"><?php echo e($bulk['banner_mf_change']); ?></div><?php endif; ?>

        <div class="section-header">Details of Metering set</div>
        <table>
            <?php if (has($bulk['rel_make'])): ?>
            <tr><th>&nbsp;</th><th>Released</th><th>Provided</th></tr>
            <tr><td class="text-left bold">Make</td><td><?php echo e($bulk['rel_make']); ?></td><td><?php echo e($bulk['prov_make']); ?></td></tr>
            <tr><td class="text-left bold">SL.No</td><td><?php echo e($bulk['rel_sno']); ?></td><td><?php echo e($bulk['prov_sno']); ?></td></tr>
            <tr><td class="text-left bold">CTR</td><td><?php echo e($bulk['rel_ctr']); ?></td><td><?php echo e($bulk['prov_ctr']); ?></td></tr>
            <tr><td class="text-left bold">PTR</td><td><?php echo e($bulk['rel_ptr']); ?></td><td><?php echo e($bulk['prov_ptr']); ?></td></tr>
            <tr><td class="text-left bold">MF</td><td><?php echo e($bulk['rel_mf']); ?></td><td><?php echo e($bulk['prov_mf']); ?></td></tr>
            <?php else: ?>
            <tr><td class="text-left bold">Make</td><td><?php echo e($bulk['prov_make']); ?></td></tr>
            <tr><td class="text-left bold">SL.No</td><td><?php echo e($bulk['prov_sno']); ?></td></tr>
            <tr><td class="text-left bold">CTR</td><td><?php echo e($bulk['prov_ctr']); ?></td></tr>
            <tr><td class="text-left bold">PTR</td><td><?php echo e($bulk['prov_ptr']); ?></td></tr>
            <tr><td class="text-left bold">MF</td><td><?php echo e($bulk['prov_mf']); ?></td></tr>
            <?php endif; ?>
            <?php if (has($bulk['prov_class'])): ?>
            <tr><td class="text-left bold">Class</td><td colspan="2"><?php echo e($bulk['prov_class']); ?></td></tr>
            <?php endif; ?>
        </table>

        <div class="section-header">Details of meter</div>
        <table>
            <tr><th>&nbsp;</th><th>Main Meter</th><th>Check Meter</th></tr>
            <tr><td class="text-left bold">Make</td><td><?php echo e($bulk['main_make']); ?></td><td><?php echo e($bulk['chk_make']); ?></td></tr>
            <tr><td class="text-left bold">SL.No</td><td><?php echo e($bulk['main_sno']); ?></td><td><?php echo e($bulk['chk_sno']); ?></td></tr>
            <tr><td class="text-left bold">Class</td><td><?php echo e($bulk['main_class']); ?></td><td><?php echo e($bulk['chk_class']); ?></td></tr>
            <tr><td class="text-left bold">Type</td><td><?php echo e($bulk['main_type']); ?></td><td><?php echo e($bulk['chk_type']); ?></td></tr>
            <tr><td class="text-left bold">Wiring</td><td><?php echo e($bulk['main_wiring']); ?></td><td><?php echo e($bulk['chk_wiring']); ?></td></tr>
        </table>

        <?php if (has($bulk['banner_check_reading'])): ?><div class="banner"><?php echo e($bulk['banner_check_reading']); ?></div><?php endif; ?>
        <div class="section-header"><?php echo e(str_replace('Bulk Meter Details at', 'Bulk Meter Initial Reading at', $bulk['bulk_title'])); ?> on <?php echo e(dmy($bulk['reading_date'])); ?></div>
        <?php readings_grid($bulk); ?>
    <?php endif; ?>

    <?php signature_and_copy($r); ?>
<?php endif; ?>

    <button class="btn-pdf" onclick="window.print()">Download Official PDF</button>
</div>
<?php if (isset($_GET['download_excel'])): ?>
<script>
window.addEventListener('DOMContentLoaded', function () {
    if (window.history && window.history.replaceState) {
        window.history.replaceState(null, '', 'meter_database.php?service_id=<?php echo (int)$service_id; ?>');
    }
    window.location.href = 'meter_database.php?service_id=<?php echo (int)$service_id; ?>&export=xlsx';
});
</script>
<?php endif; ?>
</body>
</html>
