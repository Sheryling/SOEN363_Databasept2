# Task 6 â€“ Demonstration of the Integrated Database (Part 2)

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
| A â€“ North America | 242 | 236 |
| B â€“ Europe | 248 | 242 |
| C â€“ Asia | 238 | 232 |
| D â€“ Africa | 253 | 247 |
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
| 11 | A â€“ Patient 12 | B â€“ Patient 47 |
| 12 | A â€“ Patient 13 | C â€“ Patient 48 |
| 13 | A â€“ Patient 14 | D â€“ Patient 49 |

These samples were consistent with the expected patient matches.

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

## 6.6 Database Integrity and Chronology

Integrity checks were performed to identify orphaned records, invalid chronological relationships and inconsistent admission statuses.

| Integrity check | Violations | Result |
|---|---:|---|
| Foreign key violations | 0 | Pass |
| Invalid admission and discharge chronology | 0 | Pass |
| Invalid unit entry and exit chronology | 0 | Pass |
| Surgical procedures outside admission period | 0 | Pass |
| Radiology examinations outside admission period | 0 | Pass |
| Diagnostic examinations outside admission period | 0 | Pass |
| Unit stays outside admission period | 2 | Fail |
| Completed admissions without discharge time | 10 | Fail |
| Active admissions with discharge time | 8 | Fail |

### Identified Chronology Issues

Two UnitStay records contain entry dates occurring after their associated admission discharge dates.

| Unit stay ID | Entry date | Admission discharge date |
|---|---|---|
| 2053 | 2026-10-28 01:47 | 2026-10-22 23:54 |
| 2809 | 2026-10-21 10:54 | 2026-10-18 08:59 |

Both records also contain missing unit exit dates.

Additionally, 10 completed admissions contain missing discharge timestamps, while eight active admissions contain discharge timestamps.

These inconsistencies require further investigation during data cleaning and integration. The validation queries identify the problematic records without modifying the integrated database.

## Phase 1 â€“ Re-execution of Queries 11â€“20

The original Phase 1 queries were executed against the integrated database. Modifications were introduced where necessary to preserve the original query objectives.

| Query | Description | Rows returned | Modified |
|---|---|---:|---|
| Q11 | Radiology examination counts per patient | 933 | No |
| Q12 | Recovery in discharge summaries | 547 | Yes |
| Q13 | Radiology examinations without ICU or CCU stays | 831 | No |
| Q14 | Longest completed hospital stay | 1 | Yes |
| Q15 | Hospital unit transfers per patient | 933 | Yes |
| Q16 | Multiple critical care unit types | 78 | No |
| Q17 | Admissions with multiple distinct ICD-9 diagnoses | 1,216 | No |
| Q18 | Latest clinical note per patient with notes | 904 | No |
| Q19 | Death during hospitalization | 90 | No |
| Q20 | Surgery and radiology on the same day | 169 | No |

All ten queries executed without detected SQL errors. The reported counts represent returned rows and do not necessarily represent distinct patients.

### Query 12 â€“ Patient Identification

The original query selected distinct patient names. However, different integrated patients may have identical names.

The query was modified to include the unique patient identifier, preventing different patients with identical names from being incorrectly combined in the results.

### Query 14 â€“ Completed Hospital Stays

The original query calculated hospital stay duration using admission and discharge timestamps.

An additional condition was introduced to exclude admissions whose status is Admitted, since some active admissions incorrectly contain discharge timestamps.

The longest completed hospital stay identified was:

- Patient: Samuel Thomas
- Admission ID: 51
- Duration: approximately 49.68 days

### Query 15 â€“ Hospital Unit Transfers

The original query used inner joins, excluding patients without recorded unit stays.

The query was modified to start from the Patient table and use left joins. This ensures that patients without recorded transfers are included with a transfer count of zero.

The modified query returned 933 patients, compared with 904 rows returned by the original query against the integrated database.

## Outstanding Issues

The following issues remain subject to investigation:

- Two unit stays occurring outside their admission periods.
- Ten completed admissions with missing discharge timestamps.
- Eight active admissions containing discharge timestamps.
- Inconsistent capitalization of radiology examination types.

The integrity checks and Phase 1 queries should be executed again after the corresponding cleaning and integration corrections.

## Conclusion

The executed queries demonstrate that data from all four source systems is accessible through the integrated database.

The source identifier mapping mechanism preserves distinct patient identities while supporting patient deduplication. All tested source mapping and foreign key integrity checks passed.

The Phase 1 queries were successfully executed against the integrated database. However, remaining chronology and admission-status inconsistencies must be addressed before final validation.

## Supporting Files

- `task6_part2_queries.sql`: SQL queries used for Task 6.5, Task 6.6 and Phase 1 queries 11â€“20.
- `task6_part2_output.txt`: Results obtained by executing the SQL queries against the integrated database.
