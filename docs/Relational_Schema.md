# People

**Person(PID, name, address, phone_number)**

Primary Key: {PID}

Foreign Key: {}

**Patient(PID, room_num, check_in, check_out)**

Primary Key: {PID}

Foreign Key: {PID references Person(PID), room_num references Room(room_num)}

**Physician(PID, certification_num)**

Primary Key: {PID}

Foreign Key: {PID references Person(PID)}

**Nurse(PID, certification_num)**

Primary Key: {PID}

Foreign Key: {PID references Person(PID)}

**FieldOfExpertise(PID, field)**

Primary Key: {PID, field}

Foreign Key: {PID references Physician(PID)}


# Catalog

**Room(room_num, capacity, nightly_fee)**

Primary Key: {room_num}

Foreign Key: {}

**Medication(medication_id, type)**

Primary Key: {medication_id}

Foreign Key: {}

**Instruction(code, description, fee)**

Primary Key: {code}

Foreign Key: {}


# Billing

**Invoice(account_num, PID, issue_date, start_date, end_date)**

Primary Key: {account_num, issue_date}

Foreign Key: {PID references Patient(PID)}

**Payable(payable_id, account_num, issue_date, amount, description, date)**

Primary Key: {payable_id}

Foreign Key: {(account_num, issue_date) references Invoice(account_num, issue_date)}

**RoomCharge(payable_id, room_num)**

Primary Key: {payable_id}

Foreign Key: {payable_id references Payable(payable_id), room_num references Room(room_num)}

**MedCharge(payable_id, medication_id)**

Primary Key: {payable_id}

Foreign Key: {payable_id references Payable(payable_id), medication_id references Medication(medication_id)}

**InstructionCharge(payable_id, instruction_code)**

Primary Key: {payable_id}

Foreign Key: {payable_id references Payable(payable_id), instruction_code references Instruction(code)}

**Payment(payment_id, PID, date, amount)**

Primary Key: {payment_id, PID}

Foreign Key: {PID references Patient(PID)}

**HealthRecord(record_id, PID, description, diagnose_date, status, details_disease)**

Primary Key: {record_id, PID}

Foreign Key: {PID references Patient(PID)}


# Actions

**Administer(medication_id, patient_id, nurse_id, amount, date)**

Primary Key: {medication_id, patient_id, nurse_id, date} -> date added since a nurse can administer the same medication to the same patient multiple times a day

Foreign Key: {medication_id references Medication(medication_id), patient_id references Patient(PID), nurse_id references Nurse(PID)}

**Execution(patient_id, nurse_id, instruction_code, status)**

Primary Key: {patient_id, nurse_id, instruction_code}

Foreign Key: {patient_id references Patient(PID), nurse_id references Nurse(PID), instruction_code references Instruction(code)}

**Orders(patient_id, instruction_code, physician_id)**

Primary Key: {patient_id, instruction_code, physician_id}

Foreign Key: {patient_id references Patient(PID), instruction_code references Instruction(code), physician_id references Physician(PID)}

**Monitor(patient_id, physician_id, start, end)**

Primary Key: {patient_id, physician_id, start} -> start added since a physician can have multiple monitoring cycles for the same patient

Foreign Key: {patient_id references Patient(PID), physician_id references Physician(PID)}
