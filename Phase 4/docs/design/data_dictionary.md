# DATA DICTIONARY
## Rwanda Establishment Distribution and Employment Analysis System

**Course:** INSY 8311 – Database Development with PL/SQL  
**Academic year:** 2026–2027  
**Student:** Mouminat Kampire  
**Student ID:** 28538  
**Group:** C  
**Source dataset:** NISR Rwanda Establishment Census 2023  
**Source file:** `data-rwa-nisr-ec-2023v2.dta`  
**Database:** Oracle Database 21c XE  
**Schema:** `MOUMINAT_ADMIN`  
**Design stage:** Phase IV – Tables, Data Loading and Validation

---

## 1. Purpose and scope

This document defines the physical data dictionary for the Rwanda Establishment Distribution and Employment Analysis System. It describes the purpose of each table and every column, including its Oracle data type, size, nullability, key or constraint, and reason for inclusion.

The system organizes selected NISR Establishment Census 2023 microdata for analysis of establishment distribution, economic activities, and employment. It is an analytical database. It is not a business-registration or licensing transaction system.

The design retains the 11 entities in the project's final ERD. The table definitions in this document must be used consistently in the ERD, SQL scripts, data-loading scripts, tests, and reports.

### Important source-data limitation

The inspected source file contains 269,326 rows and 68 variables. The NISR catalogue separately reports 269,194 cases. These counts must not be treated as identical. The source file has no confirmed unique establishment identifier. Therefore, `establishment_id` is a generated internal surrogate key for an imported source row. It is not an official NISR establishment ID and does not prove that two source rows represent different real-world businesses.

The original source file must remain unchanged. Data cleaning and transformations must be performed on a working copy or staging table.

---

## 2. Key and constraint notation

| Notation | Meaning |
|---|---|
| PK | Primary Key; uniquely identifies a row |
| FK | Foreign Key; references a key in another table |
| UQ | Unique constraint; prevents duplicate values or combinations |
| NN | NOT NULL; requires a value |
| CK | Check constraint; restricts permitted values |
| IDENTITY | Oracle-generated numeric identifier |
| NULL | Value may be unknown, missing, or not applicable |

**Null-value rule:** a missing source value must not automatically be converted to zero, `No`, or an empty string. Missing, zero, and a negative response have different meanings.

---

## 3. Table overview

| No. | Table | Purpose |
|---:|---|---|
| 1 | `PROVINCE` | Stores province reference information |
| 2 | `DISTRICT` | Stores district reference information and its province |
| 3 | `ECONOMIC_ACTIVITY` | Stores major economic activity classifications |
| 4 | `ESTABLISHMENT` | Stores the single-valued characteristics of each imported establishment record |
| 5 | `EMPLOYMENT` | Stores employment counts associated with an establishment |
| 6 | `ACCOUNTING_BOOK` | Stores accounting-book options |
| 7 | `ESTABLISHMENT_ACCOUNTING_BOOK` | Connects establishments with accounting books |
| 8 | `REGISTRATION_INSTITUTION` | Stores registration institution/category options |
| 9 | `ESTABLISHMENT_REGISTRATION` | Connects establishments with registration options |
| 10 | `TAX_TYPE` | Stores tax-type options |
| 11 | `ESTABLISHMENT_TAX` | Connects establishments with tax types |

---

# 4. Detailed table definitions

## 4.1 PROVINCE

**Purpose:** Stores Rwanda's province reference records. It provides a consistent geographical classification for districts.

**Normalization and design justification:** Province information is separated from `DISTRICT` so that a province name is stored once rather than repeated for every district. `province_id` is a generated surrogate primary key. The original NISR province code is retained as a unique alternate key so source records can be mapped reliably.

| Column | Oracle data type | NULL? | Key / constraint | Why / description |
|---|---|---|---|---|
| `province_id` | NUMBER(3) | No | PK, IDENTITY | Generated internal identifier for each province. It provides a stable database key independent of the source coding system. |
| `province_code` | NUMBER(2) | No | UQ | Original NISR province code from source variable `q1_1`. It supports traceability and accurate mapping from the source data. |
| `province_name` | VARCHAR2(50) | No | NN, UQ | Official name of the province. It is stored once and used when displaying geographical reports. |

**Reference values to load:**

| `province_code` | `province_name` |
|---:|---|
| 1 | Kigali |
| 2 | South |
| 3 | West |
| 4 | North |
| 5 | East |

