# Phase II — Normalization and Raw-Field Mapping

**Project:** Rwanda Establishment Distribution and Employment Analysis System  
**Source:** NISR Rwanda Establishment Census 2023 microdata  
**Source file:** `data-rwa-nisr-ec-2023v2.dta`  
**Analysis file inspected:** 269,326 rows × 68 variables


## 1. Evidence and important cautions

- The downloaded file contains **269,326 records and 68 variables**.
- The catalogue metadata reports **269,194 cases**. In the downloaded file, 132 rows have blank strings in `q22` and `q24`, and missing values in `q25` (TIN question). This count equals the 132-case discrepancy, but the relationship is an observation, not proof of why the catalogue count differs.
- The source has no confirmed unique establishment identifier. A generated `establishment_id` is therefore proposed as a surrogate key. It identifies an imported source row; it does **not** prove the row represents a unique real-world establishment.
- The file contains repeated multi-selection representations: a compact letter string and separate indicator fields. They do not always agree. The compact and indicator representations must be retained in staging until the source discrepancy is resolved.
- `q15_2` contains the letter `F`, but the five detailed book indicators only cover A–E. Do not assign a meaning to F without an authoritative source definition.
- The file produced a Unicode decoding warning when imported. Text values should be checked for encoding before final production loading.
- The original downloaded file must remain unchanged. All transformations should be performed on a working copy.

## 2. Source-record examples

The following are actual source rows, using one-based row positions in the downloaded file. They are examples, not stable establishment identifiers.

| Source row | Province code | District code | Start year | Activity code | Workers | Books (`q15_2`) | Registrations (`q22`) | Taxes (`q24`) |
|---:|---:|---:|---:|---:|---:|---|---|---|
| 32 | 1 | 11 | 2022 | 9 | 10 | ABCE | ABFGH | CF |
| 53 | 1 | 11 | 1987 | 13 | 15 | ABCDE | ABFGH | BF |
| 57 | 1 | 11 | 1987 | 7 | 32 | ABC | ABGH | AF |

For row 32, the detailed indicators agree with the compact codes for the registration and tax selections:
- Books: A, B, C and E are selected.
- Registrations: A, B, F, G and H are selected.
- Taxes: C and F are selected.

The letter strings are codes, not descriptive names. Their meanings must come from the source labels/questionnaire.

## 3. UNF — Unnormalized Form

The source is a wide census record. A row contains single-valued attributes together with multi-selection fields such as:
- `q15_2`: accounting-book selections, e.g. `ABCE`;
- `q22`: registration selections, e.g. `ABFGH`;
- `q24`: tax selections, e.g. `CF`.

The row is not suitable as the final relational design because multiple selections are encoded together in one field. It also duplicates those selections in separate yes/no indicator columns.

Example from source row 32:

| Source field | Stored value |
|---|---|
| `q1_1` Province | 1 |
| `q1_2` District | 11 |
| `q5_2` Starting year | 2022 |
| `q6_1` Major economic activity | 9 |
| `Total_workers` | 10 |
| `q15_2` Accounting books | `ABCE` |
| `q22` Registrations | `ABFGH` |
| `q24` Taxes | `CF` |

**UNF issue:** the selected books, institutions and taxes are packed into multi-character strings. A query for one selected book or tax requires parsing the string. The separate indicator columns create a second representation that can disagree with the string.

## 4. 1NF — First Normal Form

**Rule:** each field in a relational row contains one atomic value; repeating or multi-valued selections are represented as separate rows.

Keep the one-row-per-source-record attributes in an establishment staging/base record. Split the multi-selection values into child rows.

### 4.1 Example: accounting-book selections

| Establishment ID* | Book code |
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

### 4.2 Example: registration selections

| Establishment ID* | Registration code |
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

### 4.3 Example: tax selections

| Establishment ID* | Tax code |
|---:|:---:|
| 32 | C |
| 32 | F |
| 53 | B |
| 53 | F |
| 57 | A |
| 57 | F |

