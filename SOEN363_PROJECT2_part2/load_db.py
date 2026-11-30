# ============================================================
#       TASK 4: IMPORT INTO THE SQL DATABASE
# ============================================================
import os
import sqlite3
import pandas as pd
import PHASE2  # runs tasks 1-3

# delete the old database so rerunning doesn't duplicate rows
if os.path.exists("hospital.db"):
    os.remove("hospital.db")

con = sqlite3.connect("hospital.db")
con.execute("PRAGMA foreign_keys = ON")  # fk checks are off by default in sqlite

# create the tables from the schema
schema = open("integrated_schema.sql").read()
con.executescript(schema)

# parents before children so foreign keys work
tables = ["Source_System", "ICD9_Code", "Healthcare_Professional", "Unit", "Patient",
          "Uncertain_Patient_Match", "Admission", "TriageAssessment", "ClinicalNote",
          "Diagnosis", "SurgicalProcedure", "DischargeRecord", "DiagnosticOrder",
          "RadiologyExamination", "DiagnosticExamination", "RadiologyReport",
          "UnitStay", "GeneralWardRecord", "CriticalCareRecord", "Source_ID_Mapping"]

print("\nTask 4: loading tables")
try:
    for table in tables:
        df = PHASE2.integrated_tables[table]
        df.to_sql(table, con, if_exists="append", index=False)
        print(table, ":", len(df), "rows")
except Exception as e:
    # to_sql saves each table right away, so delete the half-loaded db
    print("Error while loading:", e)
    con.close()
    os.remove("hospital.db")
    raise

# check that no foreign key points to a missing row
broken = pd.read_sql("PRAGMA foreign_key_check", con)
print("Foreign key violations:", len(broken))

con.close()