## 4.2 DISTRICT

**Purpose:** Stores Rwanda's district reference records and identifies the province to which each district belongs.

**Normalization and design justification:** Districts are stored separately from establishments to avoid repeating district names. `province_id` represents the one-to-many relationship from province to district. `district_id` is a generated surrogate key, while `district_code` preserves the original NISR code.

| Column | Oracle data type | NULL? | Key / constraint | Why / description |
|---|---|---|---|---|
| `district_id` | NUMBER(3) | No | PK, IDENTITY | Generated internal identifier for each district. It is the primary key referenced by establishment records. |
| `district_code` | NUMBER(3) | No | UQ | Original NISR district code from source variable `q1_2`. It allows source records to be matched to the correct district. |
| `district_name` | VARCHAR2(60) | No | NN | Official district name represented by the source district code. |
| `province_id` | NUMBER(3) | No | FK → `PROVINCE.province_id` | Identifies the province containing the district. It ensures each district is associated with a valid province. |

**Additional constraint:** `UNIQUE (province_id, district_name)` prevents the same district name from being entered more than once within one province. The source district code is also unique.

## 4.3 ECONOMIC_ACTIVITY

**Purpose:** Stores the major economic activity classifications used to categorize establishments.

**Normalization and design justification:** Activity descriptions are stored once in this reference table instead of being repeated in every establishment row. `activity_id` is a generated surrogate primary key. `activity_code` retains the original NISR code from `q6_1`.

| Column | Oracle data type | NULL? | Key / constraint | Why / description |
|---|---|---|---|---|
| `activity_id` | NUMBER(5) | No | PK, IDENTITY | Generated internal identifier for an economic activity classification. |
| `activity_code` | NUMBER(5) | No | UQ | Original major economic activity code from source variable `q6_1`. It supports source-to-database mapping. |
| `activity_name` | VARCHAR2(200) | No | NN | Official description of the economic activity. It makes reports understandable without displaying only numeric codes. |

**Source limitation:** Activity descriptions must be loaded from the authoritative NISR/ISIC classification. Descriptions must not be invented from the numeric codes.

## 4.4 ESTABLISHMENT

**Purpose:** Stores the single-valued characteristics of each imported establishment census record. It links the record to its district and major economic activity. Employment counts and multi-selection answers are stored in their related tables.

**Normalization and design justification:** This is the central entity. Its generated surrogate key identifies each imported source row because the source does not provide a confirmed unique establishment identifier. Province is not repeated here because it can be obtained through `DISTRICT`. Economic activity is referenced through `activity_id`, rather than storing its description repeatedly.

