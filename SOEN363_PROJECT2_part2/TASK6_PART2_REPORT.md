# Task 6 - Demonstration of the Integrated Database (Part 2)

## 6.5 Resolution of Duplicate Source Identifiers

The integrated database was tested to verify that duplicate identifiers from different source systems were resolved correctly. The Source_ID_Mapping table was used to examine the relationship between original source identifiers and integrated global identifiers.

### Original Identifier Collisions

Original patient identifiers 1 and 101 were examined across the four source systems.

| Original ID | Source A | Source B | Source C | Source D |
|---|---:|---:|---:|---:|
| 1 | 1 | 237 | 475 | 699 |
| 101 | 96 | 330 | 564 | 784 |

The results demonstrate that identical original identifiers from different sources can be assigned different global identifiers, preventing unrelated patients from being incorrectly merged.

### Patient Deduplication

| Source | Source mappings | Distinct integrated patients within source |
|---|---:|---:|
| A - North America | 242 | 236 |
| B - Europe | 248 | 242 |
| C - Asia | 238 | 232 |
| D - Africa | 253 | 247 |
| Total | 981 | 957 |

The database contains 933 distinct integrated patients from 981 patient mappings.

The difference of 48 consists of:

- 24 redundant mappings within individual sources.
- 24 overlapping patient identities across different sources.

### Cross-Source Patient Matches

A total of 24 integrated patient identifiers were associated with two different source systems.

Three sample matches were examined:

| Global ID | Source 1 | Source 2 |
|---|---|---|
| 11 | A - Patient 12 | B - Patient 47 |
| 12 | A - Patient 13 | C - Patient 48 |
| 13 | A - Patient 14 | D - Patient 49 |

These three samples were consistent with the expected patient matches in the cross-source answer key.

### Uncertain Patient Matches

Three uncertain patient pairs were identified.

| Patient ID 1 | Patient ID 2 |
|---:|---:|
| 312 | 555 |
| 77 | 774 |
| 547 | 777 |

These patients share the same full name and date of birth but have different health insurance numbers. They were preserved as separate integrated patients rather than automatically merged.

### Source Mapping Integrity

Mapping integrity was checked for all 17 mapped entity types. No missing integrated records or duplicate mapping keys were detected by the executed checks.

Following the latest cleaning correction, all source mapping integrity checks were executed again and returned zero violations.

## 6.6 Database Integrity and Chronology

Integrity checks were performed to identify orphaned records, invalid chronological relationships and inconsistent admission statuses.

The queries were initially executed against the integrated database and subsequently rerun after the updated data cleaning implementation was merged and the database was regenerated.

| Integrity check | Initial violations | Updated violations | Result |
|---|---:|---:|---|
| Foreign key violations | 0 | 0 | Pass |
| Invalid admission and discharge chronology | 0 | 0 | Pass |
| Invalid unit entry and exit chronology | 0 | 0 | Pass |
| Surgical procedures outside admission period | 0 | 0 | Pass |
| Radiology examinations outside admission period | 0 | 0 | Pass |
| Diagnostic examinations outside admission period | 0 | 0 | Pass |
| Unit stays outside admission period | 2 | 0 | Pass |
| Completed admissions without discharge time | 10 | 10 | Fail |
| Active admissions with discharge time | 8 | 8 | Fail |

### Resolved Chronology Issues

During the initial validation, two UnitStay records contained entry dates occurring after their associated admission discharge dates.

| Original unit stay ID | Entry date | Admission discharge date |
|---|---|---|
| 2053 | 2026-10-28 01:47 | 2026-10-22 23:54 |
| 2809 | 2026-10-21 10:54 | 2026-10-18 08:59 |

Both records also contained missing unit exit dates.

The issue was communicated to the team responsible for data cleaning and integration. Following the correction, the integrated database was regenerated and all Task 6 queries were executed again.

The updated UnitStay chronology query returned zero violations.

### Impact of the Cleaning Correction

| Table | Initial records | Updated records | Difference |
|---|---:|---:|---:|
| Patient | 933 | 933 | 0 |
| Admission | 1,772 | 1,772 | 0 |
| UnitStay | 3,584 | 3,582 | -2 |
| Source_ID_Mapping | 33,410 | 33,408 | -2 |
| CriticalCareRecord | 1,543 | 1,543 | 0 |

The reduction in UnitStay and Source_ID_Mapping records is consistent with the removal of the two invalid unit stays and their associated mappings.

All foreign key and source mapping integrity checks continue to pass following the correction.

### Remaining Admission Status Inconsistencies

The updated database still contains:

- 10 completed admissions with missing discharge timestamps.
- 8 active admissions containing discharge timestamps.

These inconsistencies require further investigation during data cleaning and integration. The validation queries identify the problematic records without modifying the integrated database.

## Phase 1 - Re-execution of Queries 11-20

The original Phase 1 queries were executed against the integrated database. Modifications were introduced where necessary to preserve the original query objectives.

Following the latest cleaning correction, all ten queries were executed again.

