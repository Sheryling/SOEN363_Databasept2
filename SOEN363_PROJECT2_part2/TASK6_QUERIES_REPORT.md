# Task 6: Integrated Queries (6.1–6.4, Phase 1 Q1–Q10)

**SQL:** every query is in `task6_queries.sql`, in the same order as below. **Full results:** `task6_output.txt`.
All queries run on `hospital.db`. Continent is found by joining each admission to `Source_ID_Mapping` (entity `'Admission'`) and then to `Source_System`.

## 6.1 Patient and admission counts by source and continent

| Source | Continent | Patients | Patients with admissions | Admissions |
|---|---|---|---|---|
| A | North America | 236 | 228 | 434 |
| B | Europe | 242 | 236 | 446 |
| C | Asia | 232 | 227 | 427 |
| D | Africa | 247 | 237 | 465 |
| TOTAL | All | 933 | 904 | 1,772 |

**Unexpected:** the per-source patient counts add up to 957, not 933. The 24 extra are people merged across two hospitals in Task 3: each is counted once per hospital but only once in TOTAL. 29 patients have no admission. Most had none in the source data, and a few lost theirs to quarantine during cleaning.

## 6.2 Admissions by standardized type and continent

| Continent | Emergency | Urgent | Elective |
|---|---|---|---|
| Africa | 306 (65.8%) | 83 (17.8%) | 76 (16.3%) |
| Asia | 261 (61.1%) | 101 (23.7%) | 65 (15.2%) |
| Europe | 275 (61.7%) | 96 (21.5%) | 75 (16.8%) |
| North America | 265 (61.1%) | 92 (21.2%) | 77 (17.7%) |

**Unexpected:** none. Only the three canonical types appear, and each continent's rows add up to its admission count, so every source label was mapped.

## 6.3 Most frequent primary ICD-9 diagnosis by continent

| Continent | ICD-9 | Title | Count |
|---|---|---|---|
| Africa | 786.50 | Chest pain, unspecified | 18 |
| Asia | 415.19 | Other pulmonary embolism and infarction | 16 |
| Europe | 410.71 | Subendocardial infarction, initial episode | 16 |
| North America | 428.0 / 786.50 | Congestive heart failure / Chest pain (tie) | 15 |

**Unexpected:** North America has a tie, so `RANK()` returns both codes. On every continent the runner-up is only 1–2 behind the leader, so the differences between continents are not meaningful.

## 6.4 Average completed admission duration by continent

Completed = status Discharged, Transferred or Deceased, with a discharge time recorded.

| Continent | Completed | Avg days | Max days |
|---|---|---|---|
| North America | 424 | 6.76 | 49.68 |
| Europe | 434 | 6.61 | 25.42 |
| Asia | 407 | 6.33 | 24.26 |
| Africa | 442 | 6.13 | 26.80 |

**Unexpected:** North America's 49.68-day maximum is a planted ambiguous date (DD/MM written in an MM/DD file) that cleaning couldn't detect. The real stay is about 19.7 days, which would lower the average to about 6.69. 10 completed admissions with no discharge time are excluded.

## Phase 1 Q1–Q10 (adapted and rerun)

Adaptations (each query keeps its original purpose):
- A continent column was added.
- Patients are identified by `patient_id` instead of `full_name`, because there are 933 patients but only 806 distinct names.
- Q8 uses `RANK()` instead of `LIMIT 1`.

WHERE filters are unchanged, because cleaning mapped every label to the Phase 1 values. No query returned an empty result. The counts are much larger than in Phase 1 because the integrated database has 933 patients, compared with 27 in Phase 1.

| Query | Purpose | Phase 1 rows | Integrated rows | Notes |
|---|---|---|---|---|
| Q1 | Emergency admissions with High triage | 13 | 388 | As expected. |
| Q2 | Patients with more than 3 admissions | 2 | 107 | **Unexpected:** 5 patients qualify only because Task 3 merged their admissions from two hospitals. |
| Q3 | Discharged admissions without surgery | 35 | 1,124 | **Unexpected:** 7 rows have no discharge time (planted status errors, and invalid dates that cleaning set to NULL). |
| Q4 | Surgery and radiology in the same admission | 10 | 227 | **Unexpected:** the original `DISTINCT full_name` gives 218, merging different people who share a name. |
| Q5 | ICU/CCU stays longer than 7 days | 2 | 80 | As expected. Open stays are excluded. |
| Q6 | Admissions per patient | 27 | 933 | 29 patients have 0 admissions (see 6.1). |
| Q7 | Entered through the ED and stayed in ICU/CCU | 8 | 227 | **Unexpected:** the original `DISTINCT full_name` gives 217 (shared names, for example two different patients named Kofi Banda). |
| Q8 | Top primary diagnosis in ICU/CCU admissions | 1 | 1 | `428.0` with 30 uses. Phase 1's answer, `410.9`, was based on only 3 diagnoses. |
| Q9 | Average stay by critical-care unit type | 4 | 4 | MICU 5.51, ICU 5.48, CCU 5.37, SICU 3.85 days. These are longer than in Phase 1, which had very few stays. |
| Q10 | Surgery before entering the ICU/CCU | 1 | 35 | As expected. One row per surgery–stay pair. |