| Column | Oracle data type | NULL? | Key / constraint | Why / description |
|---|---|---|---|---|
| `establishment_id` | NUMBER(10) | No | PK, IDENTITY | Generated internal identifier for an imported source record. It is not an official NISR establishment identifier. |
| `district_id` | NUMBER(3) | No | FK → `DISTRICT.district_id` | Identifies the district associated with the establishment record. It supports district and province analysis. |
| `activity_id` | NUMBER(5) | Yes | FK → `ECONOMIC_ACTIVITY.activity_id`, ON DELETE SET NULL | Identifies the major economic activity. It is nullable so an establishment record can be retained if its classification is unavailable or a reference classification is deliberately retired. |
| `village_type_code` | VARCHAR2(10) | Yes | — | Stores the source urban/rural or village-type response from `q1_5_1`. The original code is retained until the exact source code labels are applied. |
| `working_place_code` | VARCHAR2(10) | Yes | — | Stores the working-place response from `q2`. It preserves the establishment's reported working-place category. |
| `working_status_code` | VARCHAR2(10) | Yes | — | Stores the working-status response from `q3`. It preserves the source classification. |
| `manager_sex_code` | VARCHAR2(10) | Yes | — | Stores the manager's sex code from `q4_2`. It supports analysis of manager characteristics without assuming unverified code meanings. |
| `manager_age` | NUMBER(3) | Yes | CK: value is positive when present | Stores the manager's age from `q4_3`. It is nullable because the source question may be unanswered or not applicable. |
| `institutional_sector_code` | VARCHAR2(10) | Yes | — | Stores the institutional-sector response from `q7`. It preserves the source classification for sector analysis. |
| `mixed_sector_category_code` | VARCHAR2(10) | Yes | — | Stores the mixed-sector category from `q8` when applicable. |
| `owner_nationality_code` | VARCHAR2(10) | Yes | — | Stores the owner's nationality code from `q9`. It preserves the reported category. |
| `legal_status_code` | VARCHAR2(10) | Yes | — | Stores the legal-status code from `q10`. It supports comparison of establishments by legal status. |
| `management_separated_flag` | VARCHAR2(10) | Yes | — | Stores the source response from `q11` about whether management is separated from the household. The source code is retained rather than assuming a Y/N mapping. |
| `owner_is_manager_flag` | VARCHAR2(10) | Yes | — | Stores the source response from `q12` indicating whether the owner is also the manager. It helps interpret owner and manager details. |
| `owner_sex_code` | VARCHAR2(10) | Yes | — | Stores the combined owner-sex classification from `Owner_sex`. It must be checked against `q4_2` or `q13` according to the questionnaire routing. |
| `owner_age` | NUMBER(3) | Yes | CK: value is positive when present | Stores the validated owner age. Use manager age `q4_3` when the owner is the manager and the separately reported `Owner_age` when the owner is not the manager, after source validation. |
| `regular_accounts_flag` | VARCHAR2(10) | Yes | — | Stores the response from `q15_1` indicating whether regular accounts are maintained. |
| `establishment_type_code` | VARCHAR2(10) | Yes | — | Stores the establishment type from `q16`, such as head office, single unit, branch, or sub-branch. |
| `branch_count` | NUMBER(8,0) | Yes | CK: value ≥ 0 when present | Stores the number of branches, including the head office, from `q17_2`. Missing values are preserved because the question may be conditional. |
| `branch_worker_total` | NUMBER(8,0) | Yes | CK: value ≥ 0 when present | Stores the reported number of workers across branches, including the head office, from `q17_3`. |
| `turnover_category_code` | VARCHAR2(10) | Yes | — | Stores the 2022 annual turnover category from `q20`. This is a category code, not an exact monetary amount. |
| `capital_category_code` | VARCHAR2(10) | Yes | — | Stores the current employed-capital category from `q21`. It preserves the reported category rather than inventing an exact amount. |
| `goods_transaction_code` | VARCHAR2(10) | Yes | — | Stores the response code concerning foreign-goods transactions from `q23_1`. |
| `services_transaction_code` | VARCHAR2(10) | Yes | — | Stores the response code concerning foreign-services transactions from `q23_2`. |
| `has_tin_flag` | VARCHAR2(10) | Yes | — | Stores the response from `q25` about whether the establishment has a TIN. Missing source values remain unknown and must not be converted to No. |
| `start_year` | NUMBER(4) | Yes | — | Stores the year the establishment started operating from `q5_2`. It is nullable because the source response may be missing. Its valid range will be checked against the source data during cleaning rather than imposing an unverified year limit. |
| `start_year_group` | VARCHAR2(10) | Yes | — | Stores the source start-year group classification from `start_y`. It is retained for traceability and validation against `start_year`. |
| `size_category_code` | VARCHAR2(10) | Yes | — | Stores the source establishment-size classification from `size2`. The source classification is retained until its thresholds are confirmed. |
| `formality_code` | VARCHAR2(10) | Yes | CK: source values limited to documented categories after codebook confirmation | Stores the NISR formal/informal classification from `FI`. It must not be inferred from a registration indicator alone. |

**Important implementation notes:**

1. The `activity_id` column is nullable to support the selected `ON DELETE SET NULL` rule. The establishment record itself is retained if an activity reference is removed.
2. Do not replace missing branch counts, ages, TIN responses, or category codes with zero or No.
3. The raw fields `q13` and `Owner_age` must remain in staging/audit data so the combined owner attributes can be validated.
4. The raw compact selection fields and their detailed indicators must remain in staging/audit data until discrepancies are reconciled.
5. The valid range for `start_year` must be established from the source questionnaire and observed values during cleaning. Do not impose an arbitrary year limit.

## 4.5 EMPLOYMENT

**Purpose:** Stores the employment measures associated with an establishment record, categorized by nationality and sex.

**Normalization and design justification:** Employment is separated as a one-to-zero-or-one extension of `ESTABLISHMENT`. This keeps the employment measures together and allows the establishment record to be retained even if employment data is missing. `establishment_id` is both the primary key and foreign key, which enforces at most one employment record per establishment.