| Query | Description | Before correction | After correction | Modified |
|---|---|---:|---:|---|
| Q11 | Radiology examination counts per patient | 933 | 933 | No |
| Q12 | Recovery in discharge summaries | 547 | 547 | Yes |
| Q13 | Radiology examinations without ICU or CCU stays | 831 | 831 | No |
| Q14 | Longest completed hospital stay | 1 | 1 | Yes |
| Q15 | Hospital unit transfers per patient | 933 | 933 | Yes |
| Q16 | Multiple critical care unit types | 78 | 78 | No |
| Q17 | Admissions with multiple distinct ICD-9 diagnoses | 1,216 | 1,216 | No |
| Q18 | Latest clinical note per patient with notes | 904 | 904 | No |
| Q19 | Death during hospitalization | 90 | 90 | No |
| Q20 | Surgery and radiology on the same day | 169 | 169 | No |

All ten queries executed without detected SQL errors. The reported counts represent returned rows and do not necessarily represent distinct patients.

The latest cleaning correction did not change the number of rows returned by any of the ten queries. However, individual result values, such as hospital unit transfer counts, may have changed following the removal of the two invalid unit stays.

### Query 12 - Patient Identification

The original query selected distinct patient names. However, different integrated patients may have identical names.

The query was modified to include the unique patient identifier, preventing different patients with identical names from being incorrectly combined in the results.

### Query 14 - Completed Hospital Stays

The original query calculated hospital stay duration using admission and discharge timestamps.

An additional condition was introduced to exclude admissions whose status is Admitted, since some active admissions incorrectly contain discharge timestamps.

The longest completed hospital stay identified during the initial execution was:

- Patient: Samuel Thomas
- Admission ID: 51
- Duration: approximately 49.68 days

### Query 15 - Hospital Unit Transfers

The original query used inner joins, excluding patients without recorded unit stays.

The query was modified to start from the Patient table and use left joins. This ensures that patients without recorded transfers are included with a transfer count of zero.

Before the latest cleaning correction, the modified query returned 933 patients, compared with 904 rows returned by the original query against the integrated database.

The modified query continues to return 933 patients following the correction.

## Comparison of Phase 1 and Phase 2 Results

| Query | Phase 1 rows | Phase 2 rows |
|---|---:|---:|
| Q11 | 27 | 933 |
| Q12 | 15 | 547 |
| Q13 | 27 | 831 |
| Q14 | 2 | 1 |
| Q15 | 24 | 933 |
| Q16 | 3 | 78 |
| Q17 | 34 | 1,216 |
| Q18 | 25 | 904 |
| Q19 | 2 | 90 |
| Q20 | 8 | 169 |

The original Phase 1 dataset contained 27 patients and 49 admissions, whereas the integrated Phase 2 database contains 933 distinct patients and 1,772 admissions from four source systems.

Most queries returned substantially more rows because of the larger integrated dataset.

Additional observations include:

- Q12 was modified to distinguish patients with identical names using their unique integrated patient identifiers.
- Q14 returned two tied results in Phase 1 and one result in Phase 2. The integrated query also excludes active admissions from the completed hospital stay calculation.
- Q15 returned more rows because of both the larger patient population and the introduction of left joins, which include patients without recorded transfers.
- Q18 returns patients with recorded clinical notes rather than necessarily every patient in the database.
- Q19 results should be interpreted with consideration of the remaining inconsistencies involving deceased patient and admission statuses.

None of the ten queries returned an empty result. The observed differences are primarily attributable to the larger dataset and the documented query modifications. The effects of individual cleaning operations were not isolated from the effects of data integration.

## Outstanding Issues

Following the latest database regeneration, the Task 5 validation script identified seven remaining failed validation checks.

| Validation issue | Affected records |
|---|---:|
| Completed admissions without a primary diagnosis | 47 |
| Completed admissions without discharge timestamps | 10 |
| Active admissions containing discharge timestamps | 8 |
| Inconsistent deceased discharge conditions | 3 |
| Deceased admissions associated with patients not marked deceased | 4 |
| Arrival condition standardization violations | 901 |
| Radiology examination type standardization violations | 499 |

The category standardization failures may result from differences between the labels produced by the cleaning process and the labels expected by the validation script. Further investigation is required to determine whether the cleaning implementation or validation rules require adjustment.

These issues have been communicated to the team for further investigation.

The integrity checks and Phase 1 queries should be executed again if additional cleaning or integration corrections are introduced.

## Conclusion

The executed queries demonstrate that data from all four source systems is accessible through the integrated database.

The source identifier mapping mechanism preserves distinct patient identities while supporting patient deduplication. All tested source mapping and foreign key integrity checks passed.

The latest cleaning correction successfully resolved the two previously identified UnitStay chronology violations. All tested chronology checks now pass.

All 44 SQL statements, including the ten original Phase 1 queries assigned to this part of Task 6, were successfully executed against the updated integrated database.

However, remaining admission status, clinical consistency and category standardization issues require further investigation before complete database validation can be confirmed.

## Supporting Files

- `task6_part2_queries.sql`: SQL queries used for Task 6.5, Task 6.6 and Phase 1 queries 11-20.
- `task6_part2_output.txt`: Updated results obtained by executing all 44 SQL statements against the corrected integrated database.
