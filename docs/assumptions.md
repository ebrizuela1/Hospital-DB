We are modeling a singular hospital environment.

Patients, physicians, and nurses are mutually exclusive (disjoint specialization of Person). Each is mapped to its own table so that only physicians can have fields of expertise, order instructions, and monitor patients, and only nurses can administer medications and execute instructions.

A patient can be hospitalized more than once and can be transferred between rooms, so each room assignment is recorded as a separate Stay with its own check-in and check-out. A NULL check-out means the patient is still in that room.

each Stay, each Administer dose, and each executed instruction produces its own Payable.

A stay's room charge is posted when the patient checks out, and an instruction's fee is posted when its execution is completed. Until then, the payable_id of the stay or execution is NULL. Every medication dose is billed when it is given.

An account number may be reused on multiple invoices, as long as their issue dates differ, so an invoice is identified by (account_num, issue_date).

A nurse can give the same medication to the same patient multiple times, so the administration date is part of the Administer key.

A physician can monitor the same patient over multiple separate periods, so the start date is part of the Monitor key. A NULL end date means monitoring is still ongoing.

The number of nights is derived as check_out − check_in, so it is not stored.