-- =====================================================================
-- meter_db : schema additions + data for all source reports
--   1. M/s Oceanic Media            (Commissioning, Sep 2024)
--   2. M/s Eclouds Eyarthi Pvt Ltd  (Commissioning + bulk MF change, Oct 2026)
--   3. M/s Natesan Synchrocones     (Defective meter replacement, Aug 2026)
--   4. The Ramco Cements Ltd        (Meter change calc, May 2026, 2 services)
-- Run ONCE on XAMPP (MariaDB). Part 1 is safe to re-run; Part 2+ inserts rows.
-- Dates in letter_date / sign_date are stored as 'dd.mm.yyyy' text (as printed).
-- =====================================================================
SET NAMES utf8mb4;
USE meter_db;

-- =====================================================================
-- PART 1 : SCHEMA ADDITIONS (needed so nothing in the source is dropped)
-- =====================================================================
ALTER TABLE meter_records
  ADD COLUMN IF NOT EXISTS report_type VARCHAR(50) NULL,
  ADD COLUMN IF NOT EXISTS from_block TEXT NULL,
  ADD COLUMN IF NOT EXISTS body_text TEXT NULL,
  ADD COLUMN IF NOT EXISTS footer_note TEXT NULL,
  ADD COLUMN IF NOT EXISTS copy_to TEXT NULL,
  ADD COLUMN IF NOT EXISTS sign_designation VARCHAR(255) NULL,
  ADD COLUMN IF NOT EXISTS sign_zone VARCHAR(255) NULL,
  ADD COLUMN IF NOT EXISTS met_set_ctr VARCHAR(50) NULL,
  ADD COLUMN IF NOT EXISTS met_set_ptr VARCHAR(50) NULL,
  ADD COLUMN IF NOT EXISTS met_set_mf VARCHAR(50) NULL,
  ADD COLUMN IF NOT EXISTS met_set_class VARCHAR(100) NULL,
  ADD COLUMN IF NOT EXISTS meter_type VARCHAR(100) NULL,
  ADD COLUMN IF NOT EXISTS meter_class VARCHAR(50) NULL,
  ADD COLUMN IF NOT EXISTS meter_wiring VARCHAR(150) NULL,
  ADD COLUMN IF NOT EXISTS modem_make VARCHAR(100) NULL,
  ADD COLUMN IF NOT EXISTS modem_serial VARCHAR(100) NULL,
  ADD COLUMN IF NOT EXISTS modem_serial_chk VARCHAR(100) NULL,
  ADD COLUMN IF NOT EXISTS released_class VARCHAR(100) NULL,
  ADD COLUMN IF NOT EXISTS released_ctr VARCHAR(50) NULL,
  ADD COLUMN IF NOT EXISTS released_ptr VARCHAR(50) NULL,
  ADD COLUMN IF NOT EXISTS nabl_lab VARCHAR(100) NULL,
  ADD COLUMN IF NOT EXISTS nabl_test_date VARCHAR(20) NULL;

-- Make sure long text fits and the check-meter columns may be NULL
-- (Natesan has no check meter, so NULL is the honest value, not 0.00)
ALTER TABLE meter_records
  MODIFY COLUMN lr_no VARCHAR(255) NULL,
  MODIFY COLUMN to_address TEXT NULL,
  MODIFY COLUMN subject_text TEXT NULL,
  MODIFY COLUMN ref_text TEXT NULL,
  MODIFY COLUMN kwh_imp_chk DECIMAL(12,2) NULL,
  MODIFY COLUMN rate_a_imp_chk DECIMAL(12,2) NULL,
  MODIFY COLUMN rate_b_imp_chk DECIMAL(12,2) NULL,
  MODIFY COLUMN rate_c_imp_chk DECIMAL(12,2) NULL,
  MODIFY COLUMN rate_d_imp_chk DECIMAL(12,2) NULL,
  MODIFY COLUMN rate_e_imp_chk DECIMAL(12,2) NULL,
  MODIFY COLUMN kvarh_imp_lag_chk DECIMAL(12,2) NULL,
  MODIFY COLUMN kvarh_imp_lead_chk DECIMAL(12,2) NULL,
  MODIFY COLUMN kvah_imp_chk DECIMAL(12,2) NULL,
  MODIFY COLUMN kwh_exp_chk DECIMAL(12,2) NULL,
  MODIFY COLUMN rate_a_exp_chk DECIMAL(12,2) NULL,
  MODIFY COLUMN rate_b_exp_chk DECIMAL(12,2) NULL,
  MODIFY COLUMN rate_c_exp_chk DECIMAL(12,2) NULL,
  MODIFY COLUMN rate_d_exp_chk DECIMAL(12,2) NULL,
  MODIFY COLUMN rate_e_exp_chk DECIMAL(12,2) NULL,
  MODIFY COLUMN kvarh_exp_lag_chk DECIMAL(12,2) NULL,
  MODIFY COLUMN kvarh_exp_lead_chk DECIMAL(12,2) NULL,
  MODIFY COLUMN kvah_exp_chk DECIMAL(12,2) NULL;

