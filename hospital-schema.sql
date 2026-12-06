
DROP DATABASE IF EXISTS hospital;
CREATE DATABASE hospital;
USE hospital;

-- ============ PEOPLE ===============================

-- Person Entity
CREATE TABLE IF NOT EXISTS Person(
	PID VARCHAR(20) PRIMARY KEY,
    name VARCHAR(20),
    address VARCHAR(50),
    phone_number VARCHAR(15)
)ENGINE = innoDB;

-- Patient Entity
CREATE TABLE IF NOT EXISTS Patient(
	PID VARCHAR(20) PRIMARY KEY,
    room_num VARCHAR(5),
    check_in DATETIME,
    check_out DATETIME,
    
    FOREIGN KEY (PID) REFERENCES Person(PID),
    FOREIGN KEY (room_num) REFERENCES Room(room_num)
)ENGINE = innoDB;

-- Employee Entity
CREATE TABLE IF NOT EXISTS Employee(
	PID VARCHAR(20) PRIMARY KEY,
    certification_num VARCHAR(20),
    title VARCHAR(30),
    
    FOREIGN KEY (PID) REFERENCES Person(PID)
)ENGINE = innoDB;

-- Field of Expertise Entity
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
-- Make have to include issue date to this table since account_num is not unique inside
-- Invoice. 
CREATE TABLE IF NOT EXISTS Payable(
	payable_id VARCHAR(20) PRIMARY KEY,
    account_num VARCHAR(20),
    amount DECIMAL(10, 2),
    description VARCHAR(100),
    date DATE,
    
    FOREIGN KEY (account_num) REFERENCES Invoice(account_num)
)ENGINE = innoDB;

-- Payment Entity
CREATE TABLE IF NOT EXISTS Payment(
	payment_id VARCHAR(20),
    PID VARCHAR(20),
    date DATE,
    amount DECIMAL(10, 2),
    
    PRIMARY KEY(payment_id, PID),
    FOREIGN KEY (PID) REFERENCES Patient(PID)
)ENGINE = innoDB;

-- Health Record Entity
CREATE TABLE IF NOT EXISTS HealthRecord(
	record_id VARCHAR(20),
    PID VARCHAR(20),
    description VARCHAR(100),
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
    payable_id VARCHAR(20),
        
    FOREIGN KEY (payable_id) REFERENCES Payable(payable_id)
)ENGINE = innoDB;

-- Instructions Entity
CREATE TABLE IF NOT EXISTS Instruction(
	code VARCHAR(20) PRIMARY KEY,
    payable_id VARCHAR(20),
    description VARCHAR(100),
    fee DECIMAL(10, 2),
    
    FOREIGN KEY (payable_id) REFERENCES Payable(payable_id)
)ENGINE = innoDB;


-- ============ ACTIONS ===============================

-- Administer Entity
    -- MODIFIED : primary key, a nurse can given the same patient 
    --            the same medication. added Date to primary key
    --              Considering adding DATETIME to make more unique
    --              since two administrations could happen in one day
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

-- Execute Entity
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


-- Orders
CREATE TABLE IF NOT EXISTS Orders(
    patient_id VARCHAR(20),
    instruction_code VARCHAR(20),
    physician_id VARCHAR(20),
    
    
    PRIMARY KEY(patient_id, instruction_code, physician_id),
    
    FOREIGN KEY (patient_id) REFERENCES Patient(PID),
    FOREIGN KEY (physician_id) REFERENCES Employee(PID),
    FOREIGN KEY (instruction_code) REFERENCES Instruction(code)
)ENGINE = innoDB;

-- Monitor Entity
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












