

-- TASK 6.5 - Duplicate Source Identifiers
--_________________________________________

-- 6.5.1 Original patient ID collisions

SELECT source_code, original_source_id, global_id
FROM Source_ID_Mapping
WHERE entity_name = 'Patient'
AND original_source_id IN ('1', '101')
ORDER BY original_source_id, source_code;


-- 6.5.2 Patient deduplication counts

SELECT COUNT(*) AS source_mappings,
       COUNT(DISTINCT global_id) AS integrated_patients
FROM Source_ID_Mapping
WHERE entity_name = 'Patient';


-- 6.5.3 Patient counts by source

SELECT source_code,
       COUNT(*) AS source_mappings,
       COUNT(DISTINCT global_id) AS distinct_patients
FROM Source_ID_Mapping
WHERE entity_name = 'Patient'
GROUP BY source_code;


-- 6.5.4 Cross-source patient matches

SELECT global_id,
       COUNT(DISTINCT source_code) AS number_of_sources,
       GROUP_CONCAT(DISTINCT source_code) AS sources
FROM Source_ID_Mapping
WHERE entity_name = 'Patient'
GROUP BY global_id
HAVING COUNT(DISTINCT source_code) > 1;


-- 6.5.5 Sample answer key verification

SELECT m.source_code, m.original_source_id,
       m.global_id, p.full_name, p.date_of_birth
FROM Source_ID_Mapping m
JOIN Patient p ON m.global_id = p.patient_id
WHERE m.entity_name = 'Patient'
AND m.global_id IN ('11', '12', '13')
ORDER BY m.global_id, m.source_code;


-- 6.5.6 Uncertain patient matches

SELECT *
FROM Uncertain_Patient_Match;

SELECT patient_id, full_name, date_of_birth,
       health_insurance_num
FROM Patient
WHERE patient_id IN (312, 555, 77, 774, 547, 777);


-- 6.5.7 Duplicate mapping keys

SELECT entity_name, source_code,
       original_source_id, COUNT(*) AS occurrences
FROM Source_ID_Mapping
GROUP BY entity_name, source_code, original_source_id
HAVING COUNT(*) > 1;


-- 6.5.8 Source ID mapping integrity

-- Patient

SELECT m.*
FROM Source_ID_Mapping m
LEFT JOIN Patient p ON m.global_id = p.patient_id
WHERE m.entity_name = 'Patient'
AND p.patient_id IS NULL;


-- Admission

SELECT m.*
FROM Source_ID_Mapping m
LEFT JOIN Admission a ON m.global_id = a.admission_id
WHERE m.entity_name = 'Admission'
AND a.admission_id IS NULL;


-- ClinicalNote

SELECT m.*
FROM Source_ID_Mapping m
LEFT JOIN ClinicalNote c ON m.global_id = c.note_id
WHERE m.entity_name = 'ClinicalNote'
AND c.note_id IS NULL;


-- CriticalCareRecord

SELECT m.*
FROM Source_ID_Mapping m
LEFT JOIN CriticalCareRecord c ON m.global_id = c.record_id
WHERE m.entity_name = 'CriticalCareRecord'
AND c.record_id IS NULL;


-- Diagnosis

SELECT m.*
FROM Source_ID_Mapping m
LEFT JOIN Diagnosis d ON m.global_id = d.diagnosis_id
WHERE m.entity_name = 'Diagnosis'
AND d.diagnosis_id IS NULL;


-- DiagnosticExamination

SELECT m.*
FROM Source_ID_Mapping m
LEFT JOIN DiagnosticExamination d
    ON m.global_id = d.diag_exam_id
WHERE m.entity_name = 'DiagnosticExamination'
AND d.diag_exam_id IS NULL;


-- DiagnosticOrder

SELECT m.*
FROM Source_ID_Mapping m
LEFT JOIN DiagnosticOrder d ON m.global_id = d.order_id
WHERE m.entity_name = 'DiagnosticOrder'
AND d.order_id IS NULL;


-- DischargeRecord

SELECT m.*
FROM Source_ID_Mapping m
LEFT JOIN DischargeRecord d ON m.global_id = d.discharge_id
WHERE m.entity_name = 'DischargeRecord'
AND d.discharge_id IS NULL;


-- GeneralWardRecord

SELECT m.*
FROM Source_ID_Mapping m
LEFT JOIN GeneralWardRecord g ON m.global_id = g.ward_record_id
WHERE m.entity_name = 'GeneralWardRecord'
AND g.ward_record_id IS NULL;


-- Healthcare_Professional

SELECT m.*
FROM Source_ID_Mapping m
LEFT JOIN Healthcare_Professional h
    ON m.global_id = h.staff_id
WHERE m.entity_name = 'Healthcare_Professional'
AND h.staff_id IS NULL;


-- ICD9_Code

SELECT m.*
FROM Source_ID_Mapping m
LEFT JOIN ICD9_Code i ON m.global_id = i.icd9_code
WHERE m.entity_name = 'ICD9_Code'
AND i.icd9_code IS NULL;