\*The number shown is the source-row position used as a temporary example key. The production database should generate a surrogate `establishment_id`; it must not treat the source row position as an NISR establishment identifier.

The junction-table primary keys are:
- `ESTABLISHMENT_BOOK`: (`establishment_id`, `book_code`)
- `ESTABLISHMENT_REGISTRATION`: (`establishment_id`, `registration_code`)
- `ESTABLISHMENT_TAX`: (`establishment_id`, `tax_code`)

These keys prevent the same selection from being inserted twice for the same establishment.

## 5. 2NF — Second Normal Form

**Rule:** the table must be in 1NF, and every non-key attribute must depend on the whole candidate key, not only part of a composite key.

Consider an unnormalized 1NF design that stores both the selection code and its description in the junction table:

`ESTABLISHMENT_BOOK(establishment_id, book_code, book_name)`

Its composite primary key is (`establishment_id`, `book_code`). However:

`book_code → book_name`

The book name depends on `book_code` alone, not on the complete composite key. This is a **partial dependency**.

Split it into:

### BOOK_TYPE

| book_code (PK) | book_name |
|:---:|---|
| A | Ledgers |
| B | Journals |
| C | Balance sheet |
| D | Income statement (Profit and loss account) |
| E | Invoice |
| F | Unmapped source code — meaning to be verified |

### ESTABLISHMENT_BOOK

| establishment_id (PK part, FK) | book_code (PK part, FK) |
|---:|:---:|
| 32 | A |
| 32 | B |
| 32 | C |
| 32 | E |
| 53 | A |
| 53 | B |

Apply the same structure to registrations and taxes:
- `REGISTRATION_TYPE(registration_code PK, registration_name)`
- `ESTABLISHMENT_REGISTRATION(establishment_id PK/FK, registration_code PK/FK)`
- `TAX_TYPE(tax_code PK, tax_name)`
- `ESTABLISHMENT_TAX(establishment_id PK/FK, tax_code PK/FK)`

This removes the partial dependency because each descriptive name is stored once in its lookup table.

## 6. 3NF — Third Normal Form

**Rule:** the table must be in 2NF and must not contain transitive dependencies between non-key attributes.

The geographical fields provide a clear example:

`district_code → district_name, province_code`  
`province_code → province_name`

Therefore:

`district_code → province_code → province_name`

If `province_name` is stored in every establishment row alongside the district, the province name is transitively dependent on the establishment key through the district.

Split location into:

### PROVINCE

| province_code (PK) | province_name |
|---:|---|
| 1 | Kigali |
| 2 | South |
| 3 | West |
| 4 | North |
| 5 | East |

### DISTRICT

| district_code (PK) | district_name | province_code (FK) |
|---:|---|---:|
| 11 | Nyarugenge | 1 |
| 12 | Gasabo | 1 |
| 13 | Kicukiro | 1 |
| 21 | Nyanza | 2 |

### ESTABLISHMENT

| establishment_id (PK) | district_code (FK) | start_year |
|---:|---:|---:|
| 32 | 11 | 2022 |
| 53 | 11 | 1987 |
| 57 | 11 | 1987 |

The establishment references its district. The district references its province. The province name is stored once.

## 7. Proposed logical entities and relationships

This is the proposed logical structure to take into the ERD. Final table boundaries will be confirmed in the data dictionary.

| Entity | Purpose | Key / relationship |
|---|---|---|
| `ESTABLISHMENT` | One imported census record and its single-valued characteristics | Surrogate PK; FK to district and economic activity |
| `PROVINCE` | Province reference list | Province PK |
| `DISTRICT` | District reference list | District PK; FK to province |
| `ECONOMIC_ACTIVITY` | Major economic activity reference list | Activity PK |
| `BOOK_TYPE` | Accounting-book options | Book code PK |
| `ESTABLISHMENT_BOOK` | Books selected by an establishment | Composite PK; two FKs |
| `REGISTRATION_TYPE` | Registration-institution options | Registration code PK |
| `ESTABLISHMENT_REGISTRATION` | Registrations selected by an establishment | Composite PK; two FKs |
| `TAX_TYPE` | Tax options | Tax code PK |
| `ESTABLISHMENT_TAX` | Taxes selected by an establishment | Composite PK; two FKs |
| `EMPLOYMENT` | Employment measures for the establishment | One-to-one PK/FK to establishment, if kept separate |

