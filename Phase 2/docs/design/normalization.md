# Phase II — Normalization and Raw-Field Mapping

**Project:** Rwanda Establishment Distribution and Employment Analysis System  
**Source:** NISR Rwanda Establishment Census 2023 microdata  
**Source file:** `data-rwa-nisr-ec-2023v2.dta`  
**Inspected dataset:** 269,326 records × 68 variables


## 1. Source-data facts and cautions

- The inspected file contains 269,326 records and 68 variables.
- The catalogue metadata reports 269,194 cases. The 132-case difference is observed, but its cause is not established.
- The source has no confirmed unique establishment identifier. `establishment_id` is a generated key for an imported source record, not an official NISR identifier and not proof of a unique real-world business.
- The compact multi-selection fields (`q15_2`, `q22`, `q24`) and their detailed indicators do not always agree. Preserve the original values in staging/audit data and investigate before populating the junction tables.
- `q15_2` contains code `F`, but the detailed accounting-book indicators cover only A–E. Do not invent a meaning for F.
- The source import produced a Unicode decoding warning. Text values must be checked for encoding before final loading.
- Keep the original downloaded file unchanged. Perform all transformations on a working copy.

## 2. Actual source-record examples

These are actual source row positions in the downloaded file. They are examples only, not stable establishment identifiers.

| Source row | Province code | District code | Start year | Activity code | Workers | Books (`q15_2`) | Registrations (`q22`) | Taxes (`q24`) |
|---:|---:|---:|---:|---:|---:|---|---|---|
| 32 | 1 | 11 | 2022 | 9 | 10 | ABCE | ABFGH | CF |
| 53 | 1 | 11 | 1987 | 13 | 15 | ABCDE | ABFGH | BF |
| 57 | 1 | 11 | 1987 | 7 | 32 | ABC | ABGH | AF |

For source row 32, the compact selections are books A, B, C, E; registrations A, B, F, G, H; and taxes C, F. The compact strings are codes, not descriptive names.

## 3. UNF — Unnormalized Form

The source is a wide census record. A single row contains ordinary single-valued fields and multiple selections stored together in text fields.

Example from source row 32:

| Source field | Stored value |
|---|---:|
| `q1_1` Province | 1 |
| `q1_2` District | 11 |
| `q5_2` Starting year | 2022 |
| `q6_1` Major economic activity | 9 |
| `Total_workers` | 10 |
| `q15_2` Accounting books | ABCE |
| `q22` Registrations | ABFGH |
| `q24` Taxes | CF |

**Problem:** `ABCE`, `ABFGH`, and `CF` each contain several selections in one field. This makes individual selections harder to query and creates duplicate representations because separate indicator fields also record the selections.

## 4. 1NF — First Normal Form

**Rule:** each field contains one atomic value. A multi-valued selection is represented by separate rows.

The establishment's single-valued attributes remain in `ESTABLISHMENT`. Each selected book, institution, or tax is represented by a separate row in its junction table.

### 4.1 Accounting-book selections

| `establishment_id`* | `book_id` / book code during import |
|---:|:---:|
| 32 | A |
| 32 | B |
| 32 | C |
| 32 | E |
| 53 | A |
| 53 | B |
| 53 | C |
| 53 | D |
| 53 | E |
| 57 | A |
| 57 | B |
| 57 | C |

### 4.2 Registration selections

| `establishment_id`* | `institution_id` / code during import |
|---:|:---:|
| 32 | A |
| 32 | B |
| 32 | F |
| 32 | G |
| 32 | H |
| 53 | A |
| 53 | B |
| 53 | F |
| 53 | G |
| 53 | H |
| 57 | A |
| 57 | B |
| 57 | G |

### 4.3 Tax selections

| `establishment_id`* | `tax_type_id` / code during import |
|---:|:---:|
| 32 | C |
| 32 | F |
| 53 | B |
| 53 | F |
| 57 | A |
| 57 | F |