-- RadiologyExamination

SELECT m.*
FROM Source_ID_Mapping m
LEFT JOIN RadiologyExamination r ON m.global_id = r.exam_id
WHERE m.entity_name = 'RadiologyExamination'
AND r.exam_id IS NULL;


-- RadiologyReport

SELECT m.*
FROM Source_ID_Mapping m
LEFT JOIN RadiologyReport r ON m.global_id = r.report_id
WHERE m.entity_name = 'RadiologyReport'
AND r.report_id IS NULL;


-- SurgicalProcedure

SELECT m.*
FROM Source_ID_Mapping m
LEFT JOIN SurgicalProcedure s ON m.global_id = s.procedure_id
WHERE m.entity_name = 'SurgicalProcedure'
AND s.procedure_id IS NULL;


-- TriageAssessment

SELECT m.*
FROM Source_ID_Mapping m
LEFT JOIN TriageAssessment t ON m.global_id = t.triage_id
WHERE m.entity_name = 'TriageAssessment'
AND t.triage_id IS NULL;


-- Unit

SELECT m.*
FROM Source_ID_Mapping m
LEFT JOIN Unit u ON m.global_id = u.unit_id
WHERE m.entity_name = 'Unit'
AND u.unit_id IS NULL;


-- UnitStay

SELECT m.*
FROM Source_ID_Mapping m
LEFT JOIN UnitStay u ON m.global_id = u.unit_stay_id
WHERE m.entity_name = 'UnitStay'
AND u.unit_stay_id IS NULL;


-- TASK 6.6 - Integrity and Chronology Checks
--_________________________________________

-- 6.6.1 Foreign key violations

PRAGMA foreign_key_check;


-- 6.6.2 Invalid admission and discharge chronology

SELECT admission_id, admission_datetime, discharge_datetime
FROM Admission
WHERE discharge_datetime IS NOT NULL
AND discharge_datetime <= admission_datetime;


-- 6.6.3 Invalid unit entry and exit chronology

SELECT unit_stay_id, entry_datetime, exit_datetime
FROM UnitStay
WHERE exit_datetime IS NOT NULL
AND exit_datetime <= entry_datetime;


-- 6.6.4 Surgical procedures outside admission period

SELECT sp.procedure_id, sp.procedure_datetime,
       a.admission_datetime, a.discharge_datetime
FROM SurgicalProcedure sp
JOIN Admission a ON sp.admission_id = a.admission_id
WHERE sp.procedure_datetime < a.admission_datetime
OR (a.discharge_datetime IS NOT NULL
    AND sp.procedure_datetime > a.discharge_datetime);


-- 6.6.5 Radiology examinations outside admission period

SELECT r.exam_id, r.exam_datetime,
       a.admission_datetime, a.discharge_datetime
FROM RadiologyExamination r
JOIN Admission a ON r.admission_id = a.admission_id
WHERE r.exam_datetime < a.admission_datetime
OR (a.discharge_datetime IS NOT NULL
    AND r.exam_datetime > a.discharge_datetime);


-- 6.6.6 Diagnostic examinations outside admission period

SELECT d.diag_exam_id, d.exam_datetime,
       a.admission_datetime, a.discharge_datetime
FROM DiagnosticExamination d
JOIN DiagnosticOrder o ON d.order_id = o.order_id
JOIN Admission a ON o.admission_id = a.admission_id
WHERE d.exam_datetime < a.admission_datetime
OR (a.discharge_datetime IS NOT NULL
    AND d.exam_datetime > a.discharge_datetime);


-- 6.6.7 Unit stays outside admission period

SELECT us.unit_stay_id, us.entry_datetime,
       us.exit_datetime, a.admission_datetime,
       a.discharge_datetime
FROM UnitStay us
JOIN Admission a ON us.admission_id = a.admission_id
WHERE us.entry_datetime < a.admission_datetime
OR (a.discharge_datetime IS NOT NULL
    AND us.entry_datetime > a.discharge_datetime)
OR (a.discharge_datetime IS NOT NULL
    AND us.exit_datetime > a.discharge_datetime);


-- 6.6.8 Completed admissions without discharge time

SELECT admission_id, admission_status, discharge_datetime
FROM Admission
WHERE admission_status IN ('Discharged', 'Transferred', 'Deceased')
AND discharge_datetime IS NULL;


-- 6.6.9 Active admissions with discharge time

SELECT admission_id, admission_status, discharge_datetime
FROM Admission
WHERE admission_status = 'Admitted'
AND discharge_datetime IS NOT NULL;


-- PHASE 1 - Queries 11 to 20
--_________________________________________

-- Q11 - Radiology examination counts

SELECT p.full_name,
       COUNT(r.exam_id) AS num_radiology_exams
FROM Patient p
LEFT JOIN Admission a ON p.patient_id = a.patient_id
LEFT JOIN RadiologyExamination r
    ON a.admission_id = r.admission_id