| Column | Oracle data type | NULL? | Key / constraint | Why / description |
|---|---|---|---|---|
| `establishment_id` | NUMBER(10) | No | PK, FK → `ESTABLISHMENT.establishment_id`, ON DELETE CASCADE | Identifies the establishment whose employment figures are stored. It is the primary key so an establishment can have at most one employment record. |
| `rwandan_male` | NUMBER(8,0) | Yes | CK: value ≥ 0 when present | Number of male Rwandan workers; source `Rwandan_male`. |
| `rwandan_female` | NUMBER(8,0) | Yes | CK: value ≥ 0 when present | Number of female Rwandan workers; source `Rwandan_female`. |
| `rwandan_total` | NUMBER(8,0) | Yes | CK: value ≥ 0 when present | Reported total Rwandan workers; source `Rwandan_workers`. Retained for comparison with the component counts. |
| `foreign_male` | NUMBER(8,0) | Yes | CK: value ≥ 0 when present | Number of male foreign workers; source `Foreign_male`. |
| `foreign_female` | NUMBER(8,0) | Yes | CK: value ≥ 0 when present | Number of female foreign workers; source `Foreign_female`. |
| `foreign_total` | NUMBER(8,0) | Yes | CK: value ≥ 0 when present | Reported total foreign workers; source `Foregner_workers` (source spelling retained in the mapping). |
| `male_total` | NUMBER(8,0) | Yes | CK: value ≥ 0 when present | Reported total male workers; source `Male_worker`. |
| `female_total` | NUMBER(8,0) | Yes | CK: value ≥ 0 when present | Reported total female workers; source `Female_worker`. |
| `total_workers` | NUMBER(8,0) | Yes | CK: value ≥ 0 when present | Reported total workers; source `Total_workers`. It is the main measure for employment summaries. |

**Employment validation rules:** retain the source-reported totals and test the following relationships during cleaning and validation:

- `rwandan_male + rwandan_female = rwandan_total`
- `foreign_male + foreign_female = foreign_total`
- `male_total + female_total = total_workers`
- `rwandan_total + foreign_total = total_workers`

These are cross-column validation rules. They should be tested with SQL validation queries. Do not silently replace source-reported totals with calculated values.

## 4.6 ACCOUNTING_BOOK

**Purpose:** Stores the accounting-book options that may be selected by an establishment.

**Normalization and design justification:** The book description is stored once in this reference table. The many-to-many relationship with establishments is resolved by `ESTABLISHMENT_ACCOUNTING_BOOK`. A unique source code prevents duplicate book categories.

| Column | Oracle data type | NULL? | Key / constraint | Why / description |
|---|---|---|---|---|
| `book_id` | NUMBER(5) | No | PK, IDENTITY | Generated internal identifier for an accounting-book option. |
| `book_code` | VARCHAR2(2) | No | UQ | Original selection code used to identify the accounting-book option. |
| `book_name` | VARCHAR2(100) | No | NN, UQ | Description of the accounting-book option, used in readable reports. |

**Known detailed source indicators:**

| Code | Description | Source indicator |
|:---:|---|---|
| A | Ledgers | `q15_2a` |
| B | Journals | `q15_2b` |
| C | Balance sheet | `q15_2c` |
| D | Income statement (Profit and loss account) | `q15_2d` |
| E | Invoice | `q15_2e` |
| F | Other | No separate detailed indicator; confirmed by the NISR questionnaire |

**Source-quality and loading rule:** The NISR questionnaire defines option F as “Other”. The compact field `q15_2` is therefore used to load A–F, including F. The detailed indicators cover only A–E and must not be used to discard F. The raw compact and detailed fields remain preserved in staging.

## 4.7 ESTABLISHMENT_ACCOUNTING_BOOK

**Purpose:** Connects establishments with the accounting-book options they reported using.

**Normalization and design justification:** An establishment may use multiple accounting-book types, and one accounting-book type may be used by many establishments. This junction table resolves the many-to-many relationship and avoids storing multiple book codes in one establishment column.

| Column | Oracle data type | NULL? | Key / constraint | Why / description |
|---|---|---|---|---|
| `establishment_id` | NUMBER(10) | No | PK part, FK → `ESTABLISHMENT.establishment_id`, ON DELETE CASCADE | Identifies the establishment associated with the selected accounting book. The cascade removes the selection if its establishment record is deleted. |
| `book_id` | NUMBER(5) | No | PK part, FK → `ACCOUNTING_BOOK.book_id`, NO ACTION | Identifies the selected accounting-book option. The referenced option cannot be deleted while selection records still use it. |