\*The numbers above are temporary source-row references used only to show the real examples. In the database, `establishment_id` is generated. The source row number is not an NISR establishment ID.

The final junction tables in the ERD are:

- `ESTABLISHMENT_ACCOUNTING_BOOK` with composite key (`establishment_id`, `book_id`).
- `ESTABLISHMENT_REGISTRATION` with composite key (`establishment_id`, `institution_id`).
- `ESTABLISHMENT_TAX` with composite key (`establishment_id`, `tax_type_id`).

**Dependency removed:** the repeating/multi-valued selections are separated into individual rows, so each junction row represents one selection.

## 5. 2NF — Second Normal Form

**Rule:** the table must be in 1NF, and each non-key attribute must depend on the whole candidate key.

For example, before lookup separation, a book junction might contain:

`ESTABLISHMENT_ACCOUNTING_BOOK(establishment_id, book_id, book_name)`

Its composite key is (`establishment_id`, `book_id`), but the book name depends only on `book_id`:

`book_id → book_name`

That is a **partial dependency**. The description does not depend on the complete composite key.

The ERD removes this partial dependency by storing descriptions in the lookup table `ACCOUNTING_BOOK` and keeping only the two keys in `ESTABLISHMENT_ACCOUNTING_BOOK`.

The same principle applies to:

- `REGISTRATION_INSTITUTION` and `ESTABLISHMENT_REGISTRATION`.
- `TAX_TYPE` and `ESTABLISHMENT_TAX`.

Examples of lookup values from the source:

**ACCOUNTING_BOOK** (known meanings only)

| Source code | Book name |
|:---:|---|
| A | Ledgers |
| B | Journals |
| C | Balance sheet |
| D | Income statement (Profit and loss account) |
| E | Invoice |
| F | Meaning not verified; do not assign a name yet |

**REGISTRATION_INSTITUTION**

| Source code | Institution/category |
|:---:|---|
| A | Sector |
| B | District |
| C | Rwanda Cooperative Agency (RCA) |
| D | Private Sector Federation (PSF) |
| E | Rwanda Governance Board (RGB) |
| F | Social Security Board (RSSB) |
| G | Rwanda Development Board (RDB) |
| H | Rwanda Revenue Authority (RRA) |
| I | Directorate of Immigration and Emigration |
| J | Other |
| Z | No registration |

**TAX_TYPE**

| Source code | Tax name |
|:---:|---|
| A | VAT |
| B | TPR/PAYE |
| C | Income tax |
| D | Excise duties tax |
| E | Import duties tax |
| F | Trading license tax |
| G | Rental income tax |
| H | Flat tax |
| Z | No tax |

The source codes above are used to populate the reference tables during import. The ERD uses generated IDs (`book_id`, `institution_id`, `tax_type_id`) as the target primary keys. Keep a source-code-to-generated-ID mapping during loading.

## 6. 3NF — Third Normal Form

**Rule:** the table must be in 2NF and must not contain a transitive dependency between non-key attributes.

The geographical source fields show this dependency:

- District code determines district name and province.
- Province code determines province name.

In other words:

`district_code → province_code → province_name`

If province name were repeated in every district or establishment record, it would be stored redundantly.

The ERD separates the location information into `PROVINCE` and `DISTRICT`:

### PROVINCE

| `province_id` | `Province_Name` |
|---:|---|
| 1* | Kigali |
| 2* | South |
| 3* | West |
| 4* | North |
| 5* | East |

### DISTRICT

| `District_id`* | `District_Name` | `Province_id` |
|---:|---|---:|
| 11* | Nyarugenge | 1* |
| 12* | Gasabo | 1* |
| 13* | Kicukiro | 1* |
| 21* | Nyanza | 2* |

\*Illustrative key values for explaining the relationship. The ERD uses generated IDs; the original NISR codes must be retained in the import mapping so the correct province and district records can be linked.

`ESTABLISHMENT` references `DISTRICT` through `District_id`. `DISTRICT` references `PROVINCE` through `Province_id`. This stores province information once in `PROVINCE`.

