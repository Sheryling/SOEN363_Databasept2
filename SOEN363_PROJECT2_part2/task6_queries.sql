-- =====================================================================
--  SOEN 363 Phase 2 - Task 6: Integrated analysis queries
--  Part: 6.1-6.4 and Phase 1 Q1-Q10 (adapted to the integrated schema)
--  Database: hospital.db (built by load_db.py), SQLite 3.25+ (window functions)
--
--  How continent is found:
--    The integrated tables use new global IDs, so a row does not store which
--    source it came from. Source_ID_Mapping keeps one row per
--    (entity_name, source_code, original_source_id) -> global_id, and
--    Source_System maps source_code -> continent. So:
--      Admission.admission_id = CAST(Source_ID_Mapping.global_id AS INTEGER)
--      with entity_name = 'Admission'  ->  source_code  ->  continent
--    global_id is stored as TEXT, which is why we CAST it before comparing.
--    Every admission maps to exactly one source, so this join never
--    duplicates admission rows.
-- =====================================================================


-- =====================================================================
-- 6.1  Integrated patient and admission counts by source and continent
-- =====================================================================
/*
  For each source: distinct integrated patients that have a record there,
  patients with at least one admission there, and admissions.
  The TOTAL row counts distinct patients over the whole database, so it is not
  the sum of the rows above (a patient merged across two sources is counted
  once in each source but once in TOTAL).
*/
WITH adm_src AS (
    SELECT a.admission_id, a.patient_id, m.source_code
    FROM Admission a
    JOIN Source_ID_Mapping m
      ON m.entity_name = 'Admission'
     AND CAST(m.global_id AS INTEGER) = a.admission_id
),
pat_src AS (
    SELECT DISTINCT m.source_code, CAST(m.global_id AS INTEGER) AS patient_id
    FROM Source_ID_Mapping m
    WHERE m.entity_name = 'Patient'
)
SELECT s.source_code,
       s.continent,
       (SELECT COUNT(*) FROM pat_src ps WHERE ps.source_code = s.source_code)                   AS patients,
       (SELECT COUNT(DISTINCT x.patient_id) FROM adm_src x WHERE x.source_code = s.source_code) AS patients_with_admissions,
       (SELECT COUNT(*) FROM adm_src x WHERE x.source_code = s.source_code)                     AS admissions
FROM Source_System s
UNION ALL
SELECT 'TOTAL', 'All continents',
       (SELECT COUNT(*) FROM Patient),
       (SELECT COUNT(DISTINCT patient_id) FROM Admission),
       (SELECT COUNT(*) FROM Admission)
ORDER BY 1;   -- 'TOTAL' sorts after 'D'


-- =====================================================================
-- 6.2  Admission counts by standardized admission type across continents
-- =====================================================================
/*
  admission_type was mapped in Task 2 to one canonical set
  (Emergency / Urgent / Elective), e.g. B's 'Planned' and C's 'ELE' both became
  'Elective'. We group by continent and type, and also show each type's share
  of that continent's admissions so continents of different sizes can be compared.
*/
WITH adm_cont AS (
    SELECT a.admission_id, a.admission_type, s.continent
    FROM Admission a
    JOIN Source_ID_Mapping m
      ON m.entity_name = 'Admission'
     AND CAST(m.global_id AS INTEGER) = a.admission_id
    JOIN Source_System s ON s.source_code = m.source_code
)
SELECT continent,
       admission_type,
       COUNT(*) AS admissions,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY continent), 1) AS pct_of_continent
FROM adm_cont
GROUP BY continent, admission_type
ORDER BY continent, admissions DESC;


