# Task 6 – Demonstration of the Integrated Database

The objective of Task 6 is to demonstrate that data originating from all four independent source systems is accessible through the final integrated hospital database.

SQL queries were executed to analyze integrated patient and admission records, verify duplicate identifier resolution, evaluate referential integrity and chronological consistency, and re-execute the 20 original Phase 1 queries.

The final database was generated using `load_db.py` and validated using `validate_db.py`.

## 6.1 Integrated Patient and Admission Counts by Source and Continent

The integrated database combines records from four independent source systems. The `Source_ID_Mapping` and `Source_System` tables allow integrated records to be traced back to their original sources and continents.

### Results

| Source | Continent | Distinct patients | Patients with admissions | Admissions |
|---|---|---:|---:|---:|
| A | North America | 236 | 220 | 416 |
| B | Europe | 242 | 227 | 424 |
| C | Asia | 232 | 218 | 410 |
| D | Africa | 247 | 233 | 452 |
| **Total** | **All continents** | **933** | **874** | **1702** |

The final integrated database contains 933 distinct patients and 1702 admissions.

Of the 933 patients, 874 have at least one recorded admission, while 59 have no recorded admissions.

The sum of the individual source patient counts is 957 rather than 933 because some patients appear in multiple source systems. These patients are counted once within each associated source but only once in the integrated database.

This distinction demonstrates why source-level patient counts must not be interpreted as the total number of distinct integrated patients.

## 6.2 Admission Counts by Standardized Admission Type Across Continents

During data cleaning and integration, different source-specific admission type representations were standardized into three categories:

- Emergency
- Urgent
- Elective

The SQL query groups admissions by continent and standardized admission type. It also calculates the percentage represented by each admission type within its continent.

### Results

| Continent | Emergency | Urgent | Elective | Total |
|---|---:|---:|---:|---:|
| North America | 255 (61.3%) | 88 (21.2%) | 73 (17.5%) | 416 |
| Europe | 261 (61.6%) | 93 (21.9%) | 70 (16.5%) | 424 |
| Asia | 248 (60.5%) | 99 (24.1%) | 63 (15.4%) | 410 |
| Africa | 296 (65.5%) | 82 (18.1%) | 74 (16.4%) | 452 |
| **Total** | **1060** | **362** | **280** | **1702** |

Emergency admissions represent the largest admission category across all four continents, accounting for approximately 62.3% of all integrated admissions.

Africa has the highest proportion of emergency admissions at 65.5%, while Asia has the highest proportion of urgent admissions at 24.1%.

The total number of admissions across all standardized categories is consistent with the integrated admission count obtained in Section 6.1.

These results demonstrate that admission types originating from different source systems can be analyzed using a common standardized representation.

## 6.3 Most Frequently Assigned Primary ICD-9 Diagnoses by Continent

The query identifies the most frequently assigned primary ICD-9 diagnosis within each continent.

Only diagnosis records classified as `Primary` are included. Standardized ICD-9 codes are joined with the `ICD9_Code` reference table to retrieve their official titles.

The `RANK()` window function is used to preserve ties when multiple diagnoses have the same highest frequency.

### Results

| Continent | ICD-9 code | Official title | Times assigned |
|---|---|---|---:|
| Africa | 786.50 | Chest pain, unspecified | 17 |
| Asia | 415.19 | Other pulmonary embolism and infarction | 16 |
| Europe | 410.11 | Acute myocardial infarction of other anterior wall, initial episode of care | 15 |
| Europe | 410.71 | Subendocardial infarction, initial episode of care | 15 |
| North America | 428.0 | Congestive heart failure, unspecified | 15 |
| North America | 786.50 | Chest pain, unspecified | 15 |

Europe and North America each have two diagnoses tied for the highest frequency.

The results demonstrate that standardized ICD-9 codes can be used to retrieve and compare primary diagnoses across the four integrated source systems.

Since the datasets are synthetic, these frequencies should not be interpreted as actual epidemiological differences between continents.

## 6.4 Average Completed Admission Duration by Continent

Completed admissions are defined as admissions with one of the following statuses:

- Discharged
- Transferred
- Deceased

