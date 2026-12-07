We are modeling a singular hospital environment.

Patients, physicians, and nurses are mutually exclusive (disjoint specialization of Person). Each is mapped to its own table so that only physicians can have fields of expertise, order instructions, and monitor patients, and only nurses can administer medications and execute instructions.

Not every patient is assigned a room. A NULL check-out means the patient is still in the room.

Each payable is exactly one of a room, medication, or instruction charge.

An account number may be reused on multiple invoices, as long as their issue dates differ, so an invoice is identified by (account_num, issue_date).

A nurse can give the same medication to the same patient multiple times, so the administration date is part of the Administer key.

A physician can monitor the same patient over multiple separate periods, so the start date is part of the Monitor key. A NULL end date means monitoring is still ongoing.

The number of nights is derived as check_out − check_in, so it is not stored.