**Composite primary key:** (`establishment_id`, `book_id`).

The composite primary key prevents the same accounting-book option from being recorded more than once for the same establishment.

## 4.8 REGISTRATION_INSTITUTION

**Purpose:** Stores the institution or registration-category options that an establishment may report.

**Normalization and design justification:** Registration option names are stored once rather than repeated in establishment records. The unique source code allows the multi-selection responses to be mapped to the correct reference row.

| Column | Oracle data type | NULL? | Key / constraint | Why / description |
|---|---|---|---|---|
| `institution_id` | NUMBER(5) | No | PK, IDENTITY | Generated internal identifier for a registration institution/category. |
| `institution_code` | VARCHAR2(2) | No | UQ | Original selection code from the registration response. It links the reference option to the source data. |
| `institution_name` | VARCHAR2(120) | No | NN, UQ | Name of the registration institution or category, used in readable reports. |

**Known detailed source indicators:**

| Code | Description | Source indicator |
|:---:|---|---|
| A | Sector | `q22a` |
| B | District | `q22b` |
| C | Rwanda Cooperative Agency (RCA) | `q22c` |
| D | Private Sector Federation (PSF) | `q22d` |
| E | Rwanda Governance Board (RGB) | `q22e` |
| F | Rwanda Social Security Board (RSSB) | `q22f` |
| G | Rwanda Development Board (RDB) | `q22g` |
| H | Rwanda Revenue Authority (RRA) | `q22h` |
| I | Directorate of Immigration and Emigration | `q22i` |
| J | Other | `q22j` |
| Z | No registration | `q22z` |

**Source-quality and loading rule:** `q22` and detailed flags `q22a`–`q22j` disagree materially. The junction table was loaded from the detailed A–J indicators; the compact field is preserved unchanged in staging. The observed `q22z` flag had no positive records, so no Z rows were loaded. This is a documented reconciliation choice, not a claim that the two source representations agree.

## 4.9 ESTABLISHMENT_REGISTRATION

**Purpose:** Connects establishment records with the registration institutions or categories they reported.

**Normalization and design justification:** An establishment may report several registration categories, and each category may be reported by many establishments. This junction table resolves the many-to-many relationship. The optional `other_description` stores the text supplied for the “Other” response.

| Column | Oracle data type | NULL? | Key / constraint | Why / description |
|---|---|---|---|---|
| `establishment_id` | NUMBER(10) | No | PK part, FK → `ESTABLISHMENT.establishment_id`, ON DELETE CASCADE | Identifies the establishment associated with the registration response. The selection is removed if the establishment record is deleted. |
| `institution_id` | NUMBER(5) | No | PK part, FK → `REGISTRATION_INSTITUTION.institution_id`, NO ACTION | Identifies the selected registration category. The reference category cannot be deleted while it is used by a selection. |
| `other_description` | VARCHAR2(500) | Yes | — | Stores the additional text supplied when the “Other” option is selected; source `q22_other`. It is optional because it is only relevant to that response. |

**Composite primary key:** (`establishment_id`, `institution_id`).

The composite key prevents the same registration option from being recorded more than once for the same establishment. The original `q22_other` value must also be retained in staging for traceability.

## 4.10 TAX_TYPE

**Purpose:** Stores the tax types that an establishment may report paying.

**Normalization and design justification:** Tax descriptions are stored once in this reference table. The many-to-many relationship between establishments and tax types is resolved by `ESTABLISHMENT_TAX`.

| Column | Oracle data type | NULL? | Key / constraint | Why / description |
|---|---|---|---|---|
| `tax_type_id` | NUMBER(5) | No | PK, IDENTITY | Generated internal identifier for each tax type. |
| `tax_code` | VARCHAR2(2) | No | UQ | Original tax selection code from the source dataset. |
| `tax_name` | VARCHAR2(120) | No | NN, UQ | Name of the tax type, used in reports and analysis. |

**Known detailed source indicators:**

| Code | Description | Source indicator |
|:---:|---|---|
| A | VAT | `q24a` |
| B | TPR/PAYE | `q24b` |
| C | Income tax | `q24c` |
| D | Excise duties tax | `q24d` |
| E | Import duties tax | `q24e` |
| F | Trading license tax | `q24f` |
| G | Rental income tax | `q24g` |
| H | Flat tax | `q24h` |
| Z | No tax | `q24z` |