A valid discharge timestamp is also required to calculate the admission duration.

The duration is calculated in days using the difference between the admission and discharge timestamps through SQLite's `julianday()` function.

### Results

| Continent | Completed admissions | Average duration (days) | Minimum duration (days) | Maximum duration (days) |
|---|---:|---:|---:|---:|
| North America | 410 | 6.83 | 0.86 | 49.68 |
| Europe | 417 | 6.60 | 0.81 | 25.42 |
| Asia | 397 | 6.32 | 0.90 | 24.26 |
| Africa | 431 | 6.08 | 0.85 | 26.80 |
| **Total** | **1655** | — | — | — |

Of the 1702 integrated admissions, 1655 satisfy the completed admission criteria.

North America has the highest average completed admission duration at 6.83 days, while Africa has the lowest at 6.08 days.

The maximum recorded duration is approximately 49.68 days in North America. This result is consistent with the longest completed hospital stay identified in Phase 1 Query 14 when executed against the integrated database.

Although this duration is noticeably higher than the other continental maximums, it satisfies the implemented chronological consistency checks. Its underlying cause was not independently established during this analysis.

## 6.5 Evidence of Correct Duplicate Source Identifier Resolution

The four independent source systems use their own identifiers. Consequently, identical original identifiers do not necessarily represent the same entity.

The `Source_ID_Mapping` table maintains the relationship between original source identifiers and integrated global identifiers.

### 6.5.1 Original Patient Identifier Collisions

The following examples demonstrate how identical original patient identifiers from different sources are assigned distinct global identifiers.

| Source | Original patient ID | Global patient ID |
|---|---:|---:|
| A | 1 | 1 |
| B | 1 | 237 |
| C | 1 | 475 |
| D | 1 | 699 |
| A | 101 | 96 |
| B | 101 | 330 |
| C | 101 | 564 |
| D | 101 | 784 |

These examples demonstrate that patients are not automatically merged solely because they share the same original identifier.

The associated patient records were also examined to confirm that the sampled identifier collisions correspond to distinct patient identities.

### 6.5.2 Patient Deduplication Results

| Metric | Count |
|---|---:|
| Patient source ID mappings | 981 |
| Distinct integrated patients | 933 |
| Difference | 48 |
| Reduction relative to source mappings | 4.89% |

The 981 patient source mappings correspond to 933 distinct integrated patient entities.

The difference reflects the consolidation of redundant patient identifiers within and across source systems. It represents a reduction relative to the number of patient mappings, rather than a count of distinct duplicate individuals.

### 6.5.3 Patient Counts by Source

| Source | Continent | Source mappings | Distinct global patients | Difference |
|---|---|---:|---:|---:|
| A | North America | 242 | 236 | 6 |
| B | Europe | 248 | 242 | 6 |
| C | Asia | 238 | 232 | 6 |
| D | Africa | 253 | 247 | 6 |
| **Total** | **All sources** | **981** | **957** | **24** |

The sum of the distinct patient counts within individual sources is 957. However, the integrated database contains only 933 distinct patients because some patients appear in multiple source systems.

The difference of 48 between patient source mappings and distinct integrated patients consists of:

- 24 redundant mappings within individual sources.
- 24 additional overlapping patient identities across sources.

### 6.5.4 Cross-Source Patient Matches

The query identified 24 integrated patient identifiers associated with more than one source system.

| Source combination | Shared patient identities |
|---|---:|
| A and B | 4 |
| A and C | 4 |
| A and D | 4 |
| B and C | 4 |
| B and D | 4 |
| C and D | 4 |
| **Total** | **24** |

Each identified global patient ID is associated with exactly two source systems.

These results demonstrate that the integrated database supports patient identity consolidation across different source systems while retaining source-level traceability.

### 6.5.5 Sample Answer Key Verification

Three known cross-source patient matches were compared with the synthetic data answer key.

| Patient | First source ID | Second source ID | Global ID |
|---|---|---|---:|
| Harper Smith | A-12 | B-47 | 11 |
| Dylan Roy | A-13 | C-48 | 12 |
| Olivia Jackson | A-14 | D-49 | 13 |

