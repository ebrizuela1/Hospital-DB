
DROP DATABASE IF EXISTS hospital;
CREATE DATABASE hospital;
USE hospital;

-- ============ PEOPLE ===============================

-- Person Entity
CREATE TABLE IF NOT EXISTS Person(
	PID VARCHAR(20) PRIMARY KEY,
    name VARCHAR(50),
    address VARCHAR(50),
    phone_number VARCHAR(15)
)ENGINE = innoDB;

-- Patient Entity
    -- removed room_num FK since Room table has not been created yet, 
    -- we cannot simply change the order of table creation since Room also references 
    -- Patient. ALTER table needed (after Room is created)
CREATE TABLE IF NOT EXISTS Patient(
	PID VARCHAR(20) PRIMARY KEY,
    room_num VARCHAR(5) NOT NULL,
    check_in DATETIME,
    check_out DATETIME,
    
    FOREIGN KEY (PID) REFERENCES Person(PID)
)ENGINE = innoDB;

-- Employee Entity
CREATE TABLE IF NOT EXISTS Employee(
	PID VARCHAR(20) PRIMARY KEY,
    certification_num VARCHAR(20),
    title VARCHAR(30),
    
    FOREIGN KEY (PID) REFERENCES Person(PID)
)ENGINE = innoDB;

-- Field of Expertise Attribute
CREATE TABLE IF NOT EXISTS FieldOfExpertise(
	PID VARCHAR(20),
    field VARCHAR(20),
    
    PRIMARY KEY (PID, field),
    FOREIGN KEY (PID) REFERENCES Employee(PID)
)ENGINE = innoDB;


-- ============ Expenses ===============================

-- Invoice Entity
    -- Modified Primary Key since the account number is not
    -- always unique (account number maybe reused)
CREATE TABLE IF NOT EXISTS Invoice(
	account_num VARCHAR(20),
    PID VARCHAR(20),
    issue_date DATE,
    start_date DATE,
    end_date DATE,
    
    PRIMARY KEY (account_num, issue_date),
    FOREIGN KEY (PID) REFERENCES Patient(PID)
)ENGINE = innoDB;

-- Payable Entity
-- Included issue_date, to be part of the composite FK (account_num, issue_date)
CREATE TABLE IF NOT EXISTS Payable(
	payable_id VARCHAR(20) PRIMARY KEY,
    account_num VARCHAR(20),
    issue_date DATE,
    amount DECIMAL(10, 2),
    description VARCHAR(100),
    date DATE,
    
    FOREIGN KEY (account_num, issue_date) REFERENCES Invoice(account_num, issue_date)
)ENGINE = innoDB;

-- Payment Weak Entity
CREATE TABLE IF NOT EXISTS Payment(
	payment_id VARCHAR(20),
    PID VARCHAR(20),
    date DATE,
    amount DECIMAL(10, 2),
    
    PRIMARY KEY(payment_id, PID),
    FOREIGN KEY (PID) REFERENCES Patient(PID)
)ENGINE = innoDB;

-- Health Record Weak Entity
CREATE TABLE IF NOT EXISTS HealthRecord(
	record_id VARCHAR(20),
    PID VARCHAR(20),
    description VARCHAR(300),
    diagnose_date DATE,
    status VARCHAR(10),
    details_disease VARCHAR(50),
    
    PRIMARY KEY(record_id, PID),
    FOREIGN KEY (PID) REFERENCES Patient(PID)
)ENGINE = innoDB;

-- Medication Entity
CREATE TABLE IF NOT EXISTS Medication(
	medication_id VARCHAR(20) PRIMARY KEY,
    payable_id VARCHAR(20),
    type VARCHAR(10),
    
    
    FOREIGN KEY (payable_id) REFERENCES Payable(payable_id)
)ENGINE = innoDB;

-- Room Entity
CREATE TABLE IF NOT EXISTS Room(
	room_num VARCHAR(5) PRIMARY KEY,
    capacity INT,
    nightly_fee DECIMAL(10, 2),
    payable_id VARCHAR(20) NOT NULL,
        
    FOREIGN KEY (payable_id) REFERENCES Payable(payable_id)
)ENGINE = innoDB;

-- ALTER TABLE for Patient FK (room_num) only after Room table is created
ALTER TABLE Patient
ADD CONSTRAINT Patient_room
FOREIGN KEY (room_num) REFERENCES Room(room_num);


-- Instructions Entity
CREATE TABLE IF NOT EXISTS Instruction(
	code VARCHAR(20) PRIMARY KEY,
    payable_id VARCHAR(20),
    description VARCHAR(100),
    fee DECIMAL(10, 2),
    
    FOREIGN KEY (payable_id) REFERENCES Payable(payable_id)
)ENGINE = innoDB;


-- ============ ACTIONS ===============================

-- Administer Relationship
    -- MODIFIED : primary key, a nurse can given the same patient 
    --            the same medication. added Date to primary key
CREATE TABLE IF NOT EXISTS Administer(
	medication_id VARCHAR(20),
    patient_id VARCHAR(20),
    nurse_id VARCHAR(20),
    amount VARCHAR(20),
    date DATETIME,
    
    PRIMARY KEY(medication_id, patient_id, nurse_id, date),
    FOREIGN KEY (medication_id) REFERENCES Medication(medication_id),
    FOREIGN KEY (patient_id) REFERENCES Patient(PID),
    FOREIGN KEY (nurse_id) REFERENCES Employee(PID)
)ENGINE = innoDB;