`EMPLOYMENT` is a thematic one-to-one table, not a mandatory normalization split. It may be kept in `ESTABLISHMENT` if the final design is simpler and the functional dependencies remain valid.

## 8. Functional dependencies to document

| Relation | Functional dependency | Design consequence |
|---|---|---|
| `ESTABLISHMENT` | `establishment_id → all establishment attributes` | Surrogate key identifies each imported row |
| `DISTRICT` | `district_code → district_name, province_code` | District is a separate reference entity |
| `PROVINCE` | `province_code → province_name` | Province name stored once |
| `ECONOMIC_ACTIVITY` | `activity_code → activity description` | Activity descriptions stored in lookup table |
| `BOOK_TYPE` | `book_code → book_name` | Removes partial dependency from book junction |
| `REGISTRATION_TYPE` | `registration_code → registration_name` | Removes partial dependency from registration junction |
| `TAX_TYPE` | `tax_code → tax_name` | Removes partial dependency from tax junction |
| `ESTABLISHMENT_BOOK` | `(establishment_id, book_code) → no additional descriptive attribute` | Composite key identifies each selection |
| `ESTABLISHMENT_REGISTRATION` | `(establishment_id, registration_code) → no additional descriptive attribute` | Composite key identifies each selection |
| `ESTABLISHMENT_TAX` | `(establishment_id, tax_code) → no additional descriptive attribute` | Composite key identifies each selection |

## 9. Complete raw-field-to-target mapping (68 variables)

The mapping below accounts for every source variable. “Staging/audit” means the original source value is preserved for traceability, but it is not automatically copied into a normalized target column if it duplicates another representation or is unresolved.