The `EMPLOYMENT` table is a one-to-one subject-area separation in the ERD: its `establishment_id` is both PK and FK. It groups employment measures with the establishment record; it is not presented as a required normalization split.

## 7. Final logical tables in the ERD

| Table | Purpose |
|---|---|
| `PROVINCE` | Stores province names |
| `DISTRICT` | Stores district names and their province reference |
| `ECONOMIC_ACTIVITY` | Stores economic activity names |
| `ESTABLISHMENT` | Stores the establishment attributes shown in the ERD |
| `REGISTRATION_INSTITUTION` | Stores registration institution names |
| `ESTABLISHMENT_REGISTRATION` | Connects establishments to registration institutions |
| `ACCOUNTING_BOOK` | Stores accounting book names |
| `EMPLOYMENT` | Stores the four employment breakdown fields shown in the ERD |
| `ESTABLISHMENT_ACCOUNTING_BOOK` | Connects establishments to accounting books |
| `TAX_TYPE` | Stores tax names |
| `ESTABLISHMENT_TAX` | Connects establishments to tax types |

## 8. Functional dependencies

| Table / relation | Functional dependency | Design meaning |
|---|---|---|
| `PROVINCE` | `province_id → Province_Name` | A province ID identifies its name |
| `DISTRICT` | `District_id → District_Name, Province_id` | A district ID identifies its name and parent province |
| `ECONOMIC_ACTIVITY` | `Activity_id → Activity_Name` | An activity ID identifies its name |
| `ESTABLISHMENT` | `establishment_id → its other attributes` | The generated ID identifies one imported source record |
| `EMPLOYMENT` | `establishment_id → employment attributes` | One employment row belongs to one establishment record |
| `ACCOUNTING_BOOK` | `book_id → book_name` | A book ID identifies its description |
| `REGISTRATION_INSTITUTION` | `institution_id → institution_name` | An institution ID identifies its description |
| `TAX_TYPE` | `tax_type_id → tax_name` | A tax ID identifies its description |
| `ESTABLISHMENT_ACCOUNTING_BOOK` | `(establishment_id, book_id) → no descriptive attribute` | Composite key identifies one book selection |
| `ESTABLISHMENT_REGISTRATION` | `(establishment_id, institution_id) → no descriptive attribute` | Composite key identifies one registration selection |
| `ESTABLISHMENT_TAX` | `(establishment_id, tax_type_id) → no descriptive attribute` | Composite key identifies one tax selection |

## 9. Raw-field-to-ERD mapping (all 68 source variables)

The target column names below follow the simplified ERD. Where a source field is not represented as a column in that ERD, it is identified as staging/audit data rather than silently adding a new target column.

