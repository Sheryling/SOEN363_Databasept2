# ============================================================
#       TASK 5: VALIDATE DATA INTEGRITY
# ============================================================
# run after load_db.py
import sqlite3
import pandas as pd

con = sqlite3.connect("hospital.db")

print("\nTask 5: validation checks")

# primary keys must be unique and not null
primary_keys = {"Source_System": "source_code", "ICD9_Code": "icd9_code",
                "Healthcare_Professional": "staff_id", "Unit": "unit_id",
                "Patient": "patient_id", "Uncertain_Patient_Match": "match_id",
                "Admission": "admission_id", "TriageAssessment": "triage_id",
                "ClinicalNote": "note_id", "Diagnosis": "diagnosis_id",
                "SurgicalProcedure": "procedure_id", "DischargeRecord": "discharge_id",
                "DiagnosticOrder": "order_id", "RadiologyExamination": "exam_id",
                "RadiologyReport": "report_id", "DiagnosticExamination": "diag_exam_id",
                "UnitStay": "unit_stay_id", "CriticalCareRecord": "record_id",
                "GeneralWardRecord": "ward_record_id", "Source_ID_Mapping": "mapping_id"}

pk_problems = 0
for table, pk in primary_keys.items():
    df = pd.read_sql(f"SELECT {pk} FROM {table}", con)
    if df[pk].isna().any() or df[pk].duplicated().any():
        print("FAIL primary key:", table)
        pk_problems += 1
print("Primary keys unique and not null:", "PASS" if pk_problems == 0 else "FAIL")

# each check is a query that returns the rows breaking the rule (0 rows = pass)
checks = [
    ("Foreign keys reference existing records",
     "PRAGMA foreign_key_check"),

    ("Every admission belongs to an existing patient",
     """SELECT a.admission_id FROM Admission a
        LEFT JOIN Patient p ON a.patient_id = p.patient_id
        WHERE p.patient_id IS NULL"""),

    ("Every diagnosis has an existing admission",
     """SELECT d.diagnosis_id FROM Diagnosis d
        LEFT JOIN Admission a ON d.admission_id = a.admission_id
        WHERE a.admission_id IS NULL"""),

    ("Every diagnosis has an existing ICD-9 code",
     """SELECT d.diagnosis_id FROM Diagnosis d
        LEFT JOIN ICD9_Code i ON d.icd9_code = i.icd9_code
        WHERE i.icd9_code IS NULL"""),

    ("Diagnosis patient matches the admission's patient",
     """SELECT d.diagnosis_id FROM Diagnosis d
        JOIN Admission a ON d.admission_id = a.admission_id
        WHERE d.patient_id <> a.patient_id"""),

    ("Diagnostic order patient matches the admission's patient",
     """SELECT o.order_id FROM DiagnosticOrder o
        JOIN Admission a ON o.admission_id = a.admission_id
        WHERE o.patient_id <> a.patient_id"""),

    ("Discharge is after admission",
     """SELECT admission_id FROM Admission
        WHERE discharge_datetime <= admission_datetime"""),

    ("Unit exit is after unit entry",
     """SELECT unit_stay_id FROM UnitStay
        WHERE exit_datetime <= entry_datetime"""),

    ("Surgeries happen during the admission",
     """SELECT s.procedure_id FROM SurgicalProcedure s
        JOIN Admission a ON s.admission_id = a.admission_id
        WHERE s.procedure_datetime < a.admission_datetime
           OR s.procedure_datetime > a.discharge_datetime"""),

    ("Radiology exams happen during the admission",
     """SELECT r.exam_id FROM RadiologyExamination r
        JOIN Admission a ON r.admission_id = a.admission_id
        WHERE r.exam_datetime < a.admission_datetime
           OR r.exam_datetime > a.discharge_datetime"""),

    ("Diagnostic exams happen during the admission",
     """SELECT e.diag_exam_id FROM DiagnosticExamination e
        JOIN DiagnosticOrder o ON e.order_id = o.order_id
        JOIN Admission a ON o.admission_id = a.admission_id
        WHERE e.exam_datetime < a.admission_datetime
           OR e.exam_datetime > a.discharge_datetime"""),

    ("Unit stays happen during the admission",
     """SELECT s.unit_stay_id FROM UnitStay s
        JOIN Admission a ON s.admission_id = a.admission_id
        WHERE s.entry_datetime < a.admission_datetime
           OR s.entry_datetime > a.discharge_datetime
           OR s.exit_datetime > a.discharge_datetime"""),

    ("Completed admissions have a primary diagnosis",
     """SELECT a.admission_id FROM Admission a
        WHERE a.admission_status IN ('Discharged', 'Transferred', 'Deceased')
        AND NOT EXISTS (SELECT 1 FROM Diagnosis d
                        WHERE d.admission_id = a.admission_id
                        AND d.diagnosis_type = 'Primary')"""),

    ("Completed admissions have a discharge time",
     """SELECT admission_id FROM Admission
        WHERE admission_status IN ('Discharged', 'Transferred', 'Deceased')
        AND discharge_datetime IS NULL"""),

    ("Admitted patients have no discharge time",
     """SELECT admission_id FROM Admission
        WHERE admission_status = 'Admitted' AND discharge_datetime IS NOT NULL"""),

    ("Admitted patients have no discharge record",
     """SELECT a.admission_id FROM Admission a
        JOIN DischargeRecord r ON a.admission_id = r.admission_id
        WHERE a.admission_status = 'Admitted'"""),

    ("Discharge condition 'Deceased' matches admission status",
     """SELECT a.admission_id FROM Admission a
        JOIN DischargeRecord r ON a.admission_id = r.admission_id
        WHERE (r.condition_at_discharge = 'Deceased') <> (a.admission_status = 'Deceased')"""),

    ("Deceased admissions belong to deceased patients",
     """SELECT a.admission_id FROM Admission a
        JOIN Patient p ON a.patient_id = p.patient_id
        WHERE a.admission_status = 'Deceased' AND p.life_status <> 'Deceased'"""),

    ("condition_on_arrival uses a standard label",
     """SELECT admission_id FROM Admission
        WHERE condition_on_arrival NOT IN ('Critical', 'Serious', 'Fair', 'Stable')"""),

    ("Radiology exam_type uses a standard label",
     """SELECT exam_id FROM RadiologyExamination
        WHERE exam_type NOT IN ('CT', 'MRI', 'X-Ray', 'Ultrasound')"""),
]

failed = 0
for name, query in checks:
    result = pd.read_sql(query, con)
    if len(result) == 0:
        print(name, ": PASS")
    else:
        print(name, ": FAIL,", len(result), "rows")
        print(result.head(3))
        failed += 1

print("\nChecks failed:", failed)
con.close()