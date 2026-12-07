-- Queries

-- 1 - Aggregate Query
-- Count how many active patients each physician is currently monitoring.
SELECT 
    e.PID AS physician_id,
    p.name AS physician_name,
    COUNT(m.patient_id) AS active_patients
FROM Physician e
JOIN Person p ON e.PID = p.PID
LEFT JOIN Monitor m ON e.PID = m.physician_id AND m.end IS NULL
GROUP BY e.PID, p.name;

-- 2 - Aggregate Query
-- Count the number of fields of expertise registered for each physician.
SELECT 
    e.PID AS physician_id,
    p.name AS physician_name,
    COUNT(f.field) AS specialty_count
FROM Physician e
JOIN Person p ON e.PID = p.PID
LEFT JOIN FieldOfExpertise f ON e.PID = f.PID
GROUP BY e.PID, p.name;

-- 3 - Join Query
-- List all physicians along with their certification numbers, phone numbers, and specialties.
SELECT 
    e.PID AS physician_id,
    p.name AS physician_name,
    e.certification_num,
    p.phone_number,
    f.field AS specialty
FROM Physician e
JOIN Person p ON e.PID = p.PID
JOIN FieldOfExpertise f ON e.PID = f.PID
ORDER BY p.name;

-- 4 - Aggregation Query & Join Query
-- Count the total number of medication doses administered by each nurse.
SELECT 
    e.PID AS nurse_id,
    p.name AS nurse_name,
    COUNT(a.medication_id) AS total_doses_administered
FROM Nurse e
JOIN Person p ON e.PID = p.PID
LEFT JOIN Administer a ON e.PID = a.nurse_id
GROUP BY e.PID, p.name;


-- 5 - Join Query
-- Show a log of all medications administered by nurses with patient names and medication types.
SELECT 
    p_nurse.name AS nurse_name,
    p_pat.name AS patient_name,
    m.type AS medication_type,
    a.amount AS dosage,
    a.date AS administered_at
FROM Administer a
JOIN Person p_nurse ON a.nurse_id = p_nurse.PID
JOIN Person p_pat ON a.patient_id = p_pat.PID
JOIN Medication m ON a.medication_id = m.medication_id
ORDER BY a.date DESC;

-- 6 - Nested Query
-- Finds physicians who have not yet concluded any monitoring sessions.
SELECT 
    e.PID AS physician_id,
    p.name AS physician_name
FROM Physician e
JOIN Person p ON e.PID = p.PID
WHERE e.PID NOT IN (
      SELECT physician_id
      FROM Monitor
      WHERE end IS NOT NULL
  );
  
-- 7 - Nested Query
-- Finds the ID, name, and assigned room of all patients who currently have an 'Ongoing' diagnosis.
SELECT 
    p.PID AS patient_id,
    per.name AS patient_name,
    s.room_num
FROM Patient p
JOIN Person per ON p.PID = per.PID
LEFT JOIN Stay s ON p.PID = s.PID AND s.check_out IS NULL
WHERE p.PID IN (
    SELECT PID
    FROM HealthRecord
    WHERE status = 'Ongoing'
);

-- 8 - Join Query
-- Retrieves all currently admitted patients who have an 'Ongoing' health record
-- displaying their PID, name, assigned room, primary diagnosis, monitoring physician's name, and physician's field of expertise
SELECT 
    p.PID AS patient_id,
    per_pat.name AS patient_name,
    s.room_num,
    hr.details_disease AS diagnosis,
    per_doc.name AS monitoring_physician,
    foe.field AS specialty,
    m.start AS monitoring_since
FROM Patient p
JOIN Person per_pat ON p.PID = per_pat.PID
JOIN Stay s ON p.PID = s.PID
JOIN HealthRecord hr ON p.PID = hr.PID
JOIN Monitor m ON p.PID = m.patient_id
JOIN Physician emp ON m.physician_id = emp.PID
JOIN Person per_doc ON emp.PID = per_doc.PID
LEFT JOIN FieldOfExpertise foe ON emp.PID = foe.PID
WHERE s.check_out IS NULL
  AND hr.status = 'Ongoing'
  AND m.end IS NULL
ORDER BY s.room_num, per_pat.name;