-- =====================================================================
-- 6.3  Most frequently assigned primary ICD-9 diagnoses by continent
-- =====================================================================
/*
  Only diagnosis_type = 'Primary' rows are counted. ICD-9 codes were unified in
  Task 3 to the dotted form (A's '0389' -> '038.9'), so the same disease is
  counted under one code in every continent. RANK() is used instead of LIMIT 1
  so that ties for first place are all shown.
*/
WITH prim AS (
    SELECT s.continent, d.icd9_code, i.official_title, COUNT(*) AS times_assigned
    FROM Diagnosis d
    JOIN ICD9_Code i ON i.icd9_code = d.icd9_code
    JOIN Source_ID_Mapping m
      ON m.entity_name = 'Admission'
     AND CAST(m.global_id AS INTEGER) = d.admission_id
    JOIN Source_System s ON s.source_code = m.source_code
    WHERE d.diagnosis_type = 'Primary'
    GROUP BY s.continent, d.icd9_code, i.official_title
),
ranked AS (
    SELECT prim.*,
           RANK() OVER (PARTITION BY continent ORDER BY times_assigned DESC) AS rnk
    FROM prim
)
SELECT continent, rnk, icd9_code, official_title, times_assigned
FROM ranked
WHERE rnk = 1
ORDER BY continent, icd9_code;


-- =====================================================================
-- 6.4  Average completed admission duration by continent
-- =====================================================================
/*
  "Completed" = the stay has ended: status Discharged, Transferred or Deceased
  (same definition as validate_db.py) AND a discharge time is recorded.
  Duration = julianday(discharge) - julianday(admission), in days.
  Admissions marked 'Discharged' without a discharge time cannot be measured,
  so they are excluded (and counted separately in the explanation).
*/
WITH adm_cont AS (
    SELECT a.*, s.continent
    FROM Admission a
    JOIN Source_ID_Mapping m
      ON m.entity_name = 'Admission'
     AND CAST(m.global_id AS INTEGER) = a.admission_id
    JOIN Source_System s ON s.source_code = m.source_code
)
SELECT continent,
       COUNT(*)                                                                  AS completed_admissions,
       ROUND(AVG(julianday(discharge_datetime) - julianday(admission_datetime)), 2) AS avg_days,
       ROUND(MIN(julianday(discharge_datetime) - julianday(admission_datetime)), 2) AS min_days,
       ROUND(MAX(julianday(discharge_datetime) - julianday(admission_datetime)), 2) AS max_days
FROM adm_cont
WHERE admission_status IN ('Discharged', 'Transferred', 'Deceased')
  AND discharge_datetime IS NOT NULL
GROUP BY continent
ORDER BY avg_days DESC;


-- =====================================================================
--  PHASE 1 QUERIES Q1-Q10, ADAPTED TO THE INTEGRATED DATABASE
-- =====================================================================
/*
  What changed compared with Phase 1 (applies to all ten):
    1. Canonical labels: Task 2 mapped every source's labels to the Phase 1
       values ('High', 'Emergency', 'Emergency Department', 'ICU', 'Primary', ...),
       so the WHERE filters are unchanged.
    2. Continent column: each query also shows the continent of the admission,
       found through Source_ID_Mapping, so a result can be traced to its source.
    3. Patients are identified by patient_id, not full_name: the integrated
       database has 933 patients but only 806 distinct names (different people
       with the same name across and within sources). DISTINCT full_name would
       silently merge different people, so DISTINCT / GROUP BY now use
       patient_id (and full_name is shown for readability).
    4. GROUP BY lists every non-aggregated column (standard SQL; Phase 1 relied
       on SQLite allowing bare columns).
  Datetimes are ISO strings 'YYYY-MM-DD HH:MM:SS', so string comparison and
  julianday() both work. All comparisons are within one admission, and one
  admission always comes from one source, so the different source time zones
  (A/B/C local time, D converted to UTC) never get mixed inside a comparison.
*/

