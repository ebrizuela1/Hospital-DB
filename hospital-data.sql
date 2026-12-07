USE hospital;

-- =====================================================================
-- 1. PERSON (16 rows: 6 Patients + 10 Employees)
-- =====================================================================
INSERT INTO Person (PID, name, address, phone_number) VALUES
('P001', 'Marcus Vance', '114 N State St, Chicago, IL', '312-555-0101'),
('P002', 'Sofia Alvarez', '228 W Madison St, Chicago, IL', '312-555-0102'),
('P003', 'David Kim', '350 E Wacker Dr, Chicago, IL', '312-555-0103'),
('P004', 'Hannah Brooks', '412 S Michigan Ave, Chicago, IL', '312-555-0104'),
('P005', 'Tariq Hassan', '519 N Clark St, Chicago, IL', '312-555-0105'),
('P006', 'Claire Bennett', '630 W Jackson Blvd, Chicago, IL', '312-555-0106'),
('E001', 'Dr. Arjun Patel', '800 S Wood St, Chicago, IL', '312-555-0201'),
('E002', 'Rachel Green, RN', '815 S Ashland Ave, Chicago, IL', '312-555-0202'),
('E003', 'Dr. Evelyn Chen', '902 W Taylor St, Chicago, IL', '312-555-0203'),
('E004', 'Dr. Lucas Morales', '940 W Harrison St, Chicago, IL', '312-555-0204'),
('E005', 'Nathaniel Brooks, RN', '1015 S Damen Ave, Chicago, IL', '312-555-0205'),
('E006', 'Priya Nair, RN', '1120 W Polk St, Chicago, IL', '312-555-0206'),
('E007', 'Dr. Grace Okafor', '1200 W Roosevelt Rd, Chicago, IL', '312-555-0207'),
('E008', 'Dr. Samuel Ortiz', '1310 S Halsted St, Chicago, IL', '312-555-0208'),
('E009', 'Mei Tanaka, RN', '1425 W Fillmore St, Chicago, IL', '312-555-0209'),
('E010', 'Jordan Ellis, RN', '1530 S Racine Ave, Chicago, IL', '312-555-0210');


-- =====================================================================
-- 2a. PHYSICIAN (5 rows)
-- =====================================================================
INSERT INTO Physician (PID, certification_num) VALUES
('E001', 'MD-IL-88410'),
('E003', 'MD-IL-88425'),
('E004', 'MD-IL-88439'),
('E007', 'MD-IL-88452'),
('E008', 'MD-IL-88467');


-- =====================================================================
-- 2b. NURSE (5 rows)
-- =====================================================================
INSERT INTO Nurse (PID, certification_num) VALUES
('E002', 'RN-IL-44102'),
('E005', 'RN-IL-44118'),
('E006', 'RN-IL-44134'),
('E009', 'RN-IL-44147'),
('E010', 'RN-IL-44159');


-- =====================================================================
-- 3. FIELD OF EXPERTISE (5 rows for Physicians)
-- =====================================================================
INSERT INTO FieldOfExpertise (PID, field) VALUES
('E001', 'Cardiology'),
('E001', 'Internal Medicine'),
('E003', 'Neurology'),
('E004', 'Orthopedics'),
('E004', 'Sports Medicine');


-- =====================================================================
-- 4. INITIAL PAYABLES FOR ROOMS (5 rows, invoice linked after Invoice insert)
-- =====================================================================
INSERT INTO Payable (payable_id, account_num, issue_date, amount, description, date) VALUES
('PAYB-001', NULL, NULL, 1500.00, '3 Nights Accommodation - Room 101', '2026-12-02'),
('PAYB-002', NULL, NULL, 1200.00, '2 Nights Accommodation - Room 102', '2026-12-02'),
('PAYB-003', NULL, NULL, 2400.00, '3 Nights ICU Accommodation - Room 201', '2026-12-03'),
('PAYB-004', NULL, NULL, 900.00, '2 Nights Standard Care - Room 202', '2026-12-03'),
('PAYB-005', NULL, NULL, 1800.00, '3 Nights Private Suite - Room 301', '2026-12-04');


-- =====================================================================
-- 5. ROOM (5 rows)
-- =====================================================================
INSERT INTO Room (room_num, capacity, nightly_fee) VALUES
('101', 2, 500.00),
('102', 2, 600.00),
('201', 1, 800.00),
('202', 3, 450.00),
('301', 1, 600.00);


-- =====================================================================
-- 6. PATIENT (6 rows)
-- =====================================================================
INSERT INTO Patient (PID) VALUES
('P001'), ('P002'), ('P003'), ('P004'), ('P005'), ('P006');