**Source-quality and loading rule:** `q24` and detailed flags `q24a`–`q24h` have small count discrepancies. The junction table was loaded from the detailed A–H indicators, preserving the compact field unchanged in staging. There were 101,128 positive Z (“No tax”) flags; five records also had at least one positive A–H flag. For those five conflicting records, the positive detailed tax selection was retained and Z was excluded. Z was loaded only where no A–H flag was positive. This avoids representing the same record as both paying a tax and paying no tax.

## 4.11 ESTABLISHMENT_TAX

**Purpose:** Connects establishment records with the tax types they reported.

**Normalization and design justification:** An establishment may report multiple tax types, and each tax type may be reported by many establishments. This junction table resolves the many-to-many relationship without repeating tax names or storing multiple tax codes in one field.

| Column | Oracle data type | NULL? | Key / constraint | Why / description |
|---|---|---|---|---|
| `establishment_id` | NUMBER(10) | No | PK part, FK → `ESTABLISHMENT.establishment_id`, ON DELETE CASCADE | Identifies the establishment reporting the tax type. The association is removed if the establishment record is deleted. |
| `tax_type_id` | NUMBER(5) | No | PK part, FK → `TAX_TYPE.tax_type_id`, NO ACTION | Identifies the reported tax type. The tax reference cannot be deleted while a selection still uses it. |

**Composite primary key:** (`establishment_id`, `tax_type_id`).

The composite primary key prevents the same tax type from being recorded more than once for the same establishment.

---

# 5. Normalization and 3NF justification

The design separates repeating groups, reference descriptions, and independent entities so that the tables satisfy the principles of Third Normal Form (3NF).

## 5.1 First Normal Form (1NF)

**Rule:** Each column stores one atomic value. A row must not contain repeating groups or multiple selections packed into one field.

The source contains compact multi-selection fields such as `q15_2` (accounting books), `q22` (registration selections), and `q24` (tax selections). These values can contain several selection codes in one field.

**Design decision:** The selections are represented as separate rows in:
- `ESTABLISHMENT_ACCOUNTING_BOOK`
- `ESTABLISHMENT_REGISTRATION`
- `ESTABLISHMENT_TAX`

This allows each selected option to be stored and queried separately.

## 5.2 Second Normal Form (2NF)

**Rule:** The table must be in 1NF, and every non-key attribute must depend on the whole primary key, not only part of a composite key.

For example, if `book_name` were stored in `ESTABLISHMENT_ACCOUNTING_BOOK`, it would depend only on `book_id`, not on the complete composite key (`establishment_id`, `book_id`).

**Design decision:** Book names are stored in `ACCOUNTING_BOOK`. The junction table stores only the two key columns. The same approach is used for registration institutions and tax types.

## 5.3 Third Normal Form (3NF)

**Rule:** The table must be in 2NF, and non-key attributes must not depend on other non-key attributes.

For example:
- `district_id` determines the district details and its `province_id`.
- `province_id` determines the province name.

If province names were stored in every establishment row, they would be transitively dependent on the establishment through the district.

**Design decision:** Province details are stored in `PROVINCE`, district details in `DISTRICT`, and establishments reference the district. Economic activity descriptions, book descriptions, registration descriptions, and tax descriptions are also stored in their own reference tables.

## 5.4 Surrogate and composite key decisions

| Table | Primary key choice | Reason |
|---|---|---|
| `PROVINCE` | Surrogate `province_id` | Provides a stable internal key while preserving the original NISR code as a unique alternate key. |
| `DISTRICT` | Surrogate `district_id` | Separates internal identity from the source district code. |
| `ECONOMIC_ACTIVITY` | Surrogate `activity_id` | Provides a stable key for activity descriptions while preserving the source code. |
| `ESTABLISHMENT` | Surrogate `establishment_id` | The source has no confirmed unique establishment identifier. |
| `EMPLOYMENT` | `establishment_id` as PK and FK | Enforces at most one employment record for each establishment. |
| `ACCOUNTING_BOOK` | Surrogate `book_id` | Separates internal identity from the source selection code. |
| `ESTABLISHMENT_ACCOUNTING_BOOK` | Composite (`establishment_id`, `book_id`) | A selection is uniquely identified by its establishment and book option. |
| `REGISTRATION_INSTITUTION` | Surrogate `institution_id` | Separates internal identity from the source selection code. |
| `ESTABLISHMENT_REGISTRATION` | Composite (`establishment_id`, `institution_id`) | A selection is uniquely identified by its establishment and registration option. |
| `TAX_TYPE` | Surrogate `tax_type_id` | Separates internal identity from the source selection code. |
| `ESTABLISHMENT_TAX` | Composite (`establishment_id`, `tax_type_id`) | A selection is uniquely identified by its establishment and tax option. |