-- Q1: Patients admitted as Emergency who received a High-priority triage
SELECT p.patient_id, p.full_name, a.admission_id, a.admission_datetime, s.continent
FROM Patient p
JOIN Admission a          ON a.patient_id = p.patient_id
JOIN TriageAssessment ta  ON ta.admission_id = a.admission_id
JOIN Source_ID_Mapping m  ON m.entity_name = 'Admission' AND CAST(m.global_id AS INTEGER) = a.admission_id
JOIN Source_System s      ON s.source_code = m.source_code
WHERE ta.priority_level = 'High'
  AND a.admission_type  = 'Emergency'
ORDER BY s.continent, a.admission_datetime;

-- Q2: Patients admitted more than 3 times (with the continents they were admitted in)
SELECT p.patient_id, p.full_name,
       COUNT(a.admission_id)                          AS total_admissions,
       GROUP_CONCAT(DISTINCT s.continent)             AS continents
FROM Patient p
JOIN Admission a          ON a.patient_id = p.patient_id
JOIN Source_ID_Mapping m  ON m.entity_name = 'Admission' AND CAST(m.global_id AS INTEGER) = a.admission_id
JOIN Source_System s      ON s.source_code = m.source_code
GROUP BY p.patient_id, p.full_name
HAVING COUNT(a.admission_id) > 3
ORDER BY total_admissions DESC, p.patient_id;

-- Q3: Discharged admissions with no surgical procedure
SELECT p.patient_id, p.full_name, a.admission_id, a.admission_datetime, a.discharge_datetime, s.continent
FROM Patient p
JOIN Admission a              ON a.patient_id = p.patient_id
LEFT JOIN SurgicalProcedure sp ON sp.admission_id = a.admission_id
JOIN Source_ID_Mapping m      ON m.entity_name = 'Admission' AND CAST(m.global_id AS INTEGER) = a.admission_id
JOIN Source_System s          ON s.source_code = m.source_code
WHERE sp.procedure_id IS NULL
  AND a.admission_status = 'Discharged'
ORDER BY s.continent, a.admission_datetime;

-- Q4: Patients who had both a surgical procedure and a radiology exam in the same admission
--     One row per patient (GROUP BY patient_id instead of DISTINCT full_name).
SELECT p.patient_id, p.full_name, GROUP_CONCAT(DISTINCT s.continent) AS continents
FROM Patient p
JOIN Admission a              ON a.patient_id = p.patient_id
JOIN RadiologyExamination re  ON re.admission_id = a.admission_id
JOIN SurgicalProcedure sp     ON sp.admission_id = a.admission_id
JOIN Source_ID_Mapping m      ON m.entity_name = 'Admission' AND CAST(m.global_id AS INTEGER) = a.admission_id
JOIN Source_System s          ON s.source_code = m.source_code
GROUP BY p.patient_id, p.full_name
ORDER BY continents, p.patient_id;

-- Q5: ICU or CCU stays longer than 7 days
SELECT p.patient_id, p.full_name, u.unit_type, us.entry_datetime, us.exit_datetime,
       ROUND(julianday(us.exit_datetime) - julianday(us.entry_datetime), 2) AS length_days,
       s.continent
FROM UnitStay us
JOIN Admission a          ON a.admission_id = us.admission_id
JOIN Patient p            ON p.patient_id = a.patient_id
JOIN Unit u               ON u.unit_id = us.unit_id
JOIN Source_ID_Mapping m  ON m.entity_name = 'Admission' AND CAST(m.global_id AS INTEGER) = a.admission_id
JOIN Source_System s      ON s.source_code = m.source_code
WHERE u.unit_type IN ('ICU', 'CCU')
  AND julianday(us.exit_datetime) - julianday(us.entry_datetime) > 7
ORDER BY length_days DESC;

-- Q6: Number of admissions per patient (patients with 0 admissions included)
--     LEFT JOINs keep patients with no admission; the mapping join is inside the
--     LEFT JOIN chain so those patients are not dropped.
SELECT p.patient_id, p.full_name,
       COUNT(a.admission_id)              AS num_admissions,
       GROUP_CONCAT(DISTINCT s.continent) AS continents