All three sampled matches were correctly consolidated into their respective integrated patient records.

This provides independent sample evidence that the integration process correctly resolves known duplicate patient identities.

The verification represents a sample of the 24 identified cross-source matches rather than an exhaustive answer key verification.

### 6.5.6 Uncertain Patient Matches

Three uncertain patient matches were identified and recorded in the `Uncertain_Patient_Match` table.

| Match ID | Patient name | First global ID | Second global ID |
|---|---|---:|---:|
| 1 | Lena Rossi | 312 | 555 |
| 2 | Amelia Martin | 77 | 774 |
| 3 | Somchai Singh | 547 | 777 |

Each pair shares the same full name and date of birth but has different health insurance identifiers.

All six patient records remain separate in the integrated database.

This demonstrates that uncertain matches are preserved rather than automatically merged without sufficient evidence.

### 6.5.7 Duplicate Mapping Key Verification

The combination of `entity_name`, `source_code` and `original_source_id` was checked for duplicate mapping entries.

**Result: 0 duplicate mapping keys.**

Each original source identifier has an unambiguous mapping within its entity type and source system.

### 6.5.8 Source Mapping Referential Integrity

Source ID mappings were checked against their corresponding integrated entity tables.

| Entity | Orphaned mappings |
|---|---:|
| Patient | 0 |
| Admission | 0 |
| ClinicalNote | 0 |
| CriticalCareRecord | 0 |
| Diagnosis | 0 |
| DiagnosticExamination | 0 |
| DiagnosticOrder | 0 |
| DischargeRecord | 0 |
| GeneralWardRecord | 0 |
| Healthcare_Professional | 0 |
| ICD9_Code | 0 |
| RadiologyExamination | 0 |
| RadiologyReport | 0 |
| SurgicalProcedure | 0 |
| TriageAssessment | 0 |
| Unit | 0 |
| UnitStay | 0 |

All 17 entity mapping checks returned zero orphaned mappings.

The final results demonstrate that the tested source identifier mappings reference existing integrated entities.

## 6.6 Integrity Checks for Orphaned Records and Invalid Chronology

The integrated database was evaluated using foreign key verification and additional SQL queries designed to identify invalid chronological relationships and inconsistent admission statuses.

### 6.6.1 Integrity Check Results

| Integrity check | Initial violations | Final violations |
|---|---:|---:|
| Foreign key violations | 0 | 0 |
| Discharge occurring before or at admission | 0 | 0 |
| Unit exit occurring before or at entry | 0 | 0 |
| Surgical procedures outside admission period | 0 | 0 |
| Radiology examinations outside admission period | 0 | 0 |
| Diagnostic examinations outside admission period | 0 | 0 |
| Unit stays outside admission period | 2 | 0 |
| Completed admissions missing discharge time | 10 | 0 |
| Active admissions containing discharge time | 8 | 0 |

All nine final integrity checks returned zero violations.

### 6.6.2 Initially Identified Unit Stay Chronology Issues

During the initial validation, two unit stays were identified with entry timestamps occurring after the corresponding hospital discharge.

| Initial integrated unit stay ID | Unit entry | Admission discharge |
|---|---|---|
| 2053 | 2026-10-28 01:47:00 | 2026-10-22 23:54:00 |
| 2809 | 2026-10-21 10:54:00 | 2026-10-18 08:59:00 |

These inconsistencies were reported to the team member responsible for data cleaning.

Following the cleaning corrections and database regeneration, the unit stay chronology query returned zero violations.

### 6.6.3 Admission Status and Discharge Consistency

The initial integrated database contained:

- 10 completed admissions without a discharge timestamp.
- 8 active admissions with a discharge timestamp.

Following the final cleaning corrections, both checks returned zero violations.

These results demonstrate consistency between admission statuses and discharge timestamps according to the implemented validation rules.

### 6.6.4 Database Record Counts Before and After Corrections

| Table | Initial count | Intermediate count | Final count |
|---|---:|---:|---:|
| Patient | 933 | 933 | 933 |
| Admission | 1772 | 1772 | 1702 |
| UnitStay | 3584 | 3582 | 3441 |
| Source_ID_Mapping | 33410 | 33408 | 32245 |