`EMPLOYMENT` is a thematic one-to-one extension of `ESTABLISHMENT`. It is not claimed to be a mandatory normalization split; it is used to keep employment measures logically grouped.

---

# 6. Foreign-key delete and update decision table

Oracle supports `ON DELETE CASCADE` and `ON DELETE SET NULL`. If no delete clause is written, Oracle uses the default behavior: the parent delete is rejected when dependent child rows exist. Oracle does not support `ON UPDATE CASCADE`.

The following decisions cover every foreign key in this design.

| Constraint name | Child table | Parent table | Delete rule | What happens to child rows | Why this rule is used |
|---|---|---|---|---|---|
| `fk_district_province` | `DISTRICT` | `PROVINCE` | NO ACTION | Deleting a province is rejected while districts still reference it. | A province must not be removed while its districts remain in the database. |
| `fk_establishment_district` | `ESTABLISHMENT` | `DISTRICT` | NO ACTION | Deleting a district is rejected while establishment records reference it. | Historical establishment location data must not be lost accidentally. |
| `fk_establishment_activity` | `ESTABLISHMENT` | `ECONOMIC_ACTIVITY` | ON DELETE SET NULL | If an activity reference is deleted, the related `activity_id` values in establishments become NULL. The establishment records remain. | The census record should be retained even if an activity classification is retired or removed. The FK column is nullable for this reason. |
| `fk_employment_establishment` | `EMPLOYMENT` | `ESTABLISHMENT` | ON DELETE CASCADE | The employment row is deleted when its establishment row is deleted. | Employment measures cannot exist independently of the establishment record to which they belong. |
| `fk_eab_establishment` | `ESTABLISHMENT_ACCOUNTING_BOOK` | `ESTABLISHMENT` | ON DELETE CASCADE | The establishment's accounting-book selection rows are deleted when the establishment is deleted. | A selection cannot exist without its establishment. |
| `fk_eab_book` | `ESTABLISHMENT_ACCOUNTING_BOOK` | `ACCOUNTING_BOOK` | NO ACTION | Deleting a book option is rejected while it is used by establishment selections. | Preserves the meaning of existing accounting-book selections. |
| `fk_er_establishment` | `ESTABLISHMENT_REGISTRATION` | `ESTABLISHMENT` | ON DELETE CASCADE | The establishment's registration selection rows are deleted when the establishment is deleted. | A registration selection cannot exist without its establishment record. |
| `fk_er_institution` | `ESTABLISHMENT_REGISTRATION` | `REGISTRATION_INSTITUTION` | NO ACTION | Deleting an institution option is rejected while it is referenced by selections. | Prevents existing registration selections from losing their meaning. |
| `fk_et_establishment` | `ESTABLISHMENT_TAX` | `ESTABLISHMENT` | ON DELETE CASCADE | The establishment's tax selection rows are deleted when the establishment is deleted. | A tax selection cannot exist without its establishment record. |
| `fk_et_tax_type` | `ESTABLISHMENT_TAX` | `TAX_TYPE` | NO ACTION | Deleting a tax option is rejected while it is referenced by selections. | Preserves the meaning of existing tax selections. |

### 6.1 How ON UPDATE is handled in Oracle

Oracle does not support `ON UPDATE CASCADE`. The database therefore uses generated surrogate primary keys that should remain stable and should not normally be changed.

If a source code or descriptive value changes, update the relevant reference row while keeping its internal primary key unchanged. If a primary-key correction is unavoidable, perform the required parent and child changes in a controlled transaction, with constraints managed carefully and the result validated before commit.

`NO ACTION` is the default Oracle behavior. Do not write `ON DELETE RESTRICT`; Oracle does not support that keyword.

---

# 7. General integrity and validation rules

The following rules must be implemented and tested in the SQL scripts where appropriate.