GROUP BY p.patient_id, p.full_name
ORDER BY num_radiology_exams DESC;


-- Q12 - Recovery in discharge summaries
-- Modified to distinguish patients with identical names.

SELECT DISTINCT p.patient_id, p.full_name
FROM Patient p
JOIN Admission a ON p.patient_id = a.patient_id
JOIN ClinicalNote c ON a.admission_id = c.admission_id
WHERE c.note_type = 'Discharge Summary'
AND LOWER(c.note_text) LIKE '%recovery%';


-- Q13 - Radiology without ICU or CCU stays

SELECT a.admission_id
FROM Admission a
WHERE EXISTS (
    SELECT 1
    FROM RadiologyExamination r
    WHERE r.admission_id = a.admission_id
)
AND NOT EXISTS (
    SELECT 1
    FROM UnitStay us
    JOIN Unit u ON us.unit_id = u.unit_id
    WHERE us.admission_id = a.admission_id
    AND u.unit_type IN ('CCU', 'ICU')
);


-- Q14 - Longest completed hospital stay
-- Modified to exclude active admissions.

SELECT p.full_name, a.admission_id,
       julianday(a.discharge_datetime)
       - julianday(a.admission_datetime) AS length_of_stay
FROM Patient p
JOIN Admission a ON p.patient_id = a.patient_id
WHERE a.discharge_datetime IS NOT NULL
AND a.admission_status <> 'Admitted'
AND julianday(a.discharge_datetime)
    - julianday(a.admission_datetime) = (
        SELECT MAX(
            julianday(a2.discharge_datetime)
            - julianday(a2.admission_datetime)
        )
        FROM Admission a2
        WHERE a2.discharge_datetime IS NOT NULL
        AND a2.admission_status <> 'Admitted'
    );


-- Q15 - Hospital unit transfers
-- Modified to include patients with zero transfers.

SELECT p.patient_id,
       COUNT(us.unit_stay_id)
       - COUNT(DISTINCT us.admission_id) AS transfers
FROM Patient p
LEFT JOIN Admission a ON p.patient_id = a.patient_id
LEFT JOIN UnitStay us ON us.admission_id = a.admission_id
GROUP BY p.patient_id;


-- Q16 - Multiple critical care unit types

SELECT DISTINCT a.patient_id
FROM Admission a
INNER JOIN UnitStay us ON us.admission_id = a.admission_id
INNER JOIN Unit u ON u.unit_id = us.unit_id
WHERE u.unit_type IN ('ICU', 'CCU', 'MICU', 'SICU')
GROUP BY a.admission_id
HAVING COUNT(DISTINCT u.unit_type) > 1;


-- Q17 - Multiple distinct ICD-9 diagnoses

SELECT p.full_name, a.admission_id,
       COUNT(DISTINCT d.icd9_code) AS num_icd9_codes
FROM Admission a
INNER JOIN Patient p ON p.patient_id = a.patient_id
INNER JOIN Diagnosis d ON d.admission_id = a.admission_id
GROUP BY p.full_name, a.admission_id
HAVING COUNT(DISTINCT d.icd9_code) > 1;


-- Q18 - Latest clinical note

SELECT p.full_name, cn.note_type,
       cn.note_datetime, cn.note_text
FROM ClinicalNote cn
INNER JOIN Admission a ON a.admission_id = cn.admission_id
INNER JOIN Patient p ON p.patient_id = a.patient_id
WHERE cn.note_datetime = (
    SELECT MAX(cn2.note_datetime)
    FROM ClinicalNote cn2
    INNER JOIN Admission a2
        ON a2.admission_id = cn2.admission_id
    WHERE a2.patient_id = a.patient_id
);


-- Q19 - Death during hospitalization

SELECT p.full_name, a.admission_datetime,
       p.date_of_death, d.icd9_code, i.official_title
FROM Admission a
INNER JOIN Patient p ON p.patient_id = a.patient_id
LEFT JOIN DischargeRecord dr
    ON dr.admission_id = a.admission_id
LEFT JOIN Diagnosis d
    ON d.admission_id = a.admission_id
    AND d.diagnosis_type = 'Primary'
LEFT JOIN ICD9_Code i ON i.icd9_code = d.icd9_code
WHERE (a.admission_status = 'Deceased'
    OR dr.condition_at_discharge = 'Deceased');


-- Q20 - Surgery and radiology on the same day

SELECT p.full_name, a.admission_id,
       sp.procedure_type, re.exam_type,
       DATE(sp.procedure_datetime) AS common_date
FROM Admission a
INNER JOIN Patient p ON p.patient_id = a.patient_id
INNER JOIN SurgicalProcedure sp
    ON sp.admission_id = a.admission_id
INNER JOIN RadiologyExamination re
    ON re.admission_id = a.admission_id
WHERE DATE(sp.procedure_datetime) = DATE(re.exam_datetime);