The final database contains 70 fewer admissions, 143 fewer unit stays and 1165 fewer source ID mappings than the initial integrated database.

The number of distinct integrated patients remains unchanged.

These differences reflect the net changes introduced during the cleaning and integration corrections. The individual contribution of each cleaning operation was not isolated in this analysis.

### 6.6.5 Final Task 5 Validation Results

The updated database was regenerated and evaluated using `validate_db.py`.

| Validation check | Final result |
|---|---|
| Primary keys unique and not null | PASS |
| Foreign keys reference existing records | PASS |
| Every admission belongs to an existing patient | PASS |
| Every diagnosis has an existing admission | PASS |
| Every diagnosis has an existing ICD-9 code | PASS |
| Diagnosis patient matches admission patient | PASS |
| Diagnostic order patient matches admission patient | PASS |
| Discharge is after admission | PASS |
| Unit exit is after unit entry | PASS |
| Surgeries occur during admission | PASS |
| Radiology examinations occur during admission | PASS |
| Diagnostic examinations occur during admission | PASS |
| Unit stays occur during admission | PASS |
| Completed admissions have a primary diagnosis | PASS |
| Completed admissions have a discharge time | PASS |
| Admitted patients have no discharge time | PASS |
| Admitted patients have no discharge record | PASS |
| Deceased discharge condition matches admission status | PASS |
| Deceased admissions belong to deceased patients | PASS |
| Arrival condition uses a standard label | PASS |
| Radiology examination type uses a standard label | PASS |

**Total validation checks: 21**

**Passed: 21**

**Failed: 0**

All validation checks implemented in the final validator passed successfully.

## 6.7 Re-execution of the 20 Phase 1 Queries

All 20 original Phase 1 queries were executed against the final integrated database.

Where necessary, the queries were adapted to accommodate the integrated schema, standardized attribute values and global identifiers while preserving their original purpose.

### 6.7.1 Query Descriptions and Final Results

| Query | Description | Final rows |
|---|---|---:|
| Q1 | Emergency admissions with high-priority triage | 370 |
| Q2 | Patients admitted more than three times | 96 |
| Q3 | Discharged admissions without surgical procedures | 1090 |
| Q4 | Patients with surgery and radiology during the same admission | 219 |
| Q5 | ICU or CCU stays longer than seven days | 75 |
| Q6 | Number of admissions per patient | 933 |
| Q7 | Patients admitted through the Emergency Department with an ICU or CCU stay | 218 |
| Q8 | Most frequently assigned primary diagnosis among ICU or CCU admissions | 1 |
| Q9 | Average length of stay per critical care unit type | 4 |
| Q10 | Surgical procedures occurring before ICU or CCU entry | 34 |
| Q11 | Number of radiology examinations per patient | 933 |
| Q12 | Patients with recovery mentioned in a discharge summary | 534 |
| Q13 | Admissions with radiology examinations but no ICU or CCU stay | 804 |
| Q14 | Longest completed hospital stay | 1 |
| Q15 | Number of hospital unit transfers per patient | 933 |
| Q16 | Patients staying in multiple critical care unit types during the same admission | 74 |
| Q17 | Admissions with multiple distinct ICD-9 diagnoses | 1183 |
| Q18 | Latest clinical note for each patient with recorded notes | 874 |
| Q19 | Admissions associated with patient death | 80 |
| Q20 | Surgery and radiology examination occurring on the same day during the same admission | 163 |

All 20 queries executed successfully and returned nonempty results.

### 6.7.2 Query Adaptations

#### Q1–Q10

The first ten queries were adapted to support the integrated database through the following changes:

**Standardized attribute values**

Source-specific representations were standardized during data cleaning. The queries can therefore use common values such as `Emergency`, `High`, `Primary` and `Emergency Department`.

**Source and continent traceability**

Where applicable, the queries join `Source_ID_Mapping` and `Source_System` to retrieve the continent associated with an admission.

Queries Q8 and Q9 retain their original database-wide analytical scope rather than grouping results by continent.

**Patient identification**