-- Execution Relationship
CREATE TABLE IF NOT EXISTS Execution(
    patient_id VARCHAR(20),
    nurse_id VARCHAR(20),
    instruction_code VARCHAR(20),
    status VARCHAR(20),
    
    PRIMARY KEY(patient_id, nurse_id, instruction_code),
    
    FOREIGN KEY (patient_id) REFERENCES Patient(PID),
    FOREIGN KEY (nurse_id) REFERENCES Employee(PID),
    FOREIGN KEY (instruction_code) REFERENCES Instruction(code)
)ENGINE = innoDB;


-- Orders Relationship
CREATE TABLE IF NOT EXISTS Orders(
    patient_id VARCHAR(20),
    instruction_code VARCHAR(20),
    physician_id VARCHAR(20),
    
    
    PRIMARY KEY(patient_id, instruction_code, physician_id),
    
    FOREIGN KEY (patient_id) REFERENCES Patient(PID),
    FOREIGN KEY (physician_id) REFERENCES Employee(PID),
    FOREIGN KEY (instruction_code) REFERENCES Instruction(code)
)ENGINE = innoDB;

-- Monitor Relationship
    -- Every monitoring session needs a start date NOT NULL
CREATE TABLE IF NOT EXISTS Monitor(
    patient_id VARCHAR(20),
	physician_id VARCHAR(20),
    start DATE NOT NULL, 
    end DATE NULL, -- Monitoring may still be in session
	
    PRIMARY KEY(patient_id, physician_id, start),
    
    FOREIGN KEY (patient_id) REFERENCES Patient(PID),
    FOREIGN KEY (physician_id) REFERENCES Employee(PID)
)ENGINE = innoDB;


-- =============== VIEWs , TRIGGERs, TRANSACTIONs =========================

-- Invoice Total View 
    -- one row per invoice will be the SUM of all payable linked to that invoice
    -- We join Payable on BOTH issue_date AND account_num since the account number can be reused
CREATE VIEW invoice_total AS
SELECT i.account_num, i.issue_date, i.PID, i.start_date, i.end_date, COALESCE(SUM(p.amount), 0) as total_amount
FROM Invoice i
LEFT JOIN Payable p ON p.account_num = i.account_num AND p.issue_date = i.issue_date
GROUP BY i.account_num, i.issue_date;


-- total invoiced per patient
CREATE VIEW patient_invoiced as 
SELECT PID, SUM(total_amount) as total_invoiced
FROM invoice_total
GROUP BY PID;

-- total paid by patient 
CREATE VIEW patient_paid AS
SELECT PID, SUM(amount) as total_paid
FROM Payment
GROUP BY PID;

-- Patient Balance TOTAL using : ( patient_invoiced, patient_paid ) to calculate the difference
    -- The balance of each patient will be BALANCE = TOTAL_INVOICED - TOTAL_PAYMENTS

    -- patient_balance ( PID, name, total_invoiced, total_paid, balance)
CREATE VIEW patient_balance AS
SELECT p.PID, 
        per.name,
        COALESCE(i.total_invoiced, 0) as total_invoiced,
        COALESCE(pd.total_paid, 0) as total_paid,
        COALESCE(i.total_invoiced, 0) - COALESCE(pd.total_paid, 0) as balance
FROM Patient p
JOIN Person per ON per.PID = p.PID
LEFT JOIN patient_invoiced i ON i.PID = p.PID
LEFT JOIN patient_paid pd ON pd.PID = p.PID;


DELIMITER //

-- trg_check_room_capacity 
    -- Prevents assigning a patient to a room that has already reached its maximum capacity.
CREATE TRIGGER trg_check_room_capacity
BEFORE INSERT ON Patient
FOR EACH ROW
BEGIN
    DECLARE current_occupants INT;
    DECLARE max_capacity INT;

    SELECT capacity INTO max_capacity
    FROM Room
    WHERE room_num = NEW.room_num;

    SELECT COUNT(*) INTO current_occupants
    FROM Patient
    WHERE room_num = NEW.room_num
      AND (check_out IS NULL OR check_out > NEW.check_in);

    IF current_occupants >= max_capacity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot assign patient: Room is at full capacity.';
    END IF;
END //

-- trg_validate_payable_date
    -- Ensures every payable item falls within its linked invoice's start_date and end_date.
CREATE TRIGGER trg_validate_payable_date
BEFORE INSERT ON Payable
FOR EACH ROW
BEGIN
    DECLARE inv_start DATE;
    DECLARE inv_end DATE;

    SELECT start_date, end_date INTO inv_start, inv_end
    FROM Invoice
    WHERE account_num = NEW.account_num
      AND issue_date = NEW.issue_date;

    IF NEW.date < inv_start OR NEW.date > inv_end THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Payable date must fall within the invoice start_date and end_date.';
    END IF;
END //

-- trg_prevent_overpayment
    -- Ensures payment amounts are positive and do not exceed the patient's current owed balance.
CREATE TRIGGER trg_prevent_overpayment
BEFORE INSERT ON Payment
FOR EACH ROW
BEGIN
    DECLARE current_balance DECIMAL(10, 2);

    SELECT balance INTO current_balance
    FROM patient_balance
    WHERE PID = NEW.PID;

    IF NEW.amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Payment amount must be greater than zero.';
    ELSEIF NEW.amount > COALESCE(current_balance, 0) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Payment amount exceeds the patient''s current balance.';
    END IF;
END //

DELIMITER ;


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