-- 9 - Aggregation Query & Join Query
-- Calculates the total number of distinct patients and total instruction fees ordered by each physician
-- filters to show physicians who have ordered at least 2 instructions
-- Aggregation Query & Join Query
SELECT 
    e.PID AS physician_id,
    per.name AS physician_name,
    COUNT(DISTINCT o.patient_id) AS patients_treated,
    COUNT(o.instruction_code) AS total_orders,
    SUM(i.fee) AS total_instruction_fees
FROM Physician e
JOIN Person per ON e.PID = per.PID
JOIN Orders o ON e.PID = o.physician_id
JOIN Instruction i ON o.instruction_code = i.code
GROUP BY e.PID, per.name
HAVING COUNT(o.instruction_code) >= 2
ORDER BY total_instruction_fees DESC;


-- 10 - Nested Query
-- identifies patients whose total invoiced charges exceed the average total invoiced amount across all hospital patients
-- displaying the room, total invoiced, total paid, and remaining balance of these patients
SELECT 
    pb.PID,
    pb.name AS patient_name,
    s.room_num,
    pb.total_invoiced,
    pb.total_paid,
    pb.balance
FROM patient_balance pb
LEFT JOIN Stay s ON pb.PID = s.PID AND s.check_out IS NULL
WHERE pb.total_invoiced > (
    SELECT AVG(total_invoiced)
    FROM patient_balance
)
ORDER BY pb.balance DESC;


-- Transactions (commented out so queries can run without updating tables)
/*
-- Transaction Objective:
    -- Admit a new patient, assign them to a room, open an invoice, and log
    -- the initial room charge, rolling back if room capacity or billing fails..
START TRANSACTION;

INSERT INTO Person (PID, name, address, phone_number)
VALUES ('P100', 'Elena Rostova', '742 Evergreen Ter, Chicago, IL', '773-555-5555');

INSERT INTO Patient (PID)
VALUES ('P100');

INSERT INTO Invoice (account_num, PID, issue_date, start_date, end_date)
VALUES ('ACC-900', 'P100', '2026-12-01', '2026-12-01', '2026-12-10');

INSERT INTO Payable (payable_id, account_num, issue_date, amount, description, date)
VALUES ('PAYB-900', 'ACC-900', '2026-12-01', 1800.00, '3 Nights Observation - Room 102', '2026-12-01');

INSERT INTO Stay (PID, room_num, check_in, check_out, payable_id)
VALUES ('P100', '102', '2026-12-01 09:00:00', '2026-12-04 11:00:00', 'PAYB-900');

COMMIT;


-- Transaction Objective:
    -- Records a physician's order, assigns a nurse to execute it.
    -- Post fee to patient's bill once nurse has completed instructions.
START TRANSACTION;

INSERT INTO Orders (patient_id, instruction_code, physician_id)
VALUES ('P100', 'INS-01', 'E001');

INSERT INTO Payable (payable_id, account_num, issue_date, amount, description, date)
SELECT 'PAYB-901', 'ACC-900', '2026-12-01', fee, description, '2026-12-02'
FROM Instruction
WHERE code = 'INS-01';

INSERT INTO Execution (patient_id, nurse_id, instruction_code, status, payable_id)
VALUES ('P100', 'E002', 'INS-01', 'Completed', 'PAYB-901');

COMMIT;

-- Transaction Objective:
    -- Record a patient's discharge and tentatively add a late checkout fee.
    -- Roll back to the savepoint to waive the fee while keeping the discharge set.
START TRANSACTION;

UPDATE Stay
SET check_out = '2026-12-06 11:00:00'
WHERE PID = 'P001' AND check_out IS NULL;

-- post room charge for the stay
INSERT INTO Payable (payable_id, account_num, issue_date, amount, description, date)
VALUES ('PAYB-950', 'ACC-101', '2026-12-01', 500.00, '1 Night Accommodation - Room 101', '2026-12-06');

UPDATE Stay
SET payable_id = 'PAYB-950'
WHERE PID = 'P001' AND check_in = '2026-12-05 08:00:00';

SAVEPOINT patient_discharged;                           -- bookmark after discharge update

INSERT INTO Payable (payable_id, account_num, issue_date, amount, description, date)
VALUES ('PAYB-999', 'ACC-101', '2026-12-01', 150.00, 'Late Checkout Fee', '2026-12-06');        -- tentative $150.00 late checkout fee added

ROLLBACK TO SAVEPOINT patient_discharged;               -- fee undone, checkout is still confirmed

COMMIT;
*/