Patient identifiers are used in grouping operations where appropriate instead of relying exclusively on full names.

Different integrated patients may have identical names. Grouping by patient identifier prevents these distinct individuals from being incorrectly treated as the same patient.

This is particularly relevant to Q4 and Q7, which originally used distinct patient names.

**Aggregation and tie handling**

Q8 uses `COUNT(DISTINCT diagnosis_id)` to prevent a diagnosis from being counted multiple times when its admission contains multiple qualifying unit stays.

The original `LIMIT 1` was replaced with ranking logic to preserve ties for the most frequently assigned diagnosis.

Q9 additionally reports the total number of unit stays and the number of completed unit stays to clarify which records contribute to the average duration.

#### Q11–Q20

**Q12 – Recovery in Discharge Summaries**

The patient identifier was added to the selected attributes to distinguish different integrated patients who may have identical full names.

The original case-insensitive keyword search was preserved.

**Q14 – Longest Completed Hospital Stay**

The query was modified to explicitly exclude admissions with an active admission status.

The final result is:

| Patient | Integrated admission ID | Length of stay |
|---|---:|---:|
| Samuel Thomas | 50 | 49.684 days |

The duration corresponds to approximately 49 days, 16 hours and 25 minutes.

The patient's integrated admission identifier changed from 51 to 50 after database regeneration, while the calculated duration remained unchanged.

**Q15 – Hospital Unit Transfers**

The original inner joins were replaced with left joins to include all integrated patients, including those without admissions or recorded unit transfers.

The transfer calculation continues to exclude the first unit placement within each admission.

The final query returns all 933 integrated patients.

**Other queries**

Queries Q11, Q13 and Q16–Q20 retained their original retrieval logic because the relevant integrated table structures remained compatible.

### 6.7.3 Additional Analytical Results

#### Q8 – Most Frequently Assigned Primary Diagnosis in ICU or CCU Admissions

| ICD-9 code | Official title | Times assigned |
|---|---|---:|
| 428.0 | Congestive heart failure, unspecified | 30 |

The most frequently assigned primary diagnosis remained unchanged following the final cleaning corrections.

#### Q9 – Average Length of Stay per Critical Care Unit Type

| Unit type | Total stays | Completed stays | Average duration (days) |
|---|---:|---:|---:|
| MICU | 156 | 155 | 5.55 |
| ICU | 229 | 227 | 5.48 |
| CCU | 116 | 116 | 5.26 |
| SICU | 64 | 62 | 3.91 |
| **Total** | **565** | **560** | — |

Five unit stays have no recorded exit timestamp and are excluded from the average duration calculation.

The MICU has the highest average completed stay duration at 5.55 days, while the SICU has the lowest at 3.91 days.

### 6.7.4 Comparison Before and After Final Cleaning Corrections

The queries were initially executed before the final data cleaning corrections and subsequently re-executed after the integrated database was regenerated.

| Query | Initial Phase 2 rows | Final Phase 2 rows | Difference |
|---|---:|---:|---:|
| Q1 | 388 | 370 | -18 |
| Q2 | 107 | 96 | -11 |
| Q3 | 1124 | 1090 | -34 |
| Q4 | 227 | 219 | -8 |
| Q5 | 80 | 75 | -5 |
| Q6 | 933 | 933 | 0 |
| Q7 | 227 | 218 | -9 |
| Q8 | 1 | 1 | 0 |
| Q9 | 4 | 4 | 0 |
| Q10 | 35 | 34 | -1 |
| Q11 | 933 | 933 | 0 |
| Q12 | 547 | 534 | -13 |
| Q13 | 831 | 804 | -27 |
| Q14 | 1 | 1 | 0 |
| Q15 | 933 | 933 | 0 |
| Q16 | 78 | 74 | -4 |
| Q17 | 1216 | 1183 | -33 |
| Q18 | 904 | 874 | -30 |
| Q19 | 90 | 80 | -10 |
| Q20 | 169 | 163 | -6 |

Thirteen queries returned fewer rows following the final cleaning corrections, while seven retained the same number of result rows.

Q6, Q11 and Q15 continued to return all 933 integrated patients because their queries preserve patients without associated admission or clinical activity records.