| # | Source variable | Source meaning | Target mapping / treatment |
|---:|---|---|---|
| 1 | `q1_2` | District code | `DISTRICT.District_id` relationship is established through the source-code-to-generated-ID import mapping |
| 2 | `q1_1` | Province code | `PROVINCE.province_id` relationship is established through the source-code-to-generated-ID import mapping |
| 3 | `q1_5_1` | Urban/rural | `ESTABLISHMENT.urban_rural` |
| 4 | `q2` | Working place | Staging/audit; not a column in the ERD |
| 5 | `q3` | Working status | Staging/audit; not a column in the ERD |
| 6 | `q4_2` | Manager sex | Staging/audit; not a column in the ERD |
| 7 | `q4_3` | Manager age | Staging/audit; not a column in the ERD |
| 8 | `q7` | Institutional sector | Staging/audit; not a column in the ERD |
| 9 | `q8` | Mixed-sector category | Staging/audit; not a column in the ERD |
| 10 | `q9` | Owner nationality | Staging/audit; not a column in the ERD |
| 11 | `q10` | Legal status | `ESTABLISHMENT.legal_status` |
| 12 | `q11` | Management separated from household | Staging/audit; not a column in the ERD |
| 13 | `q12` | Owner is manager | Staging/audit; not a column in the ERD |
| 14 | `q13` | Owner sex (conditional field) | Staging/audit; not a column in the ERD |
| 15 | `Owner_age` | Owner age | Staging/audit; not a column in the ERD |
| 16 | `q15_1` | Regular accounts maintained | Staging/audit; not a column in the ERD |
| 17 | `q15_2` | Compact accounting-book selections | Parse to `ESTABLISHMENT_ACCOUNTING_BOOK` only after code reconciliation; preserve raw string in staging |
| 18 | `q15_2a` | Ledgers indicator | Staging/audit reconciliation against accounting-book code A |
| 19 | `q15_2b` | Journals indicator | Staging/audit reconciliation against accounting-book code B |
| 20 | `q15_2c` | Balance-sheet indicator | Staging/audit reconciliation against accounting-book code C |
| 21 | `q15_2d` | Income-statement indicator | Staging/audit reconciliation against accounting-book code D |
| 22 | `q15_2e` | Invoice indicator | Staging/audit reconciliation against accounting-book code E |
| 23 | `q16` | Establishment unit type | `ESTABLISHMENT.establishment_unit_type` |
| 24 | `q17_2` | Number of branches including head office | Staging/audit; not a column in the ERD |
| 25 | `q17_3` | Workers in all branches including head office | Staging/audit; not a column in the ERD |
| 26 | `Rwandan_male` | Male Rwandan workers | `EMPLOYMENT.rwandan_male` |
| 27 | `Rwandan_female` | Female Rwandan workers | `EMPLOYMENT.rwandan_female` |
| 28 | `Rwandan_workers` | Total Rwandan workers | Staging/audit; not a column in the ERD |
| 29 | `Foreign_male` | Male foreign workers | `EMPLOYMENT.foreign_male` |
| 30 | `Foreign_female` | Female foreign workers | `EMPLOYMENT.foreign_female` |
| 31 | `Foregner_workers` | Total foreign workers | Staging/audit; not a column in the ERD |
| 32 | `Male_worker` | Total male workers | Staging/audit; not a column in the ERD |
| 33 | `Female_worker` | Total female workers | Staging/audit; not a column in the ERD |
| 34 | `Total_workers` | Total workers | Staging/audit; not a column in the ERD |
| 35 | `q20` | Annual turnover category for 2022 | Staging/audit; not a column in the ERD |
| 36 | `q21` | Employed-capital category | Staging/audit; not a column in the ERD |
| 37 | `q22` | Compact registration selections | Parse to `ESTABLISHMENT_REGISTRATION` only after reconciliation; preserve raw string in staging |
| 38 | `q22_other` | Other registration text | Staging/audit; not a column in the ERD |
| 39 | `q22a` | Sector registration indicator | Staging/audit reconciliation against registration code A |
| 40 | `q22b` | District registration indicator | Staging/audit reconciliation against registration code B |
| 41 | `q22c` | RCA registration indicator | Staging/audit reconciliation against registration code C |
| 42 | `q22d` | PSF registration indicator | Staging/audit reconciliation against registration code D |
| 43 | `q22e` | RGB registration indicator | Staging/audit reconciliation against registration code E |
| 44 | `q22f` | RSSB registration indicator | Staging/audit reconciliation against registration code F |
| 45 | `q22g` | RDB registration indicator | Staging/audit reconciliation against registration code G |
| 46 | `q22h` | RRA registration indicator | Staging/audit reconciliation against registration code H |
| 47 | `q22i` | Immigration and Emigration indicator | Staging/audit reconciliation against registration code I |
| 48 | `q22j` | Other registration indicator | Staging/audit reconciliation against registration code J |
| 49 | `q22z` | No-registration indicator | Staging/audit reconciliation against registration code Z |
| 50 | `q23_1` | Foreign-goods transactions | Staging/audit; not a column in the ERD |
| 51 | `q23_2` | Foreign-services transactions | Staging/audit; not a column in the ERD |
| 52 | `q24` | Compact tax selections | Parse to `ESTABLISHMENT_TAX` only after reconciliation; preserve raw string in staging |
| 53 | `q24a` | VAT indicator | Staging/audit reconciliation against tax code A |
| 54 | `q24b` | TPR/PAYE indicator | Staging/audit reconciliation against tax code B |
| 55 | `q24c` | Income-tax indicator | Staging/audit reconciliation against tax code C |
| 56 | `q24d` | Excise-duties indicator | Staging/audit reconciliation against tax code D |
| 57 | `q24e` | Import-duties indicator | Staging/audit reconciliation against tax code E |
| 58 | `q24f` | Trading-license-tax indicator | Staging/audit reconciliation against tax code F |
| 59 | `q24g` | Rental-income-tax indicator | Staging/audit reconciliation against tax code G |
| 60 | `q24h` | Flat-tax indicator | Staging/audit reconciliation against tax code H |
| 61 | `q24z` | No-tax indicator | Staging/audit reconciliation against tax code Z |
| 62 | `q25` | Has TIN | Staging/audit; not a column in the ERD |
| 63 | `q6_1` | Major economic activity code | `ECONOMIC_ACTIVITY.Activity_Name` through source-code-to-generated-ID mapping; official activity descriptions must be verified |
| 64 | `q5_2` | Year started operation | `ESTABLISHMENT.year_started_operation` |
| 65 | `start_y` | Start-year group | Staging/audit; not a column in the ERD |
| 66 | `Owner_sex` | Combined owner-sex field | Staging/audit; not a column in the ERD |
| 67 | `size2` | Establishment size by worker count | Staging/audit; not a column in the ERD |
| 68 | `FI` | Formal/informal classification | `ESTABLISHMENT.formal_informal` |

