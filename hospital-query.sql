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
    p.room_num
FROM Patient p
JOIN Person per ON p.PID = per.PID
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
    p.room_num,
    hr.details_disease AS diagnosis,
    per_doc.name AS monitoring_physician,
    foe.field AS specialty,
    m.start AS monitoring_since
FROM Patient p
JOIN Person per_pat ON p.PID = per_pat.PID
JOIN HealthRecord hr ON p.PID = hr.PID
JOIN Monitor m ON p.PID = m.patient_id
JOIN Physician emp ON m.physician_id = emp.PID
JOIN Person per_doc ON emp.PID = per_doc.PID
LEFT JOIN FieldOfExpertise foe ON emp.PID = foe.PID
WHERE p.check_out IS NULL
  AND hr.status = 'Ongoing'
  AND m.end IS NULL
ORDER BY p.room_num, per_pat.name;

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
    p.room_num,
    pb.total_invoiced,
    pb.total_paid,
    pb.balance
FROM patient_balance pb
JOIN Patient p ON pb.PID = p.PID
WHERE pb.total_invoiced > (
    SELECT AVG(total_invoiced)
    FROM patient_balance
)
ORDER BY pb.balance DESC;

-- 11 - Join Query
-- Lists every individual payable item for each patient and whether it is a room, medication, or instruction charge
SELECT 
    per.name AS patient_name,
    pay.payable_id,
    pay.date,
    pay.description,
    pay.amount
FROM Person per
JOIN Invoice i ON per.PID = i.PID
JOIN Payable pay ON pay.account_num = i.account_num AND pay.issue_date = i.issue_date
LEFT JOIN RoomCharge rc ON pay.payable_id = rc.payable_id
LEFT JOIN MedCharge mc ON pay.payable_id = mc.payable_id
ORDER BY per.name, pay.date;

-- 12 - Join Query
-- Finds pairs of patients who shared a room
SELECT 
    p1.room_num,
    per1.name AS patient_1,
    per2.name AS patient_2
FROM Patient p1
JOIN Patient p2 ON p1.room_num = p2.room_num AND p1.PID < p2.PID
JOIN Person per1 ON p1.PID = per1.PID
JOIN Person per2 ON p2.PID = per2.PID
WHERE p1.check_in < COALESCE(p2.check_out, NOW())
  AND p2.check_in < COALESCE(p1.check_out, NOW())
ORDER BY p1.room_num;

-- 13 - Aggregation Query & Join Query
-- Shows how many room charges each room has generated and the total revenue from each room
SELECT 
    r.room_num,
    COUNT(rc.payable_id) AS num_charges,
    COALESCE(SUM(pay.amount), 0) AS room_revenue
FROM Room r
LEFT JOIN RoomCharge rc ON r.room_num = rc.room_num
LEFT JOIN Payable pay ON rc.payable_id = pay.payable_id
GROUP BY r.room_num
ORDER BY room_revenue DESC;

-- 14 - Join Query
-- Lists instructions that nurses have not yet completed, with the patient and nurse involved
SELECT 
    per_pat.name AS patient_name,
    per_nurse.name AS nurse_name,
    i.description AS instruction,
    e.status
FROM Execution e
JOIN Person per_pat ON e.patient_id = per_pat.PID
JOIN Person per_nurse ON e.nurse_id = per_nurse.PID
JOIN Instruction i ON e.instruction_code = i.code
WHERE e.status <> 'Completed';

-- 15 - Nested Query
-- Finds physicians who have not ordered any instructions for patients
SELECT 
    ph.PID AS physician_id,
    per.name AS physician_name
FROM Physician ph
JOIN Person per ON ph.PID = per.PID
WHERE NOT EXISTS (
    SELECT *
    FROM Orders o
    WHERE o.physician_id = ph.PID
);

-- Transactions (commented out so queries can run without updating tables)
/*
-- Transaction Objective:
    -- Admit a new patient, assign them to a room, open an invoice, and log
    -- the initial room charge, rolling back if room capacity or billing fails..
START TRANSACTION;

INSERT INTO Person (PID, name, address, phone_number)
VALUES ('P100', 'Elena Rostova', '742 Evergreen Ter, Chicago, IL', '773-555-5555');

INSERT INTO Patient (PID, room_num, check_in, check_out)
VALUES ('P100', '101', '2026-12-01 09:00:00', '2026-12-04 11:00:00');

INSERT INTO Invoice (account_num, PID, issue_date, start_date, end_date)
VALUES ('ACC-900', 'P100', '2026-12-01', '2026-12-01', '2026-12-10');

INSERT INTO Payable (payable_id, account_num, issue_date, amount, description, date)
VALUES ('PAYB-900', 'ACC-900', '2026-12-01', 1500.00, '3 Nights Observation - Room 101', '2026-12-01');

INSERT INTO RoomCharge (payable_id, room_num)
VALUES ('PAYB-900', '101');

COMMIT;


-- Transaction Objective:
    -- Records a physician's order, assigns a nurse to execute it.
    -- Post fee to patient's bill once nurse has completed instructions.
START TRANSACTION;

INSERT INTO Orders (patient_id, instruction_code, physician_id)
VALUES ('P100', 'INS-01', 'E001');

INSERT INTO Execution (patient_id, nurse_id, instruction_code, status)
VALUES ('P100', 'E002', 'INS-01', 'Completed');

INSERT INTO Payable (payable_id, account_num, issue_date, amount, description, date)
SELECT 'PAYB-901', 'ACC-900', '2026-12-01', fee, description, '2026-12-02'
FROM Instruction
WHERE code = 'INS-01';

INSERT INTO InstructionCharge (payable_id, instruction_code)
VALUES ('PAYB-901', 'INS-01');

COMMIT;

-- Transaction Objective:
    -- Record a patient's discharge and tentatively add a late checkout fee.
    -- Roll back to the savepoint to waive the fee while keeping the discharge set.
START TRANSACTION;

UPDATE Patient
SET check_out = '2026-12-06 11:00:00'
WHERE PID = 'P001';

SAVEPOINT patient_discharged;                           -- bookmark after discharge update

INSERT INTO Payable (payable_id, account_num, issue_date, amount, description, date)
VALUES ('PAYB-999', 'ACC-101', '2026-12-01', 150.00, 'Late Checkout Fee', '2026-12-06');        -- tentative $150.00 late checkout fee added

ROLLBACK TO SAVEPOINT patient_discharged;               -- fee undone, checkout is still confirmed

COMMIT;

*/
