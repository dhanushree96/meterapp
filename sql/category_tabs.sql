USE meter_db;

-- report_type = which LAYOUT meter_database.php draws (do not change these to labels)
-- category    = which TAB the professor's list uses
ALTER TABLE meter_records ADD COLUMN IF NOT EXISTS category VARCHAR(50) NULL;

UPDATE meter_records SET category = CASE report_type
    WHEN 'COMMISSIONING'                THEN 'new_commission'
    WHEN 'COMMISSIONING_BULK_MF_CHANGE' THEN 'new_commission'
    WHEN 'DEFECTIVE_METER_REPLACEMENT'  THEN 'defective_replacement'
    WHEN 'METER_CHANGE_CALC'            THEN 'meter_change'
    ELSE category
END;

-- check
SELECT s.id, s.service_number, s.service_name, s.month, s.year, m.report_type, m.category
FROM meter_records m JOIN services s ON s.id = m.service_id ORDER BY s.id;
