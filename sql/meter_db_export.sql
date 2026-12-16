-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: Dec 16, 2026 at 08:51 AM
-- Server version: 10.4.28-MariaDB
-- PHP Version: 8.2.4

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `meter_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `bulk_meter_records`
--

CREATE TABLE `bulk_meter_records` (
  `id` int(11) NOT NULL,
  `service_id` int(11) NOT NULL,
  `bulk_title` varchar(255) DEFAULT NULL,
  `reading_date` date DEFAULT NULL,
  `cl` varchar(50) DEFAULT NULL,
  `ctr` varchar(50) DEFAULT NULL,
  `ptr` varchar(50) DEFAULT NULL,
  `mf` varchar(50) DEFAULT NULL,
  `existing_load_label` varchar(255) DEFAULT NULL,
  `existing_load` varchar(50) DEFAULT NULL,
  `now_load_label` varchar(255) DEFAULT NULL,
  `now_load` varchar(50) DEFAULT NULL,
  `total_load` varchar(50) DEFAULT NULL,
  `banner_mf_change` varchar(255) DEFAULT NULL,
  `banner_check_reading` varchar(255) DEFAULT NULL,
  `rel_make` varchar(100) DEFAULT NULL,
  `rel_sno` varchar(100) DEFAULT NULL,
  `rel_ctr` varchar(50) DEFAULT NULL,
  `rel_ptr` varchar(50) DEFAULT NULL,
  `rel_mf` varchar(50) DEFAULT NULL,
  `prov_make` varchar(100) DEFAULT NULL,
  `prov_sno` varchar(100) DEFAULT NULL,
  `prov_ctr` varchar(50) DEFAULT NULL,
  `prov_ptr` varchar(50) DEFAULT NULL,
  `prov_mf` varchar(50) DEFAULT NULL,
  `prov_class` varchar(100) DEFAULT NULL,
  `main_make` varchar(100) DEFAULT NULL,
  `main_sno` varchar(100) DEFAULT NULL,
  `main_class` varchar(50) DEFAULT NULL,
  `main_type` varchar(100) DEFAULT NULL,
  `main_wiring` varchar(150) DEFAULT NULL,
  `chk_make` varchar(100) DEFAULT NULL,
  `chk_sno` varchar(100) DEFAULT NULL,
  `chk_class` varchar(50) DEFAULT NULL,
  `chk_type` varchar(100) DEFAULT NULL,
  `chk_wiring` varchar(150) DEFAULT NULL,
  `kwh_imp_main` decimal(12,2) DEFAULT NULL,
  `kwh_imp_chk` decimal(12,2) DEFAULT NULL,
  `rate_a_imp_main` decimal(12,2) DEFAULT NULL,
  `rate_a_imp_chk` decimal(12,2) DEFAULT NULL,
  `rate_b_imp_main` decimal(12,2) DEFAULT NULL,
  `rate_b_imp_chk` decimal(12,2) DEFAULT NULL,
  `rate_c_imp_main` decimal(12,2) DEFAULT NULL,
  `rate_c_imp_chk` decimal(12,2) DEFAULT NULL,
  `rate_d_imp_main` decimal(12,2) DEFAULT NULL,
  `rate_d_imp_chk` decimal(12,2) DEFAULT NULL,
  `rate_e_imp_main` decimal(12,2) DEFAULT NULL,
  `rate_e_imp_chk` decimal(12,2) DEFAULT NULL,
  `kvarh_imp_lag_main` decimal(12,2) DEFAULT NULL,
  `kvarh_imp_lag_chk` decimal(12,2) DEFAULT NULL,
  `kvarh_imp_lead_main` decimal(12,2) DEFAULT NULL,
  `kvarh_imp_lead_chk` decimal(12,2) DEFAULT NULL,
  `kvah_imp_main` decimal(12,2) DEFAULT NULL,
  `kvah_imp_chk` decimal(12,2) DEFAULT NULL,
  `kwh_exp_main` decimal(12,2) DEFAULT NULL,
  `kwh_exp_chk` decimal(12,2) DEFAULT NULL,
  `rate_a_exp_main` decimal(12,2) DEFAULT NULL,
  `rate_a_exp_chk` decimal(12,2) DEFAULT NULL,
  `rate_b_exp_main` decimal(12,2) DEFAULT NULL,
  `rate_b_exp_chk` decimal(12,2) DEFAULT NULL,
  `rate_c_exp_main` decimal(12,2) DEFAULT NULL,
  `rate_c_exp_chk` decimal(12,2) DEFAULT NULL,
  `rate_d_exp_main` decimal(12,2) DEFAULT NULL,
  `rate_d_exp_chk` decimal(12,2) DEFAULT NULL,
  `rate_e_exp_main` decimal(12,2) DEFAULT NULL,
  `rate_e_exp_chk` decimal(12,2) DEFAULT NULL,
  `kvarh_exp_lag_main` decimal(12,2) DEFAULT NULL,
  `kvarh_exp_lag_chk` decimal(12,2) DEFAULT NULL,
  `kvarh_exp_lead_main` decimal(12,2) DEFAULT NULL,
  `kvarh_exp_lead_chk` decimal(12,2) DEFAULT NULL,
  `kvah_exp_main` decimal(12,2) DEFAULT NULL,
  `kvah_exp_chk` decimal(12,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `bulk_meter_records`
--

INSERT INTO `bulk_meter_records` (`id`, `service_id`, `bulk_title`, `reading_date`, `cl`, `ctr`, `ptr`, `mf`, `existing_load_label`, `existing_load`, `now_load_label`, `now_load`, `total_load`, `banner_mf_change`, `banner_check_reading`, `rel_make`, `rel_sno`, `rel_ctr`, `rel_ptr`, `rel_mf`, `prov_make`, `prov_sno`, `prov_ctr`, `prov_ptr`, `prov_mf`, `prov_class`, `main_make`, `main_sno`, `main_class`, `main_type`, `main_wiring`, `chk_make`, `chk_sno`, `chk_class`, `chk_type`, `chk_wiring`, `kwh_imp_main`, `kwh_imp_chk`, `rate_a_imp_main`, `rate_a_imp_chk`, `rate_b_imp_main`, `rate_b_imp_chk`, `rate_c_imp_main`, `rate_c_imp_chk`, `rate_d_imp_main`, `rate_d_imp_chk`, `rate_e_imp_main`, `rate_e_imp_chk`, `kvarh_imp_lag_main`, `kvarh_imp_lag_chk`, `kvarh_imp_lead_main`, `kvarh_imp_lead_chk`, `kvah_imp_main`, `kvah_imp_chk`, `kwh_exp_main`, `kwh_exp_chk`, `rate_a_exp_main`, `rate_a_exp_chk`, `rate_b_exp_main`, `rate_b_exp_chk`, `rate_c_exp_main`, `rate_c_exp_chk`, `rate_d_exp_main`, `rate_d_exp_chk`, `rate_e_exp_main`, `rate_e_exp_chk`, `kvarh_exp_lag_main`, `kvarh_exp_lag_chk`, `kvarh_exp_lead_main`, `kvarh_exp_lead_chk`, `kvah_exp_main`, `kvah_exp_chk`) VALUES
(1, 1, 'Bulk Meter Details at 33 kV Oceanic Media Solar Feeder of 33/11 kV Vadasiruvallur SS', '2024-09-28', '2 MW', '300/5A', '33000/110V', '18000', 'Existing Connected Load', '0.000 MW', 'Now Connected Load (SPG HTSC No: 0010/VPM)', '2.000 MW', '2.000 MW', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Ascott', '336769', '300/5A', '33000/110V', '18000', '0.2 for PT & 0.2s for CT', 'SECURE', 'TNW06217', '0.2s', 'ABT DLMS CAT \'B\'', '3Phase 4 wire, -/110V, -/5A', 'SECURE', 'TNW06218', '0.2s', 'ABT DLMS CAT \'B\'', '3Phase 4 wire, -/110V, -/5A', 0.14, 0.13, 0.00, 0.00, 0.00, 0.01, 0.00, 0.00, 0.14, 0.12, 0.00, 0.00, 0.07, 0.07, 0.05, 0.05, 0.21, 0.20, 0.12, 0.12, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.12, 0.12, 0.00, 0.00, 0.08, 0.08, 0.07, 0.07, 0.21, 0.22),
(2, 2, 'Bulk Meter Details at 11 kV JK Solar Feeder of 110/11 kV O.Thulukkapatti Sub Station', '2026-10-31', '7.4 MW', '650/5A', '11000/110V', '13,000', 'Existing Connected Load (Solar HTSC No: 122, 123, 131, 134,135 / TIN)', '6.400 MW', 'Now Connected Load (Solar HTSC No: 227 / TIN)', '1.000 MW', '7.400 MW', 'M.F changed from 8000 to 13000 for the Bulk meter of 11 kV JK Solar Feeder', 'Multiplication factor changed from 8000 to 13000 from the following Check Reading (FR for 8000 MF and IR for 13000 MF)', 'Energytec', '3098', '400/5A', '11000/110 V', '8000', 'EnergyTec', '4321', '650/5A', '11000/110 V', '13,000', NULL, 'L&T', '24008709', '0.2s', 'ABT DLMS CAT \'B\'', '3Phase 4 wire, -/110V, -/5A', 'L&T', '24008710', '0.2s', 'ABT DLMS CAT \'B\'', '3Phase 4 wire, -/110V, -/5A', 14.49, 14.53, 0.32, 0.30, 4.63, 4.65, 0.00, 0.00, 1.55, 1.60, 7.97, 7.97, 32.66, 32.64, 0.57, 0.56, 37.06, 37.08, 2750.01, 2750.45, 589.55, 596.98, 2.95, 2.68, 0.00, 0.00, 2157.50, 2150.78, 0.00, 0.00, 0.92, 0.92, 267.53, 266.94, 2765.07, 2765.44);

-- --------------------------------------------------------

--
-- Table structure for table `meter_change_calcs`
--

CREATE TABLE `meter_change_calcs` (
  `id` int(11) NOT NULL,
  `service_id` int(11) NOT NULL,
  `meter_role` varchar(20) NOT NULL,
  `line_type` varchar(30) NOT NULL,
  `reading_date` date DEFAULT NULL,
  `period_from` date DEFAULT NULL,
  `period_to` date DEFAULT NULL,
  `imp_c1` decimal(14,2) DEFAULT NULL,
  `imp_c2` decimal(14,2) DEFAULT NULL,
  `imp_c3` decimal(14,2) DEFAULT NULL,
  `imp_c4` decimal(14,2) DEFAULT NULL,
  `imp_c5` decimal(14,2) DEFAULT NULL,
  `exp_c1` decimal(14,2) DEFAULT NULL,
  `exp_c2` decimal(14,2) DEFAULT NULL,
  `exp_c3` decimal(14,2) DEFAULT NULL,
  `exp_c4` decimal(14,2) DEFAULT NULL,
  `exp_c5` decimal(14,2) DEFAULT NULL,
  `kvah_imp` decimal(14,2) DEFAULT NULL,
  `kvah_exp` decimal(14,2) DEFAULT NULL,
  `rkvah_imp` decimal(14,2) DEFAULT NULL,
  `rkvah_exp` decimal(14,2) DEFAULT NULL,
  `row_total` decimal(14,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `meter_change_calcs`
--

INSERT INTO `meter_change_calcs` (`id`, `service_id`, `meter_role`, `line_type`, `reading_date`, `period_from`, `period_to`, `imp_c1`, `imp_c2`, `imp_c3`, `imp_c4`, `imp_c5`, `exp_c1`, `exp_c2`, `exp_c3`, `exp_c4`, `exp_c5`, `kvah_imp`, `kvah_exp`, `rkvah_imp`, `rkvah_exp`, `row_total`) VALUES
(1, 4, 'RELEASED', 'Initial', '2026-05-01', '2026-05-01', '2026-05-26', 18.08, 15.22, 2.82, 48.01, 35.33, 1011.08, 1397.96, 262.25, 3575.10, 2375.64, 818.83, 0.00, 195.00, 0.00, NULL),
(2, 4, 'RELEASED', 'Final', '2026-05-26', '2026-05-01', '2026-05-26', 18.21, 15.31, 2.82, 48.27, 35.53, 1022.24, 1412.34, 262.25, 3605.78, 2397.91, 826.89, 8967.58, 196.16, 1824.56, NULL),
(3, 4, 'RELEASED', 'Diff.', NULL, '2026-05-01', '2026-05-26', 0.13, 0.09, 0.00, 0.26, 0.20, 11.16, 14.38, 0.00, 30.68, 22.27, 8.06, 8967.58, 1.16, 1824.56, NULL),
(4, 4, 'RELEASED', 'Total Units', NULL, '2026-05-01', '2026-05-26', 390.00, 270.00, 0.00, 780.00, 600.00, 33480.00, 43140.00, 0.00, 92040.00, 66810.00, 24180.00, 26902740.00, 3480.00, 5473680.00, NULL),
(5, 4, 'PROVIDED', 'Initial', '2026-05-26', '2026-05-26', '2026-05-31', 0.00, 0.14, 0.00, 1.09, 0.00, 0.00, 0.00, 0.00, 0.51, 0.00, 1.79, 0.82, 0.87, 0.57, NULL),
(6, 4, 'PROVIDED', 'Final', '2026-05-31', '2026-05-26', '2026-05-31', 0.00, 0.14, 0.00, 1.09, 0.00, 4.09, 6.53, 0.00, 10.78, 5.86, 1.89, 29.94, 1.24, 2.77, NULL),
(7, 4, 'PROVIDED', 'Diff.', NULL, '2026-05-26', '2026-05-31', 0.00, 0.00, 0.00, 0.00, 0.00, 4.09, 6.53, 0.00, 10.27, 5.86, 0.10, 29.12, 0.37, 2.20, NULL),
(8, 4, 'PROVIDED', 'Total Units', NULL, '2026-05-26', '2026-05-31', 0.00, 0.00, 0.00, 0.00, 0.00, 12270.00, 19590.00, 0.00, 30810.00, 17580.00, 300.00, 87360.00, 1110.00, 6600.00, NULL),
(9, 4, 'COMBINED', 'Total IMPORT', NULL, '2026-05-01', '2026-05-31', 390.00, 270.00, 0.00, 780.00, 600.00, NULL, NULL, NULL, NULL, NULL, 24480.00, NULL, 4590.00, NULL, 2040.00),
(10, 4, 'COMBINED', 'Total EXPORT', NULL, '2026-05-01', '2026-05-31', NULL, NULL, NULL, NULL, NULL, 45750.00, 62730.00, 0.00, 122850.00, 84390.00, NULL, NULL, NULL, NULL, 315720.00),
(11, 4, 'COMBINED', 'Net Units', NULL, '2026-05-01', '2026-05-31', NULL, NULL, NULL, NULL, NULL, 45360.00, 62460.00, 0.00, 122070.00, 83790.00, NULL, NULL, NULL, NULL, 313680.00),
(12, 5, 'RELEASED', 'Initial', '2026-05-01', '2026-05-01', '2026-05-26', 18.55, 14.84, 2.75, 48.42, 36.72, 989.56, 1398.20, 247.31, 3563.96, 2328.03, 1128.24, 0.00, 169.81, 0.00, NULL),
(13, 5, 'RELEASED', 'Final', '2026-05-26', '2026-05-01', '2026-05-26', 18.69, 14.93, 2.75, 48.69, 36.93, 1000.47, 1412.05, 247.31, 3594.56, 2348.35, 1138.24, 9157.38, 172.07, 2646.24, NULL),
(14, 5, 'RELEASED', 'Diff.', NULL, '2026-05-01', '2026-05-26', 0.14, 0.09, 0.00, 0.27, 0.21, 10.91, 13.85, 0.00, 30.60, 20.32, 10.00, 9157.38, 2.26, 2646.24, NULL),
(15, 5, 'RELEASED', 'Total Units', NULL, '2026-05-01', '2026-05-26', 420.00, 270.00, 0.00, 810.00, 630.00, 32730.00, 41550.00, 0.00, 91800.00, 60960.00, 30000.00, 27472140.00, 6780.00, 7938720.00, NULL),
(16, 5, 'PROVIDED', 'Initial', '2026-05-26', '2026-05-26', '2026-05-31', 0.21, 0.00, 0.00, 0.78, 0.00, 0.33, 0.00, 0.00, 0.38, 0.00, 1.45, 1.13, 0.88, 0.53, NULL),
(17, 5, 'PROVIDED', 'Final', '2026-05-31', '2026-05-26', '2026-05-31', 0.21, 0.00, 0.00, 0.78, 0.00, 4.57, 6.80, 0.00, 11.05, 5.65, 1.65, 28.81, 2.01, 2.19, NULL),
(18, 5, 'PROVIDED', 'Diff.', NULL, '2026-05-26', '2026-05-31', 0.00, 0.00, 0.00, 0.00, 0.00, 4.24, 6.80, 0.00, 10.67, 5.65, 0.20, 27.68, 1.13, 1.66, NULL),
(19, 5, 'PROVIDED', 'Total Units', NULL, '2026-05-26', '2026-05-31', 0.00, 0.00, 0.00, 0.00, 0.00, 12720.00, 20400.00, 0.00, 32010.00, 16950.00, 600.00, 83040.00, 3390.00, 4980.00, NULL),
(20, 5, 'COMBINED', 'Total IMPORT', NULL, '2026-05-01', '2026-05-31', 420.00, 270.00, 0.00, 810.00, 630.00, NULL, NULL, NULL, NULL, NULL, 30600.00, NULL, 10170.00, NULL, 2130.00),
(21, 5, 'COMBINED', 'Total EXPORT', NULL, '2026-05-01', '2026-05-31', NULL, NULL, NULL, NULL, NULL, 45450.00, 61950.00, 0.00, 123810.00, 77910.00, NULL, NULL, NULL, NULL, 309120.00),
(22, 5, 'COMBINED', 'Net Units', NULL, '2026-05-01', '2026-05-31', NULL, NULL, NULL, NULL, NULL, 45030.00, 61680.00, 0.00, 123000.00, 77280.00, NULL, NULL, NULL, NULL, 306990.00);

-- --------------------------------------------------------

--
-- Table structure for table `meter_records`
--

CREATE TABLE `meter_records` (
  `id` int(11) NOT NULL,
  `service_id` int(11) NOT NULL,
  `month` varchar(20) DEFAULT NULL,
  `year` varchar(10) DEFAULT NULL,
  `report_type` varchar(50) DEFAULT NULL,
  `category` varchar(50) DEFAULT NULL,
  `reading_date` date DEFAULT NULL,
  `lr_no` varchar(255) DEFAULT NULL,
  `letter_date` varchar(50) DEFAULT NULL,
  `from_block` text DEFAULT NULL,
  `to_address` text DEFAULT NULL,
  `subject_text` text DEFAULT NULL,
  `ref_text` text DEFAULT NULL,
  `body_text` text DEFAULT NULL,
  `cl` varchar(50) DEFAULT NULL,
  `ctr` varchar(50) DEFAULT NULL,
  `ptr` varchar(50) DEFAULT NULL,
  `mf` varchar(50) DEFAULT NULL,
  `met_set_make` varchar(100) DEFAULT NULL,
  `met_set_sno` varchar(100) DEFAULT NULL,
  `met_set_ctr` varchar(50) DEFAULT NULL,
  `met_set_ptr` varchar(50) DEFAULT NULL,
  `met_set_mf` varchar(50) DEFAULT NULL,
  `met_set_class` varchar(100) DEFAULT NULL,
  `meter_make` varchar(100) DEFAULT NULL,
  `main_meter_sno` varchar(100) DEFAULT NULL,
  `check_meter_sno` varchar(100) DEFAULT NULL,
  `meter_type` varchar(100) DEFAULT NULL,
  `meter_class` varchar(50) DEFAULT NULL,
  `meter_wiring` varchar(150) DEFAULT NULL,
  `modem_make` varchar(100) DEFAULT NULL,
  `modem_serial` varchar(100) DEFAULT NULL,
  `modem_serial_chk` varchar(100) DEFAULT NULL,
  `released_make` varchar(100) DEFAULT NULL,
  `released_serial` varchar(100) DEFAULT NULL,
  `released_class` varchar(100) DEFAULT NULL,
  `released_ctr` varchar(50) DEFAULT NULL,
  `released_ptr` varchar(50) DEFAULT NULL,
  `nature_of_defect` varchar(255) DEFAULT NULL,
  `nabl_lab` varchar(100) DEFAULT NULL,
  `nabl_test_date` varchar(20) DEFAULT NULL,
  `feeder_name` varchar(255) DEFAULT NULL,
  `existing_load` varchar(50) DEFAULT NULL,
  `now_connected_load` varchar(50) DEFAULT NULL,
  `total_connected_load` varchar(50) DEFAULT NULL,
  `kwh_imp_main` decimal(12,2) DEFAULT NULL,
  `kwh_imp_chk` decimal(12,2) DEFAULT NULL,
  `rate_a_imp_main` decimal(12,2) DEFAULT NULL,
  `rate_a_imp_chk` decimal(12,2) DEFAULT NULL,
  `rate_b_imp_main` decimal(12,2) DEFAULT NULL,
  `rate_b_imp_chk` decimal(12,2) DEFAULT NULL,
  `rate_c_imp_main` decimal(12,2) DEFAULT NULL,
  `rate_c_imp_chk` decimal(12,2) DEFAULT NULL,
  `rate_d_imp_main` decimal(12,2) DEFAULT NULL,
  `rate_d_imp_chk` decimal(12,2) DEFAULT NULL,
  `rate_e_imp_main` decimal(12,2) DEFAULT NULL,
  `rate_e_imp_chk` decimal(12,2) DEFAULT NULL,
  `kvarh_imp_lag_main` decimal(12,2) DEFAULT NULL,
  `kvarh_imp_lag_chk` decimal(12,2) DEFAULT NULL,
  `kvarh_imp_lead_main` decimal(12,2) DEFAULT NULL,
  `kvarh_imp_lead_chk` decimal(12,2) DEFAULT NULL,
  `kvah_imp_main` decimal(12,2) DEFAULT NULL,
  `kvah_imp_chk` decimal(12,2) DEFAULT NULL,
  `kwh_exp_main` decimal(12,2) DEFAULT NULL,
  `kwh_exp_chk` decimal(12,2) DEFAULT NULL,
  `rate_a_exp_main` decimal(12,2) DEFAULT NULL,
  `rate_a_exp_chk` decimal(12,2) DEFAULT NULL,
  `rate_b_exp_main` decimal(12,2) DEFAULT NULL,
  `rate_b_exp_chk` decimal(12,2) DEFAULT NULL,
  `rate_c_exp_main` decimal(12,2) DEFAULT NULL,
  `rate_c_exp_chk` decimal(12,2) DEFAULT NULL,
  `rate_d_exp_main` decimal(12,2) DEFAULT NULL,
  `rate_d_exp_chk` decimal(12,2) DEFAULT NULL,
  `rate_e_exp_main` decimal(12,2) DEFAULT NULL,
  `rate_e_exp_chk` decimal(12,2) DEFAULT NULL,
  `kvarh_exp_lag_main` decimal(12,2) DEFAULT NULL,
  `kvarh_exp_lag_chk` decimal(12,2) DEFAULT NULL,
  `kvarh_exp_lead_main` decimal(12,2) DEFAULT NULL,
  `kvarh_exp_lead_chk` decimal(12,2) DEFAULT NULL,
  `kvah_exp_main` decimal(12,2) DEFAULT NULL,
  `kvah_exp_chk` decimal(12,2) DEFAULT NULL,
  `footer_note` text DEFAULT NULL,
  `sign_date` varchar(50) DEFAULT NULL,
  `sign_designation` varchar(255) DEFAULT NULL,
  `sign_zone` varchar(255) DEFAULT NULL,
  `sign_image` varchar(255) DEFAULT NULL,
  `copy_to` text DEFAULT NULL,
  `end_block` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `meter_records`
--

INSERT INTO `meter_records` (`id`, `service_id`, `month`, `year`, `report_type`, `category`, `reading_date`, `lr_no`, `letter_date`, `from_block`, `to_address`, `subject_text`, `ref_text`, `body_text`, `cl`, `ctr`, `ptr`, `mf`, `met_set_make`, `met_set_sno`, `met_set_ctr`, `met_set_ptr`, `met_set_mf`, `met_set_class`, `meter_make`, `main_meter_sno`, `check_meter_sno`, `meter_type`, `meter_class`, `meter_wiring`, `modem_make`, `modem_serial`, `modem_serial_chk`, `released_make`, `released_serial`, `released_class`, `released_ctr`, `released_ptr`, `nature_of_defect`, `nabl_lab`, `nabl_test_date`, `feeder_name`, `existing_load`, `now_connected_load`, `total_connected_load`, `kwh_imp_main`, `kwh_imp_chk`, `rate_a_imp_main`, `rate_a_imp_chk`, `rate_b_imp_main`, `rate_b_imp_chk`, `rate_c_imp_main`, `rate_c_imp_chk`, `rate_d_imp_main`, `rate_d_imp_chk`, `rate_e_imp_main`, `rate_e_imp_chk`, `kvarh_imp_lag_main`, `kvarh_imp_lag_chk`, `kvarh_imp_lead_main`, `kvarh_imp_lead_chk`, `kvah_imp_main`, `kvah_imp_chk`, `kwh_exp_main`, `kwh_exp_chk`, `rate_a_exp_main`, `rate_a_exp_chk`, `rate_b_exp_main`, `rate_b_exp_chk`, `rate_c_exp_main`, `rate_c_exp_chk`, `rate_d_exp_main`, `rate_d_exp_chk`, `rate_e_exp_main`, `rate_e_exp_chk`, `kvarh_exp_lag_main`, `kvarh_exp_lag_chk`, `kvarh_exp_lead_main`, `kvarh_exp_lead_chk`, `kvah_exp_main`, `kvah_exp_chk`, `footer_note`, `sign_date`, `sign_designation`, `sign_zone`, `sign_image`, `copy_to`, `end_block`) VALUES
(1, 1, 'September', '2024', 'COMMISSIONING', 'new_commission', '2024-09-28', 'Lr.No.AEE/MRT/WF/TIN/F.SPG-0010/VPM/D.No:1068/2024', '29.09.2024', 'Er. I. Stephen Immanuel, B.E.,\nAssistant Executive Engineer,\nWind Farm/MRT\nTirunelveli-11.', 'Assistant Executive Engineer,\nDistribution,\nWest Tindivanam,\nVillupuram EDC.', 'Elecy – Solar PV Plant –NCES- MRT Commissioning of HT SC No: SPG-0010/VPM-2 MW, M/s.Oceanic Media- under Vadasiruvalur Section Commissioned On 28.09.2024-Report – Forwarded – Regarding.', 'Memo.No.SE/VEDC/VPM/AEE/GNL/AE/FOC/F. Solar/D.No.172/24, Dt. 27.09.2024.', 'The new Solar PV Plant HT SC No: 02-953-416-0010/Villupuram EDC in the name of M/s Oceanic Media for a capacity of 2 MW at Kalpakkam village, Tindivanam Taluk, Villupuram District under Vadasiruvalur Section has been commissioned on 28.09.2024 with the following metering equipments.', '2 MW', '40/5A', '33000/110V', '2400', 'Ascott', '336771', '40/5A', '33000/110 V', '2400', '0.2 for PT & 0.2s for CT', 'SECURE', 'TNW06215', 'TNW06216', 'ABT DLMS', '0.2s', '3Phase 4 wire, -/110V, -/5A', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '33 kV Oceanic Media Solar Feeder of 33/11 kV Vadasiruvallur SS', '0.000 MW', '2.000 MW', '2.000 MW', 0.14, 0.14, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.14, 0.14, 0.00, 0.00, 0.07, 0.07, 0.06, 0.05, 0.21, 0.21, 0.12, 0.12, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.12, 0.12, 0.00, 0.00, 0.07, 0.08, 0.06, 0.07, 0.20, 0.21, 'The recording of the meter may be compared with the LCS after cross verifying the CT/PT ratio and MF at site and report may be sent to this office for review of record.', NULL, 'Assistant Executive Engineer', 'Wind Farm MRT/Tirunelveli', 'signatures/oceanic.png', 'Copy submitted to the Superintending Engineer / NCES /Tirunelveli.\nCopy submitted to the Superintending Engineer / VEDC /Villupuram.(AO).\nCopy submitted to the Executive Engineer / WFP /Tirunelveli.\nCopy submitted to the Executive Engineer / Dist. /Tindivanam.\nCopy to the Assistant Executive Engineer / OA/ IT/Chennai.\nCopy to the Assistant Executive Engineer / AMR/NCES/Chennai.\nCopy to the Assistant Engineer / Dist./ Vadasiruvalur.', NULL),
(2, 2, 'October', '2026', 'COMMISSIONING_BULK_MF_CHANGE', 'new_commission', '2026-10-31', 'Lr.No.AEE/REZ3/NCES/TIN/F.Solar/HTSCNo.SPG-227/TIN/D.No: 366/2026', '02.11.2026', 'Assistant Executive Engineer,\nRenewable Energy Zone III,\nNCES/Tirunelveli-11.', 'Assistant Executive Engineer,\nDistribution,\nAmbasamuthiram.', 'Elecy – REZ3/MRT/TIN – Commissioning of HT SC No: SPG-227/TIN - of M/s. Eclouds Eyarthi Private Limited, Enhancement of CT ratio from 400/5A to 650/5A to accommodate the New Solar Power Plant 1 MW in the bulk metering point in existing 11 kV JK Solar feeder at 110/11 kV O.Thulukkapatti SS under papakudi Section on 31.10.2026 - MF Changed from 8000 to 13,000 in Bulk Metering point of existing 11 kV JK Solar feeder – O.Thulukkapatti SS end – report forwarded – regarding', 'Memo.No: SE/TEDC/TIN/EE/GEN/AEE/DVT/AE/F.SOLAR/D.1681/2026 dt:31.10.2026.', 'The new Solar PV Plant HT SC No: SPG-227/Tirunelveli EDC in the name of M/s. Eclouds Eyarthi Private Limited for a capacity of 1 MW at Puthupatti Village Part- II, Alangulam Taluk, Tenkasi District under Papakudi Section has been commissioned and the CT ratio of existing 11 kV JK solar feeder bulk metering point of 110/11 kV O.Thulukkapatti SS has been enhanced from 400/5A to 650/5A & MF Changed from 8000 to 13,000 in Bulk Metering point of existing 11 kV JK Solar feeder – O.Thulukkapatti SS end 31.10.2026 with the following metering equipments.', '1 MW', '60/5A', '11000/110V', '1200', 'Energy tech', '4318', '60/5A', '11000/110 V', '1200', '0.2 for PT & 0.2s for CT', 'Secure', 'TOA01667', 'TOA01668', 'ABT DLMS', '0.2s', '3 Phase 4 wire, -/110V, -/5A', 'Digi log', 'DP00034255', 'DP00034256', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '11 kV JK Solar Feeder of 110/11 kV O.Thulukkapatti Sub Station', '6.400 MW', '1.000 MW', '7.400 MW', 0.44, 0.44, 0.06, 0.06, 0.00, 0.00, 0.00, 0.00, 0.38, 0.38, 0.00, 0.00, 0.03, 0.03, 0.28, 0.27, 0.56, 0.56, 0.06, 0.06, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.06, 0.06, 0.00, 0.00, 0.03, 0.03, 0.04, 0.05, 0.12, 0.13, 'The recording of the meter may be compared with the LCS after cross verifying the CT/PT ratio and MF at site and report may be sent to this office for review of record.', '02.11.2026', 'Assistant Executive Engineer', 'Renewable Energy Zone-III / MRT, NCES/Tirunelveli-11', 'signatures/eclouds.png', 'Copy submitted to the Superintending Engineer /REM/ NCES /Chennaip.\nCopy submitted to the Superintending Engineer / TEDC / Tirunelveli. (AO).\nCopy submitted to the Executive Engineer / REM/MRT/NCES /Chennai.\nCopy submitted to the Executive Engineer / D / Kallidaikurichi.\nCopy to the Assistant Executive Engineer / OA / IT/Chennai.\nCopy to the Assistant Executive Engineer / AMR/NCES/Chennai.\nCopy to the Assistant Engineer / D / Pappakudi.', NULL),
(3, 3, 'August', '2026', 'DEFECTIVE_METER_REPLACEMENT', 'defective_replacement', '2026-08-05', 'Lr. No. AEE/REZ/NCES/TIN/AE-I/F.HTSC.391-TIN/D.No:93/26', '06.08.2026', 'Assistant Executive Enginner,\nRenewable Energy Zone-III,\nNCES/Tirunelveli-11.', 'THE EXECUTIVE ENGINEER,\nDISTRIBUTION/TIN EDC,\nVALLIYOOR.', 'NCES/TIN - MRT/Muppandal – WEG HTSC No.079204720391/TIN – M/s. NATESAN SYNCHROCONES (P) LTD., - Vadakkankulam Section – Defective Energy Meter replaced on 05.08.2026 – Reporting of - Reg.', '1) Lr.No.AE/D/ Avaraikulam /F.Doc/D.no.111/26, dt.18.07.2026.\nPR.NO: TIT071AR1D129 , DT:18.07.2026, AMOUNT:Rs.5210/-\n2) Lr.no.AEE/REZ/NCES/TIN/AE-1/F.391-tin/D.no.90/26, DT.18.07.2026.\n3) Estt.&Supervn. Charges 22%. UTR NO.:DLXBH00018392504, dt.31.07.2026. Rs.9,790/-(with GST 18%)', 'The Assistant Engineer/Distribution/ Vadakkankulam has informed in the letter vide reference cited (1) above that the existing energy meter in the WEG HTSC No. 079204720391/TIN, 1x250KW, M/s. NATESAN SYNCHROCONES (P) LTD., was found no display and requested to replace the energy meter.\n\nBased on the letter, an estimate for collection of Estt. & Supervision charges has been prepared vide reference cited (2) above. After payment of Estt. & Supervision charges vide reference cited (3), the service connection was inspected on 05.08.2026 and the defective energy meter was replaced with a new NABL tested meter.\n\nThe details of released energy meter and new meter provided are furnished below.\n\nThe energy meter readings of released meter and new meter provided in WEG HTSC no. 079204720391/TIN are furnished below.', '1x250KW', '15/5A', '11000/110V', '300', 'ASCOTT (Party)', '115257', '15/5A', '11000/110V', '300', NULL, 'Schneider (Party)', '26003644', NULL, 'DLMS', '0.2s', 'CTR : -/5A, PTR : -/110V/√3', NULL, NULL, NULL, 'L&T (Party)', '22000079', '0.2s, DLMS', '-/5A', '-/110V/√3', 'INTERMITENT METER DISPLAY.', 'Sine waves', '06.06.2026', NULL, NULL, NULL, NULL, 1.19, NULL, 0.47, NULL, 0.00, NULL, 0.00, NULL, 0.10, NULL, 0.61, NULL, 0.52, NULL, 0.25, NULL, 1.64, NULL, 0.37, NULL, 0.00, NULL, 0.00, NULL, 0.00, NULL, 0.06, NULL, 0.30, NULL, 0.18, NULL, 0.19, NULL, 0.61, NULL, 'The recording of the meter may be compared with the above readings and report to this office for review and record.', '06.08.2026', 'Assistant Executive Enginner', 'Renewable Energy Zone-III, NCES/Tirunelveli-11.', 'signatures/natesan.png', 'Copy submitted to the Superintending Engineer/TEDC/Tirunelveli (AO/HT)\nCopy to the Assistant Executive Engineer/Distribution/Panagudi.', NULL),
(4, 4, 'May', '2026', 'METER_CHANGE_CALC', 'meter_change', '2026-05-31', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '3000', NULL, NULL, NULL, NULL, NULL, NULL, 'L&T', '26003581', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'L&T', '17256080', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(5, 5, 'May', '2026', 'METER_CHANGE_CALC', 'meter_change', '2026-05-31', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '3000', NULL, NULL, NULL, NULL, NULL, NULL, 'L&T', '26003158', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'L&T', '17256402', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(6, 6, 'October', '2026', 'NEW_ENTRY', 'new_commission', '2026-12-16', 'SE/TEDC/TVI,R/EEGL/AEEGL/AEGL/F', NULL, 'Assistant Executive Enginner,\r\nRenewable Energy Zone-III,\r\nNCES/Tirunelveli-11.', 'ASSISTANT EXECUTIVE ENGINEER,\r\nDISTRIBUTION/EAST,\r\nEAST/THIRUVALLUR', 'elect', 'chirak renew', 'The energy meter readings of released meter and new meter provided in WEG HTSC no. SPG-0010/VPM are furnished below.', '1x250KW', '15/5A', '11000/110V', '300', 'ASCOTT (Party)', '115257', '15/5A', '11000/110V', '300', NULL, 'Schneider (Party)', '26003644', NULL, 'DLMS', '0.2s', 'CTR : -/5A, PTR : -/110V/√3', NULL, NULL, NULL, 'L&T (Party)', '22000079', '0.2s, DLMS', '-/5A', '-/110V/√3', 'INTERMITENT METER DISPLAY.', 'Sine waves', '06.06.2026', NULL, NULL, NULL, NULL, 1.55, NULL, 0.01, NULL, 0.69, NULL, 0.00, NULL, 0.46, NULL, 0.37, NULL, 1.09, NULL, 0.28, NULL, 2.33, NULL, 0.45, NULL, 0.00, NULL, 0.39, NULL, 0.00, NULL, 0.05, NULL, 0.00, NULL, 0.30, NULL, 0.25, NULL, 0.82, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Date: 16.12.2026\r\nAssistant Executive Enginner\r\nRenewable Energy Zone-III, NCES/Tirunelveli-11.\r\nCopy submitted to the Superintending Engineer/TEDC/Tirunelveli (AO/HT)\r\nCopy to the Assistant Executive Engineer/Distribution/Panagudi.');

-- --------------------------------------------------------

--
-- Table structure for table `released_meter_readings`
--

CREATE TABLE `released_meter_readings` (
  `id` int(11) NOT NULL,
  `service_id` int(11) NOT NULL,
  `kwh_imp` decimal(12,2) DEFAULT NULL,
  `rate_a_imp` decimal(12,2) DEFAULT NULL,
  `rate_b_imp` decimal(12,2) DEFAULT NULL,
  `rate_c_imp` decimal(12,2) DEFAULT NULL,
  `rate_d_imp` decimal(12,2) DEFAULT NULL,
  `rate_e_imp` decimal(12,2) DEFAULT NULL,
  `kvarh_imp_lag` decimal(12,2) DEFAULT NULL,
  `kvarh_imp_lead` decimal(12,2) DEFAULT NULL,
  `kvah_imp` decimal(12,2) DEFAULT NULL,
  `kwh_exp` decimal(12,2) DEFAULT NULL,
  `rate_a_exp` decimal(12,2) DEFAULT NULL,
  `rate_b_exp` decimal(12,2) DEFAULT NULL,
  `rate_c_exp` decimal(12,2) DEFAULT NULL,
  `rate_d_exp` decimal(12,2) DEFAULT NULL,
  `rate_e_exp` decimal(12,2) DEFAULT NULL,
  `kvarh_exp_lag` decimal(12,2) DEFAULT NULL,
  `kvarh_exp_lead` decimal(12,2) DEFAULT NULL,
  `kvah_exp` decimal(12,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `released_meter_readings`
--

INSERT INTO `released_meter_readings` (`id`, `service_id`, `kwh_imp`, `rate_a_imp`, `rate_b_imp`, `rate_c_imp`, `rate_d_imp`, `rate_e_imp`, `kvarh_imp_lag`, `kvarh_imp_lead`, `kvah_imp`, `kwh_exp`, `rate_a_exp`, `rate_b_exp`, `rate_c_exp`, `rate_d_exp`, `rate_e_exp`, `kvarh_exp_lag`, `kvarh_exp_lead`, `kvah_exp`) VALUES
(1, 3, 29.86, 5.53, 5.25, 0.00, 9.71, 9.35, 9.29, 364.55, 377.29, 5146.60, 810.30, 841.36, 0.00, 2051.00, 1443.92, 2246.80, 209.11, 6282.38),
(2, 6, 1.16, 0.00, 0.59, 0.00, 0.19, 0.37, 0.87, 0.23, 1.80, 0.45, 0.00, 0.39, 0.00, 0.05, 0.00, 0.30, 0.26, 0.83);

-- --------------------------------------------------------

--
-- Table structure for table `services`
--

CREATE TABLE `services` (
  `id` int(11) NOT NULL,
  `service_number` varchar(100) NOT NULL,
  `service_name` varchar(255) NOT NULL,
  `month` varchar(20) NOT NULL,
  `year` varchar(10) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `services`
--

INSERT INTO `services` (`id`, `service_number`, `service_name`, `month`, `year`) VALUES
(1, 'SPG-0010/VPM', 'M/s. Oceanic Media', 'September', '2024'),
(2, 'SPG-227/TIN', 'M/s. Eclouds Eyarthi Private Limited', 'October', '2026'),
(3, '079204720391/TIN', 'M/s. Natesan Synchrocones (P) Ltd.', 'August', '2026'),
(4, '079204721530', 'The Ramco Cements Limited', 'May', '2026'),
(5, '079204721531', 'The Ramco Cements Limited', 'May', '2026'),
(6, 'SPG-0010/VPM', 'M/s. Eclouds Eyarthi Private Limited', 'October', '2026');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `username` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `username`, `password`, `created_at`) VALUES
(1, 'admin', '$2y$10$wuxSZQW5oKygT8pUn10gcu1DwySuT1BIR1nCip/LEjXCEeEJkvPZe', '2026-12-16 06:40:58');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `bulk_meter_records`
--
ALTER TABLE `bulk_meter_records`
  ADD PRIMARY KEY (`id`),
  ADD KEY `service_id` (`service_id`);

--
-- Indexes for table `meter_change_calcs`
--
ALTER TABLE `meter_change_calcs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `service_id` (`service_id`);

--
-- Indexes for table `meter_records`
--
ALTER TABLE `meter_records`
  ADD PRIMARY KEY (`id`),
  ADD KEY `service_id` (`service_id`);

--
-- Indexes for table `released_meter_readings`
--
ALTER TABLE `released_meter_readings`
  ADD PRIMARY KEY (`id`),
  ADD KEY `service_id` (`service_id`);

--
-- Indexes for table `services`
--
ALTER TABLE `services`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `bulk_meter_records`
--
ALTER TABLE `bulk_meter_records`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `meter_change_calcs`
--
ALTER TABLE `meter_change_calcs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=23;

--
-- AUTO_INCREMENT for table `meter_records`
--
ALTER TABLE `meter_records`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `released_meter_readings`
--
ALTER TABLE `released_meter_readings`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `services`
--
ALTER TABLE `services`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