**Important:** “Staging/audit” means preserve the original value during import and data-quality checks. It does not mean the source field is deleted from the original dataset. The current ERD is a simplified target model and does not store every source variable as a target column.

## 10. Data reconciliation findings

These are source-data observations, not corrections:

1. **Accounting books:** `q15_2` contains code F, but only A–E have detailed indicators. The compact field and indicators differ in some records. Preserve both and verify F before loading the final junction table.
2. **Registrations:** `q22` and `q22a`–`q22z` are two representations of the same multi-selection response and show substantial disagreement. Do not silently choose one.
3. **Taxes:** `q24` and `q24a`–`q24z` also disagree in some records. Preserve both until the discrepancy is resolved.
4. **Owner sex and age:** `Owner_sex` appears to be a combined field. Its relationship with `q4_2` and `q13` depends on `q12`. Preserve the original fields while validating this logic.
5. **Employment:** the inspected file passed the four arithmetic checks: Rwandan male + female = Rwandan total; foreign male + female = foreign total; male + female = total workers; Rwandan + foreign totals = total workers. The simplified ERD stores only the four breakdown columns shown in `EMPLOYMENT`.
6. **TIN:** `q25` has 132 missing values. Missing is not equivalent to “No.”
7. **Branch fields:** `q17_2` and `q17_3` are sparsely populated. Missing values may follow questionnaire skip logic; do not automatically replace them with zero.
8. **Classifications:** `start_y`, `size2`, and `FI` are source classifications. Do not silently recalculate them.

## 11. Normalization summary

| Normal form | Change | Dependency or issue addressed |
|---|---|---|
| UNF | Original wide source record contains multi-selection strings | Multiple selections are stored together in one field |
| 1NF | Each book, registration, and tax selection becomes a separate junction row | Repeating groups and non-atomic multi-selection values |
| 2NF | Descriptions are stored in lookup tables, separately from junction rows | Partial dependency of a description on part of a composite key |
| 3NF | Province and district information are stored in separate related tables | Transitive dependency from district to province |

---

**End of Phase II normalization and raw-field mapping**