-- =====================================================================
-- 6b. STAY (9 rows; P001 has check_out = NULL for active stay & Transaction 3)
-- =====================================================================
INSERT INTO Stay (PID, room_num, check_in, check_out, payable_id) VALUES
('P001', '101', '2026-11-29 08:30:00', '2026-12-02 10:00:00', 'PAYB-001'),
('P002', '102', '2026-11-30 10:00:00', '2026-12-02 09:00:00', 'PAYB-002'),
('P003', '201', '2026-11-30 14:15:00', '2026-12-03 11:30:00', 'PAYB-003'),
('P004', '202', '2026-12-01 09:00:00', '2026-12-03 11:00:00', 'PAYB-004'),
('P006', '301', '2026-12-01 07:45:00', '2026-12-04 10:00:00', 'PAYB-005'),
('P002', '101', '2026-12-02 09:00:00', NULL, NULL),
('P005', '202', '2026-12-02 16:00:00', NULL, NULL),
('P003', '202', '2026-12-03 12:00:00', NULL, NULL),
('P001', '101', '2026-12-05 08:00:00', NULL, NULL);


-- =====================================================================
-- 7. INVOICE (6 rows; includes reused account_num 'ACC-101' on different dates)
-- =====================================================================
INSERT INTO Invoice (account_num, PID, issue_date, start_date, end_date) VALUES
('ACC-101', 'P001', '2026-12-01', '2026-12-01', '2026-12-15'),
('ACC-102', 'P002', '2026-12-01', '2026-12-01', '2026-12-15'),
('ACC-103', 'P003', '2026-12-02', '2026-12-02', '2026-12-16'),
('ACC-104', 'P004', '2026-12-01', '2026-12-01', '2026-12-10'),
('ACC-105', 'P005', '2026-12-02', '2026-12-02', '2026-12-15'),
('ACC-101', 'P006', '2026-12-03', '2026-12-03', '2026-12-18');


-- =====================================================================
-- 8. LINK INITIAL ROOM PAYABLES & ADD MEDICATION / INSTRUCTION PAYABLES (16 rows total)
-- =====================================================================
UPDATE Payable SET account_num = 'ACC-101', issue_date = '2026-12-01' WHERE payable_id = 'PAYB-001';
UPDATE Payable SET account_num = 'ACC-102', issue_date = '2026-12-01' WHERE payable_id = 'PAYB-002';
UPDATE Payable SET account_num = 'ACC-103', issue_date = '2026-12-02' WHERE payable_id = 'PAYB-003';
UPDATE Payable SET account_num = 'ACC-104', issue_date = '2026-12-01' WHERE payable_id = 'PAYB-004';
UPDATE Payable SET account_num = 'ACC-101', issue_date = '2026-12-03' WHERE payable_id = 'PAYB-005';

INSERT INTO Payable (payable_id, account_num, issue_date, amount, description, date) VALUES
-- Medication payables
('PAYB-006', 'ACC-101', '2026-12-01', 120.00, 'Atorvastatin 20mg Supply', '2026-12-02'),
('PAYB-016', 'ACC-101', '2026-12-01', 120.00, 'Atorvastatin 20mg Supply', '2026-12-02'),
('PAYB-007', 'ACC-102', '2026-12-01', 250.00, 'Ceftriaxone IV Infusion', '2026-12-02'),
('PAYB-008', 'ACC-103', '2026-12-02', 310.00, 'Levetiracetam Anti-Seizure Dose', '2026-12-03'),
('PAYB-009', 'ACC-104', '2026-12-01', 85.00, 'Ibuprofen 600mg Prescription', '2026-12-02'),
('PAYB-010', 'ACC-105', '2026-12-02', 190.00, 'Albuterol Nebulizer Solution', '2026-12-03'),
-- Instruction payables
('PAYB-011', 'ACC-101', '2026-12-01', 350.00, '12-Lead Electrocardiogram (ECG)', '2026-12-02'),
('PAYB-012', 'ACC-102', '2026-12-01', 420.00, 'Comprehensive Metabolic Panel', '2026-12-02'),
('PAYB-013', 'ACC-103', '2026-12-02', 950.00, 'Cranial MRI Scan with Contrast', '2026-12-03'),
('PAYB-014', 'ACC-104', '2026-12-01', 280.00, 'Lower Extremity X-Ray Series', '2026-12-02'),
('PAYB-015', 'ACC-101', '2026-12-03', 300.00, 'Post-Op Physical Therapy Eval', '2026-12-04');


-- =====================================================================
-- 9. PAYMENT (6 rows; all amounts validated by trg_prevent_overpayment)
-- =====================================================================
INSERT INTO Payment (payment_id, PID, date, amount) VALUES
('PMT-001', 'P001', '2026-12-03', 1000.00),
('PMT-002', 'P002', '2026-12-03', 800.00),
('PMT-003', 'P003', '2026-12-04', 1500.00),
('PMT-004', 'P004', '2026-12-03', 1265.00),
('PMT-005', 'P005', '2026-12-04', 100.00),
('PMT-006', 'P006', '2026-12-05', 900.00);