Q8, Q9 and Q14 retained their result row counts, although the underlying values returned by an analytical query may change without affecting the number of rows.

The reductions occurred alongside changes to the integrated admission and dependent clinical records. The specific contribution of each cleaning rule to individual query results was not independently measured.

### 6.7.5 Comparison of Original Phase 1 and Final Phase 2 Results

To verify the original Phase 1 results, the original database schema, data insertion script and query file were retrieved from the `organized` Git branch.

The original database was recreated in an independent in-memory SQLite database using:

- `code.sql`
- `info.sql`
- `queries.sql`

All 20 original queries were executed without modifying their SQL logic.

This verification was performed independently of the integrated Phase 2 database.

| Metric | Original Phase 1 | Final Phase 2 |
|---|---:|---:|
| Patients | 27 | 933 |
| Admissions | 49 | 1702 |

The following table compares the verified original Phase 1 results with the final integrated Phase 2 results.

| Query | Original Phase 1 rows | Final Phase 2 rows |
|---|---:|---:|
| Q1 | 13 | 370 |
| Q2 | 2 | 96 |
| Q3 | 35 | 1090 |
| Q4 | 10 | 219 |
| Q5 | 2 | 75 |
| Q6 | 27 | 933 |
| Q7 | 8 | 218 |
| Q8 | 1 | 1 |
| Q9 | 4 | 4 |
| Q10 | 1 | 34 |
| Q11 | 27 | 933 |
| Q12 | 15 | 534 |
| Q13 | 27 | 804 |
| Q14 | 2 | 1 |
| Q15 | 24 | 933 |
| Q16 | 3 | 74 |
| Q17 | 34 | 1183 |
| Q18 | 25 | 874 |
| Q19 | 2 | 80 |
| Q20 | 8 | 163 |

Most queries returned substantially more rows because the integrated Phase 2 database contains a considerably larger dataset originating from four independent source systems.

### 6.7.6 Explanation of Substantial Changes and Empty Results

The main observations from the comparison are as follows:

**Q1–Q5 and Q7**

The increased result counts are consistent with the larger integrated dataset containing more admissions, triage assessments, surgical procedures, radiology examinations and unit stays.

For Q4 and Q7, the use of patient identifiers also prevents different patients with identical names from being incorrectly grouped together.

**Q2**

The integrated database allows admission histories associated with confirmed duplicate patient identities to be consolidated. Consequently, admissions originating from different source systems can contribute to the same patient's total admission count.

**Q6 and Q11**

Both queries return all 933 integrated patients, including those without associated admissions or radiology examinations.

**Q8**

The query continues to return one most frequently assigned primary diagnosis. The diagnosis frequency and identity depend on the records contained in the database rather than the total number of patients alone.

**Q9**

The query continues to return four rows because the four critical care unit categories remain MICU, SICU, ICU and CCU.

**Q12**

The query distinguishes patients with identical names using their integrated patient identifiers while preserving the original case-insensitive search.

**Q14**

The original Phase 1 database returned two tied longest completed hospital stays, while the integrated database returned one longest completed stay.

This difference is expected because the query returns only the maximum duration and any records tied with that maximum.

**Q15**

The modified query returns all 933 integrated patients because left joins preserve patients without recorded unit transfers.

The original Phase 1 query returned only patients associated with recorded unit stays.

**Q16 and Q17**

The increased result counts are consistent with the larger number of integrated admissions, critical care unit stays and diagnosis records.

**Q18**

The query retrieves the latest clinical note for patients with recorded notes. Patients without clinical notes are excluded, and multiple notes sharing the latest timestamp may produce tied results.

**Q19**

The result count decreased from 90 to 80 following the final Phase 2 cleaning corrections.

The updated validator also confirmed consistency between deceased admission statuses, discharge conditions and patient life statuses.

**Q20**

The larger integrated dataset provides more qualifying combinations of surgical procedures and radiology examinations occurring on the same calendar day during the same admission.

The returned rows represent qualifying procedure and examination combinations rather than necessarily distinct patients.

No unexpected empty results were identified among the 20 Phase 1 queries.

