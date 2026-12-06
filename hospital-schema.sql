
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