-- =====================================================================
-- 10. HEALTH RECORD (6 rows; weak entity keyed by record_id + PID)
-- =====================================================================
INSERT INTO HealthRecord (record_id, PID, description, diagnose_date, status, details_disease) VALUES
('HR-001', 'P001', 'Patient admitted with chest tightness and elevated troponin levels.', '2026-12-01', 'Ongoing', 'Acute Coronary Syndrome'),
('HR-002', 'P001', 'History of controlled essential hypertension.', '2025-06-14', 'Resolved', 'Hypertension'),
('HR-003', 'P002', 'High fever and productive cough with right lower lobe infiltrate.', '2026-12-01', 'Ongoing', 'Bacterial Pneumonia'),
('HR-004', 'P003', 'Sudden onset focal seizure episode requiring neuro observation.', '2026-12-02', 'Ongoing', 'Focal Epilepsy'),
('HR-005', 'P004', 'Closed distal radius fracture stabilized with orthopedic cast.', '2026-12-01', 'Resolved', 'Distal Radius Fracture'),
('HR-006', 'P005', 'Acute bronchospasm triggered by seasonal allergen exposure.', '2026-12-02', 'Ongoing', 'Acute Asthma Exacerbation');


-- =====================================================================
-- 11. MEDICATION (5 rows)
-- =====================================================================
INSERT INTO Medication (medication_id, type) VALUES
('MED-001', 'Tablet'),
('MED-002', 'IV Drip'),
('MED-003', 'Capsule'),
('MED-004', 'Tablet'),
('MED-005', 'Inhaler');


-- =====================================================================
-- 12. INSTRUCTION (5 rows; includes INS-01 used in Transaction 2)
-- =====================================================================
INSERT INTO Instruction (code, description, fee) VALUES
('INS-01', '12-Lead Electrocardiogram (ECG)', 350.00),
('INS-02', 'Comprehensive Metabolic Panel', 420.00),
('INS-03', 'Cranial MRI Scan with Contrast', 950.00),
('INS-04', 'Lower Extremity X-Ray Series', 280.00),
('INS-05', 'Post-Op Physical Therapy Eval', 300.00);


-- =====================================================================
-- 13. ADMINISTER (6 rows)
-- =====================================================================
INSERT INTO Administer (medication_id, patient_id, nurse_id, amount, date, payable_id) VALUES
('MED-001', 'P001', 'E002', '20 mg', '2026-12-01 20:00:00', 'PAYB-006'),
('MED-001', 'P001', 'E002', '20 mg', '2026-12-02 20:00:00', 'PAYB-016'),
('MED-002', 'P002', 'E005', '1000 mg', '2026-12-02 08:00:00', 'PAYB-007'),
('MED-003', 'P003', 'E006', '500 mg', '2026-12-02 18:30:00', 'PAYB-008'),
('MED-004', 'P004', 'E002', '600 mg', '2026-12-01 12:00:00', 'PAYB-009'),
('MED-005', 'P005', 'E005', '2.5 mg', '2026-12-03 09:15:00', 'PAYB-010');


-- =====================================================================
-- 14. ORDERS (6 rows)
-- =====================================================================
INSERT INTO Orders (patient_id, instruction_code, physician_id) VALUES
('P001', 'INS-01', 'E001'),
('P002', 'INS-02', 'E001'),
('P003', 'INS-03', 'E003'),
('P004', 'INS-04', 'E004'),
('P005', 'INS-02', 'E001'),
('P006', 'INS-05', 'E004');


-- =====================================================================
-- 15. EXECUTION (6 rows)
-- =====================================================================
INSERT INTO Execution (patient_id, nurse_id, instruction_code, status, payable_id) VALUES
('P001', 'E002', 'INS-01', 'Completed', 'PAYB-011'),
('P002', 'E005', 'INS-02', 'Completed', 'PAYB-012'),
('P003', 'E006', 'INS-03', 'Completed', 'PAYB-013'),
('P004', 'E002', 'INS-04', 'Completed', 'PAYB-014'),
('P005', 'E005', 'INS-02', 'Pending', NULL),
('P006', 'E006', 'INS-05', 'Completed', 'PAYB-015');


-- =====================================================================
-- 16. MONITOR (6 rows)
-- =====================================================================
INSERT INTO Monitor (patient_id, physician_id, start, end) VALUES
('P001', 'E001', '2026-12-01', NULL),
('P002', 'E001', '2026-12-01', NULL),
('P003', 'E003', '2026-12-02', NULL),
('P004', 'E004', '2026-12-01', '2026-12-03'),
('P005', 'E001', '2026-12-02', NULL),
('P006', 'E004', '2026-12-03', NULL);