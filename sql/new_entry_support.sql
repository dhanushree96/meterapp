USE meter_db;

-- holds the editable ending text (Date / designation / office / copy lines) of user-added reports
ALTER TABLE meter_records ADD COLUMN IF NOT EXISTS end_block TEXT NULL;

-- check
SHOW COLUMNS FROM meter_records LIKE 'end_block';
