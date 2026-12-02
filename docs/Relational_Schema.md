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