| # | Source variable | Source meaning | Proposed target / treatment |
|---:|---|---|---|
| 1 | `q1_1` | Province | `PROVINCE.province_code`; verify against district mapping |
| 2 | `q1_2` | District | `ESTABLISHMENT.district_code` FK to `DISTRICT` |
| 3 | `q1_5_1` | Village type | `ESTABLISHMENT.village_type_code` |
| 4 | `q2` | Working place | `ESTABLISHMENT.working_place_code` |
| 5 | `q3` | Working status | `ESTABLISHMENT.working_status_code` |
| 6 | `q4_2` | Manager sex | `ESTABLISHMENT.manager_sex_code` |
| 7 | `q4_3` | Manager age | `ESTABLISHMENT.manager_age`; may also supply owner age when `q12 = 1` (owner is manager) |
| 8 | `q7` | Institutional sector | `ESTABLISHMENT.institutional_sector_code` |
| 9 | `q8` | Categories of mixed sector | `ESTABLISHMENT.mixed_sector_category_code` |
| 10 | `q9` | Nationality of owner | `ESTABLISHMENT.owner_nationality_code` |
| 11 | `q10` | Legal status | `ESTABLISHMENT.legal_status_code` |
| 12 | `q11` | Management separated from household | `ESTABLISHMENT.management_separated_flag` |
| 13 | `q12` | Owner is manager | `ESTABLISHMENT.owner_is_manager_flag` |
| 14 | `q13` | Sex of owner (conditional source field) | Owner-sex source/audit field; reconcile with `Owner_sex` |
| 15 | `Owner_age` | Owner age when separately reported | Owner-age source/audit field; for a combined owner-age attribute, use manager age `q4_3` when `q12 = 1`, and `Owner_age` when `q12 = 2`, after validation |
| 16 | `q15_1` | Regular accounts maintained | `ESTABLISHMENT.regular_accounts_flag` |
| 17 | `q15_2` | Compact accounting-book selections | Parse into `ESTABLISHMENT_BOOK` only after resolving code F and comparing indicators; preserve raw string in staging |
| 18 | `q15_2a` | Ledgers indicator | Reconciliation/audit against book code A |
| 19 | `q15_2b` | Journals indicator | Reconciliation/audit against book code B |
| 20 | `q15_2c` | Balance-sheet indicator | Reconciliation/audit against book code C |
| 21 | `q15_2d` | Income-statement indicator | Reconciliation/audit against book code D |
| 22 | `q15_2e` | Invoice indicator | Reconciliation/audit against book code E |
| 23 | `q16` | Establishment type | `ESTABLISHMENT.establishment_type_code` |
| 24 | `q17_2` | Number of branches including head office | `ESTABLISHMENT.branch_count`; preserve conditional missingness |
| 25 | `q17_3` | Workers in all branches including head office | `ESTABLISHMENT.branch_worker_total`; preserve conditional missingness |
| 26 | `Rwandan_male` | Male Rwandan staff | `EMPLOYMENT.rwandan_male` |
| 27 | `Rwandan_female` | Female Rwandan staff | `EMPLOYMENT.rwandan_female` |
| 28 | `Rwandan_workers` | Total Rwandan staff | `EMPLOYMENT.rwandan_total`; validate against 26 + 27 |
| 29 | `Foreign_male` | Male foreign staff | `EMPLOYMENT.foreign_male` |
| 30 | `Foreign_female` | Female foreign staff | `EMPLOYMENT.foreign_female` |
| 31 | `Foregner_workers` | Total foreign staff (source spelling retained in raw map) | `EMPLOYMENT.foreign_total`; validate against 29 + 30 |
| 32 | `Male_worker` | Total male staff | `EMPLOYMENT.male_total`; validate against sex totals |
| 33 | `Female_worker` | Total female staff | `EMPLOYMENT.female_total`; validate against sex totals |
| 34 | `Total_workers` | Total staff | `EMPLOYMENT.total_workers`; validate against 32 + 33 and nationality totals |
| 35 | `q20` | Annual total turnover in 2022 (category code) | `ESTABLISHMENT.turnover_category_code`; retain category, not an invented exact amount |
| 36 | `q21` | Current employed capital (category code) | `ESTABLISHMENT.capital_category_code`; retain category |
| 37 | `q22` | Compact registration selections | Staging/audit; reconcile against `q22a`–`q22z` before populating registration junction |
| 38 | `q22_other` | Other registration text | `ESTABLISHMENT_REGISTRATION.other_description` or linked other-detail record, after review |
| 39 | `q22a` | Sector registration indicator | Reconciliation/audit for registration code A |
| 40 | `q22b` | District registration indicator | Reconciliation/audit for registration code B |
| 41 | `q22c` | RCA registration indicator | Reconciliation/audit for registration code C |
| 42 | `q22d` | PSF registration indicator | Reconciliation/audit for registration code D |
| 43 | `q22e` | RGB registration indicator | Reconciliation/audit for registration code E |
| 44 | `q22f` | RSSB registration indicator | Reconciliation/audit for registration code F |
| 45 | `q22g` | RDB registration indicator | Reconciliation/audit for registration code G |
| 46 | `q22h` | RRA registration indicator | Reconciliation/audit for registration code H |
| 47 | `q22i` | Immigration and Emigration registration indicator | Reconciliation/audit for registration code I |
| 48 | `q22j` | Other registration indicator | Reconciliation/audit for registration code J |
| 49 | `q22z` | No registration indicator | Reconciliation/audit for registration code Z; mutually exclusive behavior to verify |
| 50 | `q23_1` | Foreign goods transactions | `ESTABLISHMENT.goods_transaction_code` |
| 51 | `q23_2` | Foreign services transactions | `ESTABLISHMENT.services_transaction_code` |
| 52 | `q24` | Compact tax selections | Staging/audit; reconcile against `q24a`–`q24z` before populating tax junction |
| 53 | `q24a` | VAT indicator | Reconciliation/audit for tax code A |
| 54 | `q24b` | TPR/PAYE indicator | Reconciliation/audit for tax code B |
| 55 | `q24c` | Income-tax indicator | Reconciliation/audit for tax code C |
| 56 | `q24d` | Excise-duties indicator | Reconciliation/audit for tax code D |
| 57 | `q24e` | Import-duties indicator | Reconciliation/audit for tax code E |
| 58 | `q24f` | Trading-license-tax indicator | Reconciliation/audit for tax code F |
| 59 | `q24g` | Rental-income-tax indicator | Reconciliation/audit for tax code G |
| 60 | `q24h` | Flat-tax indicator | Reconciliation/audit for tax code H |
| 61 | `q24z` | No-tax indicator | Reconciliation/audit for tax code Z; mutually exclusive behavior to verify |
| 62 | `q25` | Has TIN number | `ESTABLISHMENT.has_tin_flag`; 132 missing values must remain unknown, not be converted to No |
| 63 | `q6_1` | Major economic activity code | `ESTABLISHMENT.activity_code` FK to `ECONOMIC_ACTIVITY`; confirm exact code descriptions from source dictionary |
| 64 | `q5_2` | Year operation started | `ESTABLISHMENT.start_year` |
| 65 | `start_y` | Start-year group | Derived/source classification; preserve for audit and validate against `q5_2` |
| 66 | `Owner_sex` | Sex of owner (combined/derived field) | `ESTABLISHMENT.owner_sex_code`; compare to manager sex when owner is manager and `q13` otherwise |
| 67 | `size2` | Establishment size by worker count | `ESTABLISHMENT.size_category_code`; validate against `Total_workers` and source thresholds |
| 68 | `FI` | Formal/informal classification | `ESTABLISHMENT.formality_code`; retain NISR classification, do not infer it from one registration flag |