The empty results obtained from duplicate mapping, orphan detection and chronology verification queries are expected and indicate that no violations of the tested conditions were detected.

The differences between Phase 1 and Phase 2 are primarily associated with the larger dataset and the documented query adaptations. The effects of individual cleaning operations cannot be isolated solely through this comparison.

## 6.8 Final Execution Summary

The SQL statements developed by both team members were consolidated into a single SQL file and executed against the final integrated database.

| SQL statement numbers | Section | Number of statements |
|---|---|---:|
| 1–4 | Task 6.1–6.4 | 4 |
| 5–29 | Task 6.5 | 25 |
| 30–38 | Task 6.6 | 9 |
| 39–48 | Phase 1 Q1–Q10 | 10 |
| 49–58 | Phase 1 Q11–Q20 | 10 |
| **Total** | **Complete Task 6** | **58** |

### Final Verification Results

| Verification | Final result |
|---|---:|
| SQL statements executed | 58 |
| SQL execution errors | 0 |
| Duplicate mapping keys | 0 |
| Orphaned entity mappings | 0 |
| Foreign key violations | 0 |
| Task 6.6 integrity violations | 0 |
| Task 5 validation checks passed | 21 |
| Task 5 validation checks failed | 0 |
| Original Phase 1 queries independently verified | 20 |
| Phase 1 queries executed against the integrated database | 20 |
| Unexpected empty Phase 1 query results | 0 |

All 58 SQL statements executed successfully. The consolidated execution returned the same row counts as the individual Task 6 executions.

The patient deduplication statistics and sampled cross-source matches remained unchanged after the final cleaning corrections.

All previously identified Task 6.6 integrity violations were resolved, and all checks in the updated Task 5 validator passed.

### Team Member Contributions

**Team Member 1 – [Insert name]**

- Sections 6.1–6.4: Integrated patient and admission counts, standardized admission type analysis, primary ICD-9 diagnosis analysis and completed admission duration analysis.
- Adaptation and execution of Phase 1 queries Q1–Q10.
- Documentation and analysis of the corresponding SQL results.

**Team Member 2 – [Insert name]**

- Section 6.5: Duplicate source identifier resolution, patient deduplication analysis, sample answer key verification, uncertain patient matches and source mapping integrity.
- Section 6.6: Foreign key verification, chronological consistency and admission status integrity checks.
- Identification and communication of integrity issues to the team member responsible for data cleaning.
- Adaptation and execution of Phase 1 queries Q11–Q20.
- Re-execution and verification of the 20 original Phase 1 queries.
- Consolidation and verification of the complete Task 6 SQL statements, execution results and documentation.

## 6.9 Conclusion

The final integrated hospital database successfully combines records originating from four independent source systems representing North America, Europe, Asia and Africa.

The database contains:

| Entity | Final count |
|---|---:|
| Distinct integrated patients | 933 |
| Admissions | 1702 |
| Unit stays | 3441 |
| Source ID mappings | 32245 |

The analytical queries demonstrate that standardized patient, admission and diagnosis information can be retrieved and compared across the four source systems.

The source mapping mechanism preserves distinct patient identities when original source identifiers overlap, consolidates confirmed duplicate identities and maintains separate records for uncertain patient matches.

The final integrity checks detected no orphaned mappings, foreign key violations or violations of the tested chronological and admission status conditions.

All 58 Task 6 SQL statements executed successfully, and all 21 Task 5 validation checks passed.

Furthermore, the successful re-execution of all 20 original Phase 1 queries demonstrates that the integrated database continues to support the original hospital information retrieval requirements while providing access to a larger and more diverse dataset.

Overall, the results demonstrate that the final integrated database satisfies the tested data accessibility, identifier resolution, referential integrity and chronological consistency requirements.

## Supporting Files

The following consolidated files contain the SQL implementation, complete execution results and documentation for Task 6:

- `task6_final_queries.sql`: Complete set of 58 SQL statements covering Sections 6.1–6.6 and Phase 1 queries Q1–Q20.
- `task6_final_output.txt`: Complete SQL execution results obtained from the final integrated database.
- `