FROM Patient p
LEFT JOIN Admission a         ON a.patient_id = p.patient_id
LEFT JOIN Source_ID_Mapping m ON m.entity_name = 'Admission' AND CAST(m.global_id AS INTEGER) = a.admission_id
LEFT JOIN Source_System s     ON s.source_code = m.source_code
GROUP BY p.patient_id, p.full_name
ORDER BY num_admissions DESC, p.patient_id;

-- Q7: Patients who came in through the Emergency Department and stayed in ICU or CCU (same admission)
--     One row per patient (GROUP BY patient_id instead of DISTINCT full_name).
SELECT p.patient_id, p.full_name, GROUP_CONCAT(DISTINCT s.continent) AS continents
FROM Patient p
JOIN Admission a          ON a.patient_id = p.patient_id
JOIN UnitStay us          ON us.admission_id = a.admission_id
JOIN Unit u               ON u.unit_id = us.unit_id
JOIN Source_ID_Mapping m  ON m.entity_name = 'Admission' AND CAST(m.global_id AS INTEGER) = a.admission_id
JOIN Source_System s      ON s.source_code = m.source_code
WHERE a.admission_source = 'Emergency Department'
  AND u.unit_type IN ('ICU', 'CCU')
GROUP BY p.patient_id, p.full_name
ORDER BY continents, p.patient_id;

-- Q8: Most assigned primary diagnosis among admissions with an ICU or CCU stay
--     COUNT(DISTINCT diagnosis_id) because an admission with two ICU/CCU stays
--     would otherwise count the same diagnosis twice. RANK keeps ties.
WITH counts AS (
    SELECT i.icd9_code, i.official_title, COUNT(DISTINCT d.diagnosis_id) AS times_assigned
    FROM ICD9_Code i
    JOIN Diagnosis d   ON d.icd9_code = i.icd9_code
    JOIN UnitStay us   ON us.admission_id = d.admission_id
    JOIN Unit u        ON u.unit_id = us.unit_id
    WHERE d.diagnosis_type = 'Primary'
      AND u.unit_type IN ('ICU', 'CCU')
    GROUP BY i.icd9_code, i.official_title
)
SELECT icd9_code, official_title, times_assigned
FROM (SELECT counts.*, RANK() OVER (ORDER BY times_assigned DESC) AS rnk FROM counts)
WHERE rnk = 1;

-- Q9: Average length of stay per critical care unit type (MICU, SICU, ICU, CCU)
--     Open stays (exit_datetime NULL) give NULL and are ignored by AVG;
--     the stay counts are shown so this is visible.
SELECT u.unit_type,
       COUNT(*)                                                                   AS stays,
       COUNT(us.exit_datetime)                                                    AS closed_stays,
       ROUND(AVG(julianday(us.exit_datetime) - julianday(us.entry_datetime)), 2)  AS avg_length_days
FROM Unit u
JOIN UnitStay us ON us.unit_id = u.unit_id
WHERE u.unit_type IN ('MICU', 'SICU', 'ICU', 'CCU')
GROUP BY u.unit_type
ORDER BY avg_length_days DESC;

-- Q10: Patients who had a surgical procedure before entering the ICU or CCU (same admission)
SELECT p.patient_id, p.full_name, sp.procedure_datetime, u.unit_type, us.entry_datetime, s.continent
FROM Patient p
JOIN Admission a          ON a.patient_id = p.patient_id
JOIN SurgicalProcedure sp ON sp.admission_id = a.admission_id
JOIN UnitStay us          ON us.admission_id = a.admission_id
JOIN Unit u               ON u.unit_id = us.unit_id
JOIN Source_ID_Mapping m  ON m.entity_name = 'Admission' AND CAST(m.global_id AS INTEGER) = a.admission_id
JOIN Source_System s      ON s.source_code = m.source_code
WHERE u.unit_type IN ('ICU', 'CCU')
  AND sp.procedure_datetime < us.entry_datetime
ORDER BY s.continent, sp.procedure_datetime;
