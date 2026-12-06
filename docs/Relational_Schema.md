# People

**Person(PID, address, phoneNumber, name)**

Primary Key: {PID}

Foreign Key: {}

**Patient(PID, roomNum, checkIn, checkOut)**

Primary Key: {PID}

Foreign Key: {PID references Person(PID), roomNum references Room(roomNum)}

**Employee(PID, certificationNumber, title)**

Primary Key: {PID}

Foreign Key: {PID references Person(PID)}

**FieldOfExpertise(PID, field)**

Primary Key: {PID, field}

Foreign Key: {PID references Employee(PID)}


# Expenses


**Invoice(accountNumber, PID, issueDate, endDate, startDate)**

Primary Key: {accountNumber, issueDate}

Foreign Key: {PID references Patient(PID)}

**Payable(payableID, accountNumber, issueDate, amount, description, date)**

Primary Key: {payableID}

Foreign Key: {(accountNumber, issueDate) references Invoice(accountNumber, issueDate)}

**Payment(paymentID, PID, date, amount)**

Primary Key: {paymentID, PID}

Foreign Key: {PID references Patient(PID)}

**HealthRecord(recordID, PID, description, diagnoseDate, status, detailsDisease)**

Primary Key: {recordID, PID}

Foreign Key: {PID references Patient(PID)}

## Medical Treatment

**Medication(medicationID, payableID, type)**

Primary Key: {medicationID}

Foreign Key: {payableID references Payable(payableID)}

**Room(roomNum, capacity, nightlyFee, payableID)**

Primary Key: {roomNum}

Foreign Key: {payableID references Payable(payableID)}

**Instruction(code, payableID, description, fee)**

Primary Key: {code}

Foreign Key: {payableID references Payable(payableID)}

## Actions

**Administer(medicationID, patientID, nurseID, amount, date)**

Primary Key: {medicationID, patientID, nurseID, date} -> Added date since a physician can administer same medicine multiple times a day

Foreign Key: {medicationID references Medication(medicationID), patientID references Patient(PID), nurseID references Employee(PID)}

**Execution(patientID, nurseID, instructionCode, status)**

Primary Key: {patientID, nurseID, instructionCode}

Foreign Key: {patientID references Patient(PID), nurseID references Employee(PID), instructionCode references Instruction(code)}

**Orders(patientID, instructionCode, physicianID)**

Primary Key: {patientID, instructionCode, physicianID}

Foreign Key: {patientID references Patient(PID), instructionCode references Instruction(code), physicianID references Employee(PID)}

**Monitor(patientID, physicianID, start, end)**

Primary Key: {patientID, physicianID}

Foreign Key: {patientID references Patient(PID), physicianID references Employee(PID)}