| Rule | Table / columns | Validation purpose |
|---|---|---|
| Primary keys are unique and not null | All tables | Prevents duplicate or unidentified records. |
| Province code is unique | `PROVINCE.province_code` | Prevents duplicate source province codes. |
| District code is unique | `DISTRICT.district_code` | Prevents duplicate source district codes. |
| District name is unique within a province | `DISTRICT.province_id`, `district_name` | Prevents duplicate district names within the same province. |
| Activity code is unique | `ECONOMIC_ACTIVITY.activity_code` | Prevents duplicate activity classifications. |
| Reference option codes are unique | `book_code`, `institution_code`, `tax_code` | Prevents duplicate lookup options. |
| Employment counts are non-negative | All numeric columns in `EMPLOYMENT` | Prevents impossible negative worker counts. |
| Branch counts are non-negative | `branch_count`, `branch_worker_total` | Prevents negative branch or worker counts. |
| Ages are positive when present | `manager_age`, `owner_age` | Rejects zero or negative ages while allowing missing values. |
| Start year is within the documented range | `start_year` | Rejects invalid years after the source values have been checked. |
| Foreign keys are valid | All FK columns | Prevents child records from referencing missing parent rows. |
| Composite keys are unique | All three junction tables | Prevents duplicate selections for the same establishment. |
| Employment totals reconcile | `EMPLOYMENT` | Checks reported totals against their component values during validation. |

**Constraint implementation note:** Check constraints involving source response codes must use only values confirmed by the official source codebook. Do not guess numeric or text response meanings. Before enabling and validating a check constraint on source data, run a query to identify any existing rows that would violate it.

---

# 8. Source-data mapping and reconciliation

The original source contains 68 variables. The companion Phase II document `docs/design/normalization.md` provides the complete variable-by-variable mapping, including fields that must remain in staging for traceability.

The following source-quality findings affect the loading process. The counts below are the verified results of the implemented load and must be retained in the project evidence:

1. **Accounting books:** The NISR questionnaire defines `q15_2` code F as “Other”. The compact `q15_2` field was used to load A–F; the detailed flags cover only A–E. The resulting accounting-book junction contains 76,866 selections, including 1,366 F selections.
2. **Registrations:** Compact `q22` and detailed flags `q22a`–`q22j` disagree materially. The registration junction was loaded from the detailed A–J flags and contains 858,296 selections. The compact source field remains preserved. No positive `q22z` records were observed.
3. **Taxes:** Compact `q24` and detailed flags `q24a`–`q24h` have small count discrepancies. The tax junction was loaded from detailed flags and contains 340,492 selections: 239,369 A–H selections plus 101,123 exclusive Z selections. Five records had both Z and an A–H flag; their A–H selections were retained and Z was excluded.
4. **Owner sex and age:** The combined owner fields must be checked against the questionnaire routing. Do not overwrite the original source values.
5. **Employment totals:** The inspected data passed the four arithmetic checks listed in the EMPLOYMENT section. Repeat those checks during the final load.
6. **Missing TIN responses:** The source has 132 missing values in `q25`. These must remain unknown, not be converted to No.
7. **Branch fields:** `q17_2` and `q17_3` are conditional in the questionnaire. Do not automatically replace missing values with zero.
8. **Derived categories:** `start_y`, `size2`, and `FI` must be retained as source classifications until their definitions and derivation rules are confirmed.

---

# 9. Implementation consistency requirements

The following items must match across the final ERD, this data dictionary, and the SQL scripts:

- Table names and column names.
- Primary keys and composite primary keys.
- Foreign-key relationships and cardinality.
- Nullable and mandatory columns.
- Unique and check constraints.
- Foreign-key delete rules.
- Identity-generated surrogate keys.
- Tablespace placement.

The Phase IV SQL deliverables will be organized using the lecturer's required names:

```text
database/
├── ddl/
│   ├── 01_create_tables.sql
│   ├── 02_constraints.sql
│   ├── 03_indexes.sql
│   └── 04_views.sql
├── dml/
│   ├── 05_staging_load.sql
│   ├── 06_clean.sql
│   └── 07_load_tables.sql
└── tests/
    ├── 08_constraint_tests.sql
    ├── 09_cascade_tests.sql
    └── 10_validation.sql

docs/
└── design/
    ├── erd.png
    ├── erd.drawio
    └── data_dictionary.md
```

All SQL scripts must begin with a comment header containing the student's name, student ID, group, and project name. The tables must be created in the Phase III data tablespace, and indexes must be created in the Phase III index tablespace.

---

**End of Data Dictionary**