-- Bulk-feeder section (Oceanic + Eclouds have a second, separate bulk meter report)
CREATE TABLE IF NOT EXISTS bulk_meter_records (
  id INT AUTO_INCREMENT PRIMARY KEY,
  service_id INT NOT NULL,
  bulk_title VARCHAR(255),
  reading_date DATE,
  cl VARCHAR(50), ctr VARCHAR(50), ptr VARCHAR(50), mf VARCHAR(50),
  existing_load_label VARCHAR(255), existing_load VARCHAR(50),
  now_load_label VARCHAR(255), now_load VARCHAR(50),
  total_load VARCHAR(50),
  banner_mf_change VARCHAR(255),
  banner_check_reading VARCHAR(255),
  rel_make VARCHAR(100), rel_sno VARCHAR(100), rel_ctr VARCHAR(50), rel_ptr VARCHAR(50), rel_mf VARCHAR(50),
  prov_make VARCHAR(100), prov_sno VARCHAR(100), prov_ctr VARCHAR(50), prov_ptr VARCHAR(50), prov_mf VARCHAR(50), prov_class VARCHAR(100),
  main_make VARCHAR(100), main_sno VARCHAR(100), main_class VARCHAR(50), main_type VARCHAR(100), main_wiring VARCHAR(150),
  chk_make VARCHAR(100), chk_sno VARCHAR(100), chk_class VARCHAR(50), chk_type VARCHAR(100), chk_wiring VARCHAR(150),
  kwh_imp_main DECIMAL(12,2), kwh_imp_chk DECIMAL(12,2),
  rate_a_imp_main DECIMAL(12,2), rate_a_imp_chk DECIMAL(12,2),
  rate_b_imp_main DECIMAL(12,2), rate_b_imp_chk DECIMAL(12,2),
  rate_c_imp_main DECIMAL(12,2), rate_c_imp_chk DECIMAL(12,2),
  rate_d_imp_main DECIMAL(12,2), rate_d_imp_chk DECIMAL(12,2),
  rate_e_imp_main DECIMAL(12,2), rate_e_imp_chk DECIMAL(12,2),
  kvarh_imp_lag_main DECIMAL(12,2), kvarh_imp_lag_chk DECIMAL(12,2),
  kvarh_imp_lead_main DECIMAL(12,2), kvarh_imp_lead_chk DECIMAL(12,2),
  kvah_imp_main DECIMAL(12,2), kvah_imp_chk DECIMAL(12,2),
  kwh_exp_main DECIMAL(12,2), kwh_exp_chk DECIMAL(12,2),
  rate_a_exp_main DECIMAL(12,2), rate_a_exp_chk DECIMAL(12,2),
  rate_b_exp_main DECIMAL(12,2), rate_b_exp_chk DECIMAL(12,2),
  rate_c_exp_main DECIMAL(12,2), rate_c_exp_chk DECIMAL(12,2),
  rate_d_exp_main DECIMAL(12,2), rate_d_exp_chk DECIMAL(12,2),
  rate_e_exp_main DECIMAL(12,2), rate_e_exp_chk DECIMAL(12,2),
  kvarh_exp_lag_main DECIMAL(12,2), kvarh_exp_lag_chk DECIMAL(12,2),
  kvarh_exp_lead_main DECIMAL(12,2), kvarh_exp_lead_chk DECIMAL(12,2),
  kvah_exp_main DECIMAL(12,2), kvah_exp_chk DECIMAL(12,2),
  INDEX (service_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Final download readings of the released (defective) meter (Natesan)
-- Quadrants as printed: kvarh_imp_lag = Q1, kvarh_imp_lead = Q4,
--                       kvarh_exp_lag = Q3, kvarh_exp_lead = Q2
CREATE TABLE IF NOT EXISTS released_meter_readings (
  id INT AUTO_INCREMENT PRIMARY KEY,
  service_id INT NOT NULL,
  kwh_imp DECIMAL(12,2), rate_a_imp DECIMAL(12,2), rate_b_imp DECIMAL(12,2),
  rate_c_imp DECIMAL(12,2), rate_d_imp DECIMAL(12,2), rate_e_imp DECIMAL(12,2),
  kvarh_imp_lag DECIMAL(12,2), kvarh_imp_lead DECIMAL(12,2), kvah_imp DECIMAL(12,2),
  kwh_exp DECIMAL(12,2), rate_a_exp DECIMAL(12,2), rate_b_exp DECIMAL(12,2),
  rate_c_exp DECIMAL(12,2), rate_d_exp DECIMAL(12,2), rate_e_exp DECIMAL(12,2),
  kvarh_exp_lag DECIMAL(12,2), kvarh_exp_lead DECIMAL(12,2), kvah_exp DECIMAL(12,2),
  INDEX (service_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Ramco meter-change calculation sheets
--  imp_c1..c5 = first five C columns (IMPORT), exp_c1..c5 = second five (EXPORT)
--  meter_role: RELEASED / PROVIDED / COMBINED (final summary block)
--  In COMBINED rows: 'Total IMPORT' uses imp_c*, kvah_imp, rkvah_imp;
--                    'Total EXPORT' and 'Net Units' use exp_c*  (Net = export - import)
CREATE TABLE IF NOT EXISTS meter_change_calcs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  service_id INT NOT NULL,
  meter_role VARCHAR(20) NOT NULL,
  line_type VARCHAR(30) NOT NULL,
  reading_date DATE NULL,
  period_from DATE NULL,
  period_to DATE NULL,
  imp_c1 DECIMAL(14,2), imp_c2 DECIMAL(14,2), imp_c3 DECIMAL(14,2), imp_c4 DECIMAL(14,2), imp_c5 DECIMAL(14,2),
  exp_c1 DECIMAL(14,2), exp_c2 DECIMAL(14,2), exp_c3 DECIMAL(14,2), exp_c4 DECIMAL(14,2), exp_c5 DECIMAL(14,2),
  kvah_imp DECIMAL(14,2), kvah_exp DECIMAL(14,2), rkvah_imp DECIMAL(14,2), rkvah_exp DECIMAL(14,2),
  row_total DECIMAL(14,2) NULL,
  INDEX (service_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- =====================================================================
-- REPORT 1 : OCEANIC MEDIA  (Sep 2024)
-- =====================================================================
INSERT INTO services (service_number, service_name, month, year)
VALUES ('SPG-0010/VPM', 'M/s. Oceanic Media', 'September', '2024');
SET @svc_oceanic = LAST_INSERT_ID();

INSERT INTO meter_records SET
  service_id = @svc_oceanic, month = 'September', year = '2024',
  report_type = 'COMMISSIONING',
  reading_date = '2024-09-28',
  lr_no = 'Lr.No.AEE/MRT/WF/TIN/F.SPG-0010/VPM/D.No:1068/2024',
  letter_date = '29.09.2024',
  from_block = 'Er. I. Stephen Immanuel, B.E.,\nAssistant Executive Engineer,\nWind Farm/MRT\nTirunelveli-11.',
  to_address = 'Assistant Executive Engineer,\nDistribution,\nWest Tindivanam,\nVillupuram EDC.',
  subject_text = 'Elecy – Solar PV Plant –NCES- MRT Commissioning of HT SC No: SPG-0010/VPM-2 MW, M/s.Oceanic Media- under Vadasiruvalur Section Commissioned On 28.09.2024-Report – Forwarded – Regarding.',
  ref_text = 'Memo.No.SE/VEDC/VPM/AEE/GNL/AE/FOC/F. Solar/D.No.172/24, Dt. 27.09.2024.',
  body_text = 'The new Solar PV Plant HT SC No: 02-953-416-0010/Villupuram EDC in the name of M/s Oceanic Media for a capacity of 2 MW at Kalpakkam village, Tindivanam Taluk, Villupuram District under Vadasiruvalur Section has been commissioned on 28.09.2024 with the following metering equipments.',
  cl = '2 MW', ctr = '40/5A', ptr = '33000/110V', mf = '2400',
  met_set_make = 'Ascott', met_set_sno = '336771',
  met_set_ctr = '40/5A', met_set_ptr = '33000/110 V', met_set_mf = '2400',
  met_set_class = '0.2 for PT & 0.2s for CT',
  meter_make = 'SECURE', main_meter_sno = 'TNW06215', check_meter_sno = 'TNW06216',
  meter_type = 'ABT DLMS', meter_class = '0.2s', meter_wiring = '3Phase 4 wire, -/110V, -/5A',
  modem_make = NULL, modem_serial = NULL, modem_serial_chk = NULL,
  feeder_name = '33 kV Oceanic Media Solar Feeder of 33/11 kV Vadasiruvallur SS',
  existing_load = '0.000 MW', now_connected_load = '2.000 MW', total_connected_load = '2.000 MW',
  kwh_imp_main = 0.14, kwh_imp_chk = 0.14,
  rate_a_imp_main = 0.00, rate_a_imp_chk = 0.00,
  rate_b_imp_main = 0.00, rate_b_imp_chk = 0.00,
  rate_c_imp_main = 0.00, rate_c_imp_chk = 0.00,
  rate_d_imp_main = 0.14, rate_d_imp_chk = 0.14,
  rate_e_imp_main = 0.00, rate_e_imp_chk = 0.00,
  kvarh_imp_lag_main = 0.07, kvarh_imp_lag_chk = 0.07,
  kvarh_imp_lead_main = 0.06, kvarh_imp_lead_chk = 0.05,
  kvah_imp_main = 0.21, kvah_imp_chk = 0.21,
  kwh_exp_main = 0.12, kwh_exp_chk = 0.12,
  rate_a_exp_main = 0.00, rate_a_exp_chk = 0.00,
  rate_b_exp_main = 0.00, rate_b_exp_chk = 0.00,
  rate_c_exp_main = 0.00, rate_c_exp_chk = 0.00,
  rate_d_exp_main = 0.12, rate_d_exp_chk = 0.12,
  rate_e_exp_main = 0.00, rate_e_exp_chk = 0.00,
  kvarh_exp_lag_main = 0.07, kvarh_exp_lag_chk = 0.08,
  kvarh_exp_lead_main = 0.06, kvarh_exp_lead_chk = 0.07,
  kvah_exp_main = 0.20, kvah_exp_chk = 0.21,
  footer_note = 'The recording of the meter may be compared with the LCS after cross verifying the CT/PT ratio and MF at site and report may be sent to this office for review of record.',
  sign_date = NULL,
  sign_designation = 'Assistant Executive Engineer',
  sign_zone = 'Wind Farm MRT/Tirunelveli',
  copy_to = 'Copy submitted to the Superintending Engineer / NCES /Tirunelveli.\nCopy submitted to the Superintending Engineer / VEDC /Villupuram.(AO).\nCopy submitted to the Executive Engineer / WFP /Tirunelveli.\nCopy submitted to the Executive Engineer / Dist. /Tindivanam.\nCopy to the Assistant Executive Engineer / OA/ IT/Chennai.\nCopy to the Assistant Executive Engineer / AMR/NCES/Chennai.\nCopy to the Assistant Engineer / Dist./ Vadasiruvalur.';

INSERT INTO bulk_meter_records SET
  service_id = @svc_oceanic,
  bulk_title = 'Bulk Meter Details at 33 kV Oceanic Media Solar Feeder of 33/11 kV Vadasiruvallur SS',
  reading_date = '2024-09-28',
  cl = '2 MW', ctr = '300/5A', ptr = '33000/110V', mf = '18000',
  existing_load_label = 'Existing Connected Load', existing_load = '0.000 MW',
  now_load_label = 'Now Connected Load (SPG HTSC No: 0010/VPM)', now_load = '2.000 MW',
  total_load = '2.000 MW',
  banner_mf_change = NULL, banner_check_reading = NULL,
  rel_make = NULL, rel_sno = NULL, rel_ctr = NULL, rel_ptr = NULL, rel_mf = NULL,
  prov_make = 'Ascott', prov_sno = '336769', prov_ctr = '300/5A', prov_ptr = '33000/110V', prov_mf = '18000',
  prov_class = '0.2 for PT & 0.2s for CT',
  main_make = 'SECURE', main_sno = 'TNW06217', main_class = '0.2s',
  main_type = 'ABT DLMS CAT ''B''', main_wiring = '3Phase 4 wire, -/110V, -/5A',
  chk_make = 'SECURE', chk_sno = 'TNW06218', chk_class = '0.2s',
  chk_type = 'ABT DLMS CAT ''B''', chk_wiring = '3Phase 4 wire, -/110V, -/5A',
  kwh_imp_main = 0.14, kwh_imp_chk = 0.13,
  rate_a_imp_main = 0.00, rate_a_imp_chk = 0.00,
  rate_b_imp_main = 0.00, rate_b_imp_chk = 0.01,
  rate_c_imp_main = 0.00, rate_c_imp_chk = 0.00,
  rate_d_imp_main = 0.14, rate_d_imp_chk = 0.12,
  rate_e_imp_main = 0.00, rate_e_imp_chk = 0.00,
  kvarh_imp_lag_main = 0.07, kvarh_imp_lag_chk = 0.07,
  kvarh_imp_lead_main = 0.05, kvarh_imp_lead_chk = 0.05,
  kvah_imp_main = 0.21, kvah_imp_chk = 0.20,
  kwh_exp_main = 0.12, kwh_exp_chk = 0.12,
  rate_a_exp_main = 0.00, rate_a_exp_chk = 0.00,
  rate_b_exp_main = 0.00, rate_b_exp_chk = 0.00,
  rate_c_exp_main = 0.00, rate_c_exp_chk = 0.00,
  rate_d_exp_main = 0.12, rate_d_exp_chk = 0.12,
  rate_e_exp_main = 0.00, rate_e_exp_chk = 0.00,
  kvarh_exp_lag_main = 0.08, kvarh_exp_lag_chk = 0.08,
  kvarh_exp_lead_main = 0.07, kvarh_exp_lead_chk = 0.07,
  kvah_exp_main = 0.21, kvah_exp_chk = 0.22;


-- =====================================================================
-- REPORT 2 : ECLOUDS EYARTHI PRIVATE LIMITED  (Oct 2026)
-- =====================================================================
INSERT INTO services (service_number, service_name, month, year)
VALUES ('SPG-227/TIN', 'M/s. Eclouds Eyarthi Private Limited', 'October', '2026');
SET @svc_eclouds = LAST_INSERT_ID();

INSERT INTO meter_records SET
  service_id = @svc_eclouds, month = 'October', year = '2026',
  report_type = 'COMMISSIONING_BULK_MF_CHANGE',
  reading_date = '2026-10-31',
  lr_no = 'Lr.No.AEE/REZ3/NCES/TIN/F.Solar/HTSCNo.SPG-227/TIN/D.No: 366/2026',
  letter_date = '02.11.2026',
  from_block = 'Assistant Executive Engineer,\nRenewable Energy Zone III,\nNCES/Tirunelveli-11.',
  to_address = 'Assistant Executive Engineer,\nDistribution,\nAmbasamuthiram.',
  subject_text = 'Elecy – REZ3/MRT/TIN – Commissioning of HT SC No: SPG-227/TIN - of M/s. Eclouds Eyarthi Private Limited, Enhancement of CT ratio from 400/5A to 650/5A to accommodate the New Solar Power Plant 1 MW in the bulk metering point in existing 11 kV JK Solar feeder at 110/11 kV O.Thulukkapatti SS under papakudi Section on 31.10.2026 - MF Changed from 8000 to 13,000 in Bulk Metering point of existing 11 kV JK Solar feeder – O.Thulukkapatti SS end – report forwarded – regarding',
  ref_text = 'Memo.No: SE/TEDC/TIN/EE/GEN/AEE/DVT/AE/F.SOLAR/D.1681/2026 dt:31.10.2026.',
  body_text = 'The new Solar PV Plant HT SC No: SPG-227/Tirunelveli EDC in the name of M/s. Eclouds Eyarthi Private Limited for a capacity of 1 MW at Puthupatti Village Part- II, Alangulam Taluk, Tenkasi District under Papakudi Section has been commissioned and the CT ratio of existing 11 kV JK solar feeder bulk metering point of 110/11 kV O.Thulukkapatti SS has been enhanced from 400/5A to 650/5A & MF Changed from 8000 to 13,000 in Bulk Metering point of existing 11 kV JK Solar feeder – O.Thulukkapatti SS end 31.10.2026 with the following metering equipments.',
  cl = '1 MW', ctr = '60/5A', ptr = '11000/110V', mf = '1200',
  met_set_make = 'Energy tech', met_set_sno = '4318',
  met_set_ctr = '60/5A', met_set_ptr = '11000/110 V', met_set_mf = '1200',
  met_set_class = '0.2 for PT & 0.2s for CT',
  meter_make = 'Secure', main_meter_sno = 'TOA01667', check_meter_sno = 'TOA01668',
  meter_type = 'ABT DLMS', meter_class = '0.2s', meter_wiring = '3 Phase 4 wire, -/110V, -/5A',
  modem_make = 'Digi log', modem_serial = 'DP00034255', modem_serial_chk = 'DP00034256',
  feeder_name = '11 kV JK Solar Feeder of 110/11 kV O.Thulukkapatti Sub Station',
  existing_load = '6.400 MW', now_connected_load = '1.000 MW', total_connected_load = '7.400 MW',
  kwh_imp_main = 0.44, kwh_imp_chk = 0.44,
  rate_a_imp_main = 0.06, rate_a_imp_chk = 0.06,
  rate_b_imp_main = 0.00, rate_b_imp_chk = 0.00,
  rate_c_imp_main = 0.00, rate_c_imp_chk = 0.00,
  rate_d_imp_main = 0.38, rate_d_imp_chk = 0.38,
  rate_e_imp_main = 0.00, rate_e_imp_chk = 0.00,
  kvarh_imp_lag_main = 0.03, kvarh_imp_lag_chk = 0.03,
  kvarh_imp_lead_main = 0.28, kvarh_imp_lead_chk = 0.27,
  kvah_imp_main = 0.56, kvah_imp_chk = 0.56,
  kwh_exp_main = 0.06, kwh_exp_chk = 0.06,
  rate_a_exp_main = 0.00, rate_a_exp_chk = 0.00,
  rate_b_exp_main = 0.00, rate_b_exp_chk = 0.00,
  rate_c_exp_main = 0.00, rate_c_exp_chk = 0.00,
  rate_d_exp_main = 0.06, rate_d_exp_chk = 0.06,
  rate_e_exp_main = 0.00, rate_e_exp_chk = 0.00,
  kvarh_exp_lag_main = 0.03, kvarh_exp_lag_chk = 0.03,
  kvarh_exp_lead_main = 0.04, kvarh_exp_lead_chk = 0.05,
  kvah_exp_main = 0.12, kvah_exp_chk = 0.13,
  footer_note = 'The recording of the meter may be compared with the LCS after cross verifying the CT/PT ratio and MF at site and report may be sent to this office for review of record.',
  sign_date = '02.11.2026',
  sign_designation = 'Assistant Executive Engineer',
  sign_zone = 'Renewable Energy Zone-III / MRT, NCES/Tirunelveli-11',
  copy_to = 'Copy submitted to the Superintending Engineer /REM/ NCES /Chennaip.\nCopy submitted to the Superintending Engineer / TEDC / Tirunelveli. (AO).\nCopy submitted to the Executive Engineer / REM/MRT/NCES /Chennai.\nCopy submitted to the Executive Engineer / D / Kallidaikurichi.\nCopy to the Assistant Executive Engineer / OA / IT/Chennai.\nCopy to the Assistant Executive Engineer / AMR/NCES/Chennai.\nCopy to the Assistant Engineer / D / Pappakudi.';

INSERT INTO bulk_meter_records SET
  service_id = @svc_eclouds,
  bulk_title = 'Bulk Meter Details at 11 kV JK Solar Feeder of 110/11 kV O.Thulukkapatti Sub Station',
  reading_date = '2026-10-31',
  cl = '7.4 MW', ctr = '650/5A', ptr = '11000/110V', mf = '13,000',
  existing_load_label = 'Existing Connected Load (Solar HTSC No: 122, 123, 131, 134,135 / TIN)', existing_load = '6.400 MW',
  now_load_label = 'Now Connected Load (Solar HTSC No: 227 / TIN)', now_load = '1.000 MW',
  total_load = '7.400 MW',
  banner_mf_change = 'M.F changed from 8000 to 13000 for the Bulk meter of 11 kV JK Solar Feeder',
  banner_check_reading = 'Multiplication factor changed from 8000 to 13000 from the following Check Reading (FR for 8000 MF and IR for 13000 MF)',
  rel_make = 'Energytec', rel_sno = '3098', rel_ctr = '400/5A', rel_ptr = '11000/110 V', rel_mf = '8000',
  prov_make = 'EnergyTec', prov_sno = '4321', prov_ctr = '650/5A', prov_ptr = '11000/110 V', prov_mf = '13,000',
  prov_class = NULL,
  main_make = 'L&T', main_sno = '24008709', main_class = '0.2s',
  main_type = 'ABT DLMS CAT ''B''', main_wiring = '3Phase 4 wire, -/110V, -/5A',
  chk_make = 'L&T', chk_sno = '24008710', chk_class = '0.2s',
  chk_type = 'ABT DLMS CAT ''B''', chk_wiring = '3Phase 4 wire, -/110V, -/5A',
  kwh_imp_main = 14.49, kwh_imp_chk = 14.53,
  rate_a_imp_main = 0.32, rate_a_imp_chk = 0.30,
  rate_b_imp_main = 4.63, rate_b_imp_chk = 4.65,
  rate_c_imp_main = 0.00, rate_c_imp_chk = 0.00,
  rate_d_imp_main = 1.55, rate_d_imp_chk = 1.60,
  rate_e_imp_main = 7.97, rate_e_imp_chk = 7.97,
  kvarh_imp_lag_main = 32.66, kvarh_imp_lag_chk = 32.64,
  kvarh_imp_lead_main = 0.57, kvarh_imp_lead_chk = 0.56,
  kvah_imp_main = 37.06, kvah_imp_chk = 37.08,
  kwh_exp_main = 2750.01, kwh_exp_chk = 2750.45,
  rate_a_exp_main = 589.55, rate_a_exp_chk = 596.98,
  rate_b_exp_main = 2.95, rate_b_exp_chk = 2.68,
  rate_c_exp_main = 0.00, rate_c_exp_chk = 0.00,
  rate_d_exp_main = 2157.50, rate_d_exp_chk = 2150.78,
  rate_e_exp_main = 0.00, rate_e_exp_chk = 0.00,
  kvarh_exp_lag_main = 0.92, kvarh_exp_lag_chk = 0.92,
  kvarh_exp_lead_main = 267.53, kvarh_exp_lead_chk = 266.94,
  kvah_exp_main = 2765.07, kvah_exp_chk = 2765.44;


-- =====================================================================
-- REPORT 3 : NATESAN SYNCHROCONES (P) LTD  (Aug 2026, defective meter)
--   Source has NO check meter, NO bulk-feeder section and NO LCS wording:
--   those are stored as NULL on purpose (do not let the viewer invent them).
--   Main columns hold the NEW meter's initial readings (05.08.2026).
-- =====================================================================
INSERT INTO services (service_number, service_name, month, year)
VALUES ('079204720391/TIN', 'M/s. Natesan Synchrocones (P) Ltd.', 'August', '2026');
SET @svc_natesan = LAST_INSERT_ID();

INSERT INTO meter_records SET
  service_id = @svc_natesan, month = 'August', year = '2026',
  report_type = 'DEFECTIVE_METER_REPLACEMENT',
  reading_date = '2026-08-05',
  lr_no = 'Lr. No. AEE/REZ/NCES/TIN/AE-I/F.HTSC.391-TIN/D.No:93/26',
  letter_date = '06.08.2026',
  from_block = 'Assistant Executive Enginner,\nRenewable Energy Zone-III,\nNCES/Tirunelveli-11.',
  to_address = 'THE EXECUTIVE ENGINEER,\nDISTRIBUTION/TIN EDC,\nVALLIYOOR.',
  subject_text = 'NCES/TIN - MRT/Muppandal – WEG HTSC No.079204720391/TIN – M/s. NATESAN SYNCHROCONES (P) LTD., - Vadakkankulam Section – Defective Energy Meter replaced on 05.08.2026 – Reporting of - Reg.',
  ref_text = '1) Lr.No.AE/D/ Avaraikulam /F.Doc/D.no.111/26, dt.18.07.2026.\nPR.NO: TIT071AR1D129 , DT:18.07.2026, AMOUNT:Rs.5210/-\n2) Lr.no.AEE/REZ/NCES/TIN/AE-1/F.391-tin/D.no.90/26, DT.18.07.2026.\n3) Estt.&Supervn. Charges 22%. UTR NO.:DLXBH00018392504, dt.31.07.2026. Rs.9,790/-(with GST 18%)',
  body_text = 'The Assistant Engineer/Distribution/ Vadakkankulam has informed in the letter vide reference cited (1) above that the existing energy meter in the WEG HTSC No. 079204720391/TIN, 1x250KW, M/s. NATESAN SYNCHROCONES (P) LTD., was found no display and requested to replace the energy meter.\n\nBased on the letter, an estimate for collection of Estt. & Supervision charges has been prepared vide reference cited (2) above. After payment of Estt. & Supervision charges vide reference cited (3), the service connection was inspected on 05.08.2026 and the defective energy meter was replaced with a new NABL tested meter.\n\nThe details of released energy meter and new meter provided are furnished below.\n\nThe energy meter readings of released meter and new meter provided in WEG HTSC no. 079204720391/TIN are furnished below.',
  cl = '1x250KW', ctr = '15/5A', ptr = '11000/110V', mf = '300',
  met_set_make = 'ASCOTT (Party)', met_set_sno = '115257',
  met_set_ctr = '15/5A', met_set_ptr = '11000/110V', met_set_mf = '300',
  met_set_class = NULL,
  meter_make = 'Schneider (Party)', main_meter_sno = '26003644', check_meter_sno = NULL,
  meter_type = 'DLMS', meter_class = '0.2s',
  meter_wiring = 'CTR : -/5A, PTR : -/110V/√3',
  nabl_lab = 'Sine waves', nabl_test_date = '06.06.2026',
  released_make = 'L&T (Party)', released_serial = '22000079',
  released_class = '0.2s, DLMS', released_ctr = '-/5A', released_ptr = '-/110V/√3',
  nature_of_defect = 'INTERMITENT METER DISPLAY.',
  feeder_name = NULL, existing_load = NULL, now_connected_load = NULL, total_connected_load = NULL,
  kwh_imp_main = 1.19, kwh_imp_chk = NULL,
  rate_a_imp_main = 0.47, rate_a_imp_chk = NULL,
  rate_b_imp_main = 0.00, rate_b_imp_chk = NULL,
  rate_c_imp_main = 0.00, rate_c_imp_chk = NULL,
  rate_d_imp_main = 0.10, rate_d_imp_chk = NULL,
  rate_e_imp_main = 0.61, rate_e_imp_chk = NULL,
  kvarh_imp_lag_main = 0.52, kvarh_imp_lag_chk = NULL,
  kvarh_imp_lead_main = 0.25, kvarh_imp_lead_chk = NULL,
  kvah_imp_main = 1.64, kvah_imp_chk = NULL,
  kwh_exp_main = 0.37, kwh_exp_chk = NULL,
  rate_a_exp_main = 0.00, rate_a_exp_chk = NULL,
  rate_b_exp_main = 0.00, rate_b_exp_chk = NULL,
  rate_c_exp_main = 0.00, rate_c_exp_chk = NULL,
  rate_d_exp_main = 0.06, rate_d_exp_chk = NULL,
  rate_e_exp_main = 0.30, rate_e_exp_chk = NULL,
  kvarh_exp_lag_main = 0.18, kvarh_exp_lag_chk = NULL,
  kvarh_exp_lead_main = 0.19, kvarh_exp_lead_chk = NULL,
  kvah_exp_main = 0.61, kvah_exp_chk = NULL,
  footer_note = 'The recording of the meter may be compared with the above readings and report to this office for review and record.',
  sign_date = '06.08.2026',
  sign_designation = 'Assistant Executive Enginner',
  sign_zone = 'Renewable Energy Zone-III, NCES/Tirunelveli-11.',
  copy_to = 'Copy submitted to the Superintending Engineer/TEDC/Tirunelveli (AO/HT)\nCopy to the Assistant Executive Engineer/Distribution/Panagudi.';

INSERT INTO released_meter_readings SET
  service_id = @svc_natesan,
  kwh_imp = 29.86, rate_a_imp = 5.53, rate_b_imp = 5.25, rate_c_imp = 0.00, rate_d_imp = 9.71, rate_e_imp = 9.35,
  kvarh_imp_lag = 9.29, kvarh_imp_lead = 364.55, kvah_imp = 377.29,
  kwh_exp = 5146.60, rate_a_exp = 810.30, rate_b_exp = 841.36, rate_c_exp = 0.00, rate_d_exp = 2051.00, rate_e_exp = 1443.92,
  kvarh_exp_lag = 2246.80, kvarh_exp_lead = 209.11, kvah_exp = 6282.38;


-- =====================================================================
-- REPORT 4 : THE RAMCO CEMENTS LIMITED  (May 2026, two services)
--   Calculation sheets only: no letter header, no addressee, no signature.
-- =====================================================================
INSERT INTO services (service_number, service_name, month, year) VALUES
  ('079204721530', 'The Ramco Cements Limited', 'May', '2026');
SET @svc_ramco1530 = LAST_INSERT_ID();
INSERT INTO services (service_number, service_name, month, year) VALUES
  ('079204721531', 'The Ramco Cements Limited', 'May', '2026');
SET @svc_ramco1531 = LAST_INSERT_ID();

INSERT INTO meter_records SET
  service_id = @svc_ramco1530, month = 'May', year = '2026',
  report_type = 'METER_CHANGE_CALC', reading_date = '2026-05-31',
  mf = '3000', meter_make = 'L&T',
  released_make = 'L&T', released_serial = '17256080',
  main_meter_sno = '26003581';

INSERT INTO meter_records SET
  service_id = @svc_ramco1531, month = 'May', year = '2026',
  report_type = 'METER_CHANGE_CALC', reading_date = '2026-05-31',
  mf = '3000', meter_make = 'L&T',
  released_make = 'L&T', released_serial = '17256402',
  main_meter_sno = '26003158';

-- Column order below:
-- (service_id, meter_role, line_type, reading_date, period_from, period_to,
--  imp_c1..c5, exp_c1..c5, kvah_imp, kvah_exp, rkvah_imp, rkvah_exp, row_total)
INSERT INTO meter_change_calcs
 (service_id, meter_role, line_type, reading_date, period_from, period_to,
  imp_c1, imp_c2, imp_c3, imp_c4, imp_c5, exp_c1, exp_c2, exp_c3, exp_c4, exp_c5,
  kvah_imp, kvah_exp, rkvah_imp, rkvah_exp, row_total)
VALUES
-- ---- 079204721530 : RELEASED (01.05.2026 to 26.05.2026) ----
(@svc_ramco1530,'RELEASED','Initial','2026-05-01','2026-05-01','2026-05-26', 18.08,15.22,2.82,48.01,35.33, 1011.08,1397.96,262.25,3575.10,2375.64, 818.83,0.00,195.00,0.00, NULL),
(@svc_ramco1530,'RELEASED','Final','2026-05-26','2026-05-01','2026-05-26', 18.21,15.31,2.82,48.27,35.53, 1022.24,1412.34,262.25,3605.78,2397.91, 826.89,8967.58,196.16,1824.56, NULL),
(@svc_ramco1530,'RELEASED','Diff.',NULL,'2026-05-01','2026-05-26', 0.13,0.09,0.00,0.26,0.20, 11.16,14.38,0.00,30.68,22.27, 8.06,8967.58,1.16,1824.56, NULL),
(@svc_ramco1530,'RELEASED','Total Units',NULL,'2026-05-01','2026-05-26', 390,270,0,780,600, 33480,43140,0,92040,66810, 24180,26902740,3480,5473680, NULL),
-- ---- 079204721530 : PROVIDED (26.05.2026 to 31.05.2026) ----
(@svc_ramco1530,'PROVIDED','Initial','2026-05-26','2026-05-26','2026-05-31', 0.00,0.14,0.00,1.09,0.00, 0.00,0.00,0.00,0.51,0.00, 1.79,0.82,0.87,0.57, NULL),
(@svc_ramco1530,'PROVIDED','Final','2026-05-31','2026-05-26','2026-05-31', 0.00,0.14,0.00,1.09,0.00, 4.09,6.53,0.00,10.78,5.86, 1.89,29.94,1.24,2.77, NULL),
(@svc_ramco1530,'PROVIDED','Diff.',NULL,'2026-05-26','2026-05-31', 0.00,0.00,0.00,0.00,0.00, 4.09,6.53,0.00,10.27,5.86, 0.10,29.12,0.37,2.20, NULL),
(@svc_ramco1530,'PROVIDED','Total Units',NULL,'2026-05-26','2026-05-31', 0,0,0,0,0, 12270,19590,0,30810,17580, 300,87360,1110,6600, NULL),
-- ---- 079204721530 : COMBINED summary (01.05.2026 to 31.05.2026) ----
(@svc_ramco1530,'COMBINED','Total IMPORT',NULL,'2026-05-01','2026-05-31', 390,270,0,780,600, NULL,NULL,NULL,NULL,NULL, 24480,NULL,4590,NULL, 2040),
(@svc_ramco1530,'COMBINED','Total EXPORT',NULL,'2026-05-01','2026-05-31', NULL,NULL,NULL,NULL,NULL, 45750,62730,0,122850,84390, NULL,NULL,NULL,NULL, 315720),
(@svc_ramco1530,'COMBINED','Net Units',NULL,'2026-05-01','2026-05-31', NULL,NULL,NULL,NULL,NULL, 45360,62460,0,122070,83790, NULL,NULL,NULL,NULL, 313680),
-- ---- 079204721531 : RELEASED (01.05.2026 to 26.05.2026) ----
(@svc_ramco1531,'RELEASED','Initial','2026-05-01','2026-05-01','2026-05-26', 18.55,14.84,2.75,48.42,36.72, 989.56,1398.20,247.31,3563.96,2328.03, 1128.24,0.00,169.81,0.00, NULL),
(@svc_ramco1531,'RELEASED','Final','2026-05-26','2026-05-01','2026-05-26', 18.69,14.93,2.75,48.69,36.93, 1000.47,1412.05,247.31,3594.56,2348.35, 1138.24,9157.38,172.07,2646.24, NULL),
(@svc_ramco1531,'RELEASED','Diff.',NULL,'2026-05-01','2026-05-26', 0.14,0.09,0.00,0.27,0.21, 10.91,13.85,0.00,30.60,20.32, 10.00,9157.38,2.26,2646.24, NULL),
(@svc_ramco1531,'RELEASED','Total Units',NULL,'2026-05-01','2026-05-26', 420,270,0,810,630, 32730,41550,0,91800,60960, 30000,27472140,6780,7938720, NULL),
-- ---- 079204721531 : PROVIDED (26.05.2026 to 31.05.2026) ----
(@svc_ramco1531,'PROVIDED','Initial','2026-05-26','2026-05-26','2026-05-31', 0.21,0.00,0.00,0.78,0.00, 0.33,0.00,0.00,0.38,0.00, 1.45,1.13,0.88,0.53, NULL),
(@svc_ramco1531,'PROVIDED','Final','2026-05-31','2026-05-26','2026-05-31', 0.21,0.00,0.00,0.78,0.00, 4.57,6.80,0.00,11.05,5.65, 1.65,28.81,2.01,2.19, NULL),
(@svc_ramco1531,'PROVIDED','Diff.',NULL,'2026-05-26','2026-05-31', 0.00,0.00,0.00,0.00,0.00, 4.24,6.80,0.00,10.67,5.65, 0.20,27.68,1.13,1.66, NULL),
(@svc_ramco1531,'PROVIDED','Total Units',NULL,'2026-05-26','2026-05-31', 0,0,0,0,0, 12720,20400,0,32010,16950, 600,83040,3390,4980, NULL),
-- ---- 079204721531 : COMBINED summary (01.05.2026 to 31.05.2026) ----
(@svc_ramco1531,'COMBINED','Total IMPORT',NULL,'2026-05-01','2026-05-31', 420,270,0,810,630, NULL,NULL,NULL,NULL,NULL, 30600,NULL,10170,NULL, 2130),
(@svc_ramco1531,'COMBINED','Total EXPORT',NULL,'2026-05-01','2026-05-31', NULL,NULL,NULL,NULL,NULL, 45450,61950,0,123810,77910, NULL,NULL,NULL,NULL, 309120),
(@svc_ramco1531,'COMBINED','Net Units',NULL,'2026-05-01','2026-05-31', NULL,NULL,NULL,NULL,NULL, 45030,61680,0,123000,77280, NULL,NULL,NULL,NULL, 306990);


-- =====================================================================
-- SANITY CHECKS (expected: 5 services, 5 meter_records, 2 bulk, 1 released, 22 calc rows = 11 per Ramco service)
-- =====================================================================
SELECT COUNT(*) AS services_rows FROM services WHERE (year='2024' AND month='September') OR (year='2026' AND month IN ('October','August','May'));
SELECT service_id, report_type, lr_no, letter_date, mf FROM meter_records ORDER BY service_id DESC LIMIT 5;
SELECT COUNT(*) AS bulk_rows FROM bulk_meter_records;
SELECT COUNT(*) AS released_rows FROM released_meter_readings;
SELECT service_id, COUNT(*) AS calc_rows FROM meter_change_calcs GROUP BY service_id;
