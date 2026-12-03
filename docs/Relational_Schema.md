# People

**Person(PID, address, phoneNumber, name)**

Primary Key: {PID}

Foreign Key: {}

**Patient(PID)**

Primary Key: {PID}

Foreign Key: {PID references Person(PID), roomNum references Room(roomNum)}

**Employee(PID, certNumber, title)**

Primary Key: {PID}

Foreign Key: {}

**FieldOfExpertise(PID, field)**

Primary Key: {PID, field}

Foreign Key: {PID references Employee(PID)}


# Expenses


**Invoice(accountNum, PID, issueDate, endDate, startDate)**

Primary Key: {accountNum}

Foreign Key: {PID references Patient(PID)}

**Payable(payableID, accountNum, amount, description, date)**

Primary Key: {payableID}

Foreign Key: {accountNum references Invoice(accountNum)}

**Payment(paymentID, PID, date, amount)**

Primary Key: {paymentID, PID}

Foreign Key: {PID references Patient(PID)}

**HealthRecord(recordID, PID, description, diagnoseDate, status, detailsDisease)**

Primary Key:{recordID, PID}

Foreign Key:{PID referenceea Patient(PID)}

## Medical Treatment

**Medication(medID, payableID, type)**

Primary Key: {medID}

Foreign Key: {payableID references Payable(payableID)}

**Room(RoomNum, capacity, nightlyFee, payableID, PID)**

Primary Key: {RoomNum}

Foreign Key: {payableID references Payable(payableID), PID references Patient(PID)}

**Instruction(code, payableID, description, fee)**

Primary Key: {code}

Foreign Key: {payableID references Payable(payableID)}

## Actions

**Administer(medID, patientID, nurseID, amount, date)**

Primary Key: {medID, patientID, nurseID}

Foreign Key: {medID references Medication(medID), patientID references Patient(PID), nurseID references Employee(PID)}

**Execute(patientID, nurseID, instructionCode, status)**

Primary Key: {patientID, nurseID, instructionCode}

Foreign Key: {patientID references Patient(PID), nurseID references Employee(PID), instructionCode references Instruction(code)}

**Order(patientID, istructionCode, physicianID)**

Primary Key: {patientID, instructionCode, physicianID}

Foregin Key: {patientID references Patient(PID), instructionCode references Instruction(code), physicianID references Employee(PID)}

**Monitor(patientID, physicianID, start, end)**

Primary Key: {patientID, physicianID}

Foreign Key: {patientID references Patient(PID), physicianID references Employee(PID)}