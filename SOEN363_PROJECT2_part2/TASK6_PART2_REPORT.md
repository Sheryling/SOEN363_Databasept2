# Task 6 - Demonstration of the Integrated Database

## Part 2 - Duplicate Identifier Resolution, Integrity Checks and Phase 1 Queries 11-20

## 6.5 Evidence of Correct Duplicate Source Identifier Resolution

The integrated database combines hospital records from four independent source systems:

- Source A: North America
- Source B: Europe
- Source C: Asia
- Source D: Africa

Since the source systems use independent identifiers, identical original identifiers do not necessarily represent the same entity. The `Source_ID_Mapping` table maintains the relationship between original source identifiers and integrated global identifiers.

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

### 6.5.2 Patient Deduplication Results

| Metric | Count |
|---|---:|
| Patient source ID mappings | 981 |
| Distinct integrated patients | 933 |
| Difference | 48 |
| Reduction relative to source mappings | 4.89% |

The 981 patient source mappings correspond to 933 distinct integrated patient entities. The difference reflects the consolidation of redundant patient identifiers within and across source systems.

### 6.5.3 Patient Counts by Source

| Source | Continent | Source mappings | Distinct global patients | Difference |
|---|---|---:|---:|---:|
| A | North America | 242 | 236 | 6 |
| B | Europe | 248 | 242 | 6 |
| C | Asia | 238 | 232 | 6 |
| D | Africa | 253 | 247 | 6 |
| Total | All sources | 981 | 957 | 24 |

The sum of the distinct patient counts within individual sources is 957. However, the integrated database contains only 933 distinct patients because some patients appear in multiple source systems.

The difference of 48 between source mappings and integrated patients consists of:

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
| Total | 24 |

Each identified global patient ID is associated with exactly two source systems.

### 6.5.5 Sample Answer Key Verification

Three known cross-source patient matches were compared with the synthetic data answer key.

| Patient | First source ID | Second source ID | Global ID |
|---|---|---|---:|
| Harper Smith | A-12 | B-47 | 11 |
| Dylan Roy | A-13 | C-48 | 12 |
| Olivia Jackson | A-14 | D-49 | 13 |

All three sampled matches were correctly consolidated into their respective integrated patient records.

This provides independent sample evidence that the integration process correctly resolves known duplicate patient identities. The verification represents a sample of the 24 identified cross-source matches.

### 6.5.6 Uncertain Patient Matches

Three uncertain patient matches were identified and recorded in the `Uncertain_Patient_Match` table.

| Match ID | Patient name | First global ID | Second global ID |
|---|---|---:|---:|
| 1 | Lena Rossi | 312 | 555 |
| 2 | Amelia Martin | 77 | 774 |
| 3 | Somchai Singh | 547 | 777 |

Each pair shares the same full name and date of birth but has different health insurance identifiers.

All six patient records remain separate in the integrated database. This demonstrates that uncertain matches are preserved rather than automatically merged without sufficient evidence.

### 6.5.7 Duplicate Mapping Key Verification

The combination of `entity_name`, `source_code` and `original_source_id` was checked for duplicate mapping entries.

Result: 0 duplicate mapping keys.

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

The initial database contained:

- 10 completed admissions without a discharge timestamp.
- 8 active admissions with a discharge timestamp.

Following the final cleaning corrections, both checks returned zero violations.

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

Total validation checks: 21.

Passed: 21.

Failed: 0.

All validation checks implemented in the final validator passed successfully.

## 6.7 Re-execution of Phase 1 Queries 11-20

The original Phase 1 queries were executed against the integrated database. Where necessary, queries were adapted to accommodate the integrated data and preserve their original purpose.

### Query Descriptions and Final Results

| Query | Description | Final rows |
|---|---|---:|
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

All ten queries executed successfully and returned nonempty results.

### 6.7.1 Query Adaptations

**Q12 - Recovery in Discharge Summaries**

The patient identifier was added to the selected attributes to distinguish different integrated patients who may have identical full names.

The original case-insensitive keyword search was preserved.

**Q14 - Longest Completed Hospital Stay**

