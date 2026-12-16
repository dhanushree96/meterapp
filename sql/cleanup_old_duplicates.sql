-- STEP 1: look first. Every report should appear ONCE per service_number + month + year.
SELECT id, service_number, service_name, month, year FROM services ORDER BY service_number, id;

-- STEP 2: keep only the NEWEST row (highest id) for each service_number + month + year.
-- Old rows (e.g. the earlier Natesan record with MF 30 and "[cite: 14]") are removed.
-- Children first, then services.
DELETE m FROM meter_records m
  JOIN services s1 ON m.service_id = s1.id
  JOIN services s2 ON s1.service_number = s2.service_number AND s1.month = s2.month AND s1.year = s2.year AND s1.id < s2.id;

DELETE b FROM bulk_meter_records b
  JOIN services s1 ON b.service_id = s1.id
  JOIN services s2 ON s1.service_number = s2.service_number AND s1.month = s2.month AND s1.year = s2.year AND s1.id < s2.id;

DELETE r FROM released_meter_readings r
  JOIN services s1 ON r.service_id = s1.id
  JOIN services s2 ON s1.service_number = s2.service_number AND s1.month = s2.month AND s1.year = s2.year AND s1.id < s2.id;

DELETE c FROM meter_change_calcs c
  JOIN services s1 ON c.service_id = s1.id
  JOIN services s2 ON s1.service_number = s2.service_number AND s1.month = s2.month AND s1.year = s2.year AND s1.id < s2.id;

DELETE s1 FROM services s1
  JOIN services s2 ON s1.service_number = s2.service_number AND s1.month = s2.month AND s1.year = s2.year AND s1.id < s2.id;

-- STEP 3: confirm, then open the report using the NEW id (not service_id=3)
SELECT s.id, s.service_number, s.service_name, s.month, s.year, m.report_type, m.mf
FROM services s LEFT JOIN meter_records m ON m.service_id = s.id ORDER BY s.id;
