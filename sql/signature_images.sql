USE meter_db;

ALTER TABLE meter_records ADD COLUMN IF NOT EXISTS sign_image VARCHAR(255) NULL;

UPDATE meter_records m JOIN services s ON s.id = m.service_id
SET m.sign_image = 'signatures/oceanic.png'  WHERE s.service_number = 'SPG-0010/VPM';

UPDATE meter_records m JOIN services s ON s.id = m.service_id
SET m.sign_image = 'signatures/eclouds.png'  WHERE s.service_number = 'SPG-227/TIN';

UPDATE meter_records m JOIN services s ON s.id = m.service_id
SET m.sign_image = 'signatures/natesan.png'  WHERE s.service_number = '079204720391/TIN';

-- check
SELECT s.service_number, s.service_name, m.sign_image
FROM meter_records m JOIN services s ON s.id = m.service_id ORDER BY s.id;