## 10. Data reconciliation findings that affect normalization

These are source-quality findings, not corrections:

1. **Accounting books:** `q15_2` contains a code F, but only A–E have detailed indicator columns. The compact code and detailed indicators differ in some records. Preserve both in staging; verify F and reconcile before loading the junction table.
2. **Registrations:** `q22` and the individual indicators `q22a`–`q22z` are two representations of the same multi-select response. A comparison of the selected letter sets finds substantial disagreement. Do not choose one representation silently. Keep raw fields and create a discrepancy report.
3. **Taxes:** `q24` and `q24a`–`q24z` also disagree in a smaller number of records. Preserve both until resolved.
4. **Owner sex and age:** `Owner_sex` appears to be a combined field. When `q12 = 1` (owner is manager), it should correspond to manager sex `q4_2`; when `q12 = 2`, it should correspond to `q13`. The inspected file showed 2 mismatches among 236,145 comparable owner-is-manager records and 0 mismatches among 4,849 comparable owner-is-not-manager records. For owner age, `q4_3` is manager age and may supply owner age when `q12 = 1`; `Owner_age` is the separately reported owner age when `q12 = 2`. Preserve both source fields and validate the combined logic before loading a single owner-age attribute.
5. **Employment arithmetic:** in the inspected file, all four arithmetic checks passed: Rwandan male + female = Rwandan total; foreign male + female = foreign total; male + female = total workers; Rwandan + foreign totals = total workers. This supports retaining the reported totals while adding validation constraints.
6. **Missing TIN field:** `q25` has 132 missing values. Missing is not equivalent to “No.”
7. **Branch fields:** `q17_2` and `q17_3` are sparsely populated. Their missingness may follow establishment-type/branch logic; do not replace missing with zero without confirming the questionnaire skip rules.
8. **Derived classifications:** `start_y`, `size2`, and `FI` should be retained as source classifications until their derivation rules are confirmed. Do not silently recompute them.

## 11. Final normalization summary

| Normal form | What changed | Dependency or issue addressed |
|---|---|---|
| UNF | Original wide record with multi-selection strings | Multiple selections stored in one field; duplicate representations |
| 1NF | Split book, registration and tax selections into one row per selected code | Atomic values and repeating groups |
| 2NF | Move code descriptions to separate lookup tables | Partial dependency of description on part of a composite key |
| 3NF | Separate province and district reference data; establishment references district | Transitive dependency: district determines province, province determines province name |