The query was modified to explicitly exclude admissions with an active admission status.

The final result is:

| Patient | Integrated admission ID | Length of stay |
|---|---:|---:|
| Samuel Thomas | 50 | 49.684 days |

The duration corresponds to approximately 49 days, 16 hours and 25 minutes.

The patient's integrated admission identifier changed from 51 to 50 after the database was regenerated, while the calculated duration remained unchanged.

**Q15 - Hospital Unit Transfers**

The original inner joins were replaced with left joins to include all integrated patients, including those without admissions or recorded unit transfers.

The transfer calculation continues to exclude the first unit placement within each admission.

The final query returns all 933 integrated patients.

**Other Queries**

Queries Q11, Q13 and Q16-Q20 retained their original SQL logic because the relevant integrated table structures remained compatible.

### 6.7.2 Comparison Before and After Final Cleaning Corrections

| Query | Previous Phase 2 rows | Final Phase 2 rows | Difference |
|---|---:|---:|---:|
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

Seven queries returned fewer rows following the final cleaning corrections.

Q11 and Q15 continued to return all 933 integrated patients, while Q14 continued to identify one longest completed hospital stay.

The reductions occurred alongside changes to the integrated admission and dependent clinical records. The specific contribution of each cleaning rule to individual query results was not independently measured.

### 6.7.3 Comparison of Phase 1 and Final Phase 2 Results

| Query | Phase 1 rows | Final Phase 2 rows |
|---|---:|---:|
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

The original Phase 1 dataset contained 27 patients and 49 admissions. The final integrated Phase 2 database contains 933 distinct patients and 1702 admissions originating from four independent source systems.

Most queries returned substantially more rows due to the larger integrated dataset.

Additional observations include:

- Q12 distinguishes patients with identical names using their integrated patient identifiers.
- Q14 returned two tied results in Phase 1 and one result in Phase 2.
- Q15 includes all patients because of the modified left joins, including patients without recorded transfers.
- Q18 returns the latest clinical notes for patients with recorded notes. Patients without clinical notes are excluded.
- Q19 returned fewer results after the final Phase 2 cleaning corrections. The updated validator also confirmed consistency between deceased admission statuses, discharge conditions and patient life statuses.

No unexpected empty results were identified among the ten queries.

The differences between Phase 1 and Phase 2 are primarily associated with the larger dataset and the documented query adaptations. The effects of individual cleaning operations cannot be isolated solely through this comparison.

## 6.8 Final Execution Summary

A total of 44 SQL statements were executed against the final integrated database.

| Verification | Final result |
|---|---|
| SQL statements executed | 44 |
| SQL execution errors | 0 |
| Duplicate mapping keys | 0 |
| Orphaned entity mappings | 0 |
| Foreign key violations | 0 |
| Task 6.6 integrity violations | 0 |
| Task 5 failed validation checks | 0 |
| Phase 1 queries 11-20 executed | 10 |

The patient deduplication statistics and sampled cross-source matches remained unchanged after the final cleaning corrections.

All previously identified Task 6.6 integrity violations were resolved, and all checks in the updated Task 5 validator passed.

## 6.9 Conclusion

The final integrated database successfully supports the tested identifier resolution, referential integrity and chronological consistency requirements.

The source mapping mechanism preserves distinct patient identities when original source identifiers overlap, consolidates confirmed duplicate identities and maintains separate records for uncertain patient matches.

The final database contains 933 distinct patients, 1702 admissions, 3441 unit stays and 32245 source ID mappings.

All 44 Task 6 Part 2 SQL statements executed successfully, and all 21 Task 5 validation checks passed.

The successful execution of Phase 1 queries 11-20 demonstrates that the integrated database continues to support the original hospital information retrieval requirements.

## Supporting Files

- `task6_part2_queries.sql`: SQL statements for duplicate identifier verification, integrity checks and Phase 1 queries 11-20.
- `task6_part2_output.txt`: Complete execution results from the final integrated database.
- `TASK6_PART2_REPORT.md`: Documentation and analysis of Task 6 Part 2.