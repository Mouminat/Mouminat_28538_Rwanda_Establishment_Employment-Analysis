
/*
===============================================================================
PROJECT: Rwanda Establishment Distribution and Employment Analysis System
PHASE: IV - Tables, Data Loading and Validation
SCRIPT: 06_clean.sql
NAMES: Mouminat KAMPIRE
ID: 28538

PURPOSE:
Create a separate cleaned working table from the original NISR staging table.

SOURCE:
STG_NISR_ESTABLISHMENT

TARGET:
STG_NISR_ESTABLISHMENT_CLEAN

CLEANING RULES:
1. Preserve all original source columns.
2. Convert numeric source fields into Oracle NUMBER values.
3. Convert empty strings to NULL during numeric conversion.
4. Preserve missing values instead of replacing them with zero.
5. Apply age and non-negative count rules to derived numeric values.
6. Derive owner age using the ownership/management relationship.
7. Do not automatically delete duplicate source records.
8. Do not modify the original staging table.

IMPORTANT:
this script runed only once when creating the clean table.
===============================================================================
*/

SET SERVEROUTPUT ON;

PROMPT ============================================================
PROMPT PHASE IV: DATA CLEANING
PROMPT ============================================================

-- STEP 1: Create the cleaned working table.

PROMPT STEP 1: Creating cleaned working table...

CREATE TABLE STG_NISR_ESTABLISHMENT_CLEAN
TABLESPACE ESTEMP_DATA
AS
SELECT
    s.*,

    -- Geographic and economic activity codes
    TO_NUMBER(NULLIF(TRIM(s.Q1_2), '')
        DEFAULT NULL ON CONVERSION ERROR) AS C_DISTRICT_CODE,

    TO_NUMBER(NULLIF(TRIM(s.Q6_1), '')
        DEFAULT NULL ON CONVERSION ERROR) AS C_ACTIVITY_CODE,

    -- Manager age: retain only positive ages
    CASE
        WHEN TO_NUMBER(NULLIF(TRIM(s.Q4_3), '')
             DEFAULT NULL ON CONVERSION ERROR) > 0
        THEN TO_NUMBER(NULLIF(TRIM(s.Q4_3), '')
             DEFAULT NULL ON CONVERSION ERROR)
        ELSE NULL
    END AS C_MANAGER_AGE,

    -- Owner age depends on whether the owner is also the manager
    CASE
        WHEN TRIM(s.Q12) = '1'
         AND TO_NUMBER(NULLIF(TRIM(s.Q4_3), '')
             DEFAULT NULL ON CONVERSION ERROR) > 0
        THEN TO_NUMBER(NULLIF(TRIM(s.Q4_3), '')
             DEFAULT NULL ON CONVERSION ERROR)

        WHEN TRIM(s.Q12) = '2'
         AND TO_NUMBER(NULLIF(TRIM(s.OWNER_AGE), '')
             DEFAULT NULL ON CONVERSION ERROR) > 0
        THEN TO_NUMBER(NULLIF(TRIM(s.OWNER_AGE), '')
             DEFAULT NULL ON CONVERSION ERROR)

        ELSE NULL
    END AS C_OWNER_AGE,

    -- Branch information: negative values are not accepted
    CASE
        WHEN TO_NUMBER(NULLIF(TRIM(s.Q17_2), '')
             DEFAULT NULL ON CONVERSION ERROR) >= 0
        THEN TO_NUMBER(NULLIF(TRIM(s.Q17_2), '')
             DEFAULT NULL ON CONVERSION ERROR)
        ELSE NULL
    END AS C_BRANCH_COUNT,

    CASE
        WHEN TO_NUMBER(NULLIF(TRIM(s.Q17_3), '')
             DEFAULT NULL ON CONVERSION ERROR) >= 0
        THEN TO_NUMBER(NULLIF(TRIM(s.Q17_3), '')
             DEFAULT NULL ON CONVERSION ERROR)
        ELSE NULL
    END AS C_BRANCH_WORKER_TOTAL,

    -- Employment information
    CASE WHEN TO_NUMBER(NULLIF(TRIM(s.RWANDAN_MALE), '')
        DEFAULT NULL ON CONVERSION ERROR) >= 0
        THEN TO_NUMBER(NULLIF(TRIM(s.RWANDAN_MALE), '')
        DEFAULT NULL ON CONVERSION ERROR) END AS C_RWANDAN_MALE,

    CASE WHEN TO_NUMBER(NULLIF(TRIM(s.RWANDAN_FEMALE), '')
        DEFAULT NULL ON CONVERSION ERROR) >= 0
        THEN TO_NUMBER(NULLIF(TRIM(s.RWANDAN_FEMALE), '')
        DEFAULT NULL ON CONVERSION ERROR) END AS C_RWANDAN_FEMALE,

    CASE WHEN TO_NUMBER(NULLIF(TRIM(s.RWANDAN_WORKERS), '')
        DEFAULT NULL ON CONVERSION ERROR) >= 0
        THEN TO_NUMBER(NULLIF(TRIM(s.RWANDAN_WORKERS), '')
        DEFAULT NULL ON CONVERSION ERROR) END AS C_RWANDAN_TOTAL,

    CASE WHEN TO_NUMBER(NULLIF(TRIM(s.FOREIGN_MALE), '')
        DEFAULT NULL ON CONVERSION ERROR) >= 0
        THEN TO_NUMBER(NULLIF(TRIM(s.FOREIGN_MALE), '')
        DEFAULT NULL ON CONVERSION ERROR) END AS C_FOREIGN_MALE,

    CASE WHEN TO_NUMBER(NULLIF(TRIM(s.FOREIGN_FEMALE), '')
        DEFAULT NULL ON CONVERSION ERROR) >= 0
        THEN TO_NUMBER(NULLIF(TRIM(s.FOREIGN_FEMALE), '')
        DEFAULT NULL ON CONVERSION ERROR) END AS C_FOREIGN_FEMALE,

    CASE WHEN TO_NUMBER(NULLIF(TRIM(s.FOREGNER_WORKERS), '')
        DEFAULT NULL ON CONVERSION ERROR) >= 0
        THEN TO_NUMBER(NULLIF(TRIM(s.FOREGNER_WORKERS), '')
        DEFAULT NULL ON CONVERSION ERROR) END AS C_FOREIGN_TOTAL,

    CASE WHEN TO_NUMBER(NULLIF(TRIM(s.MALE_WORKER), '')
        DEFAULT NULL ON CONVERSION ERROR) >= 0
        THEN TO_NUMBER(NULLIF(TRIM(s.MALE_WORKER), '')
        DEFAULT NULL ON CONVERSION ERROR) END AS C_MALE_TOTAL,

    CASE WHEN TO_NUMBER(NULLIF(TRIM(s.FEMALE_WORKER), '')
        DEFAULT NULL ON CONVERSION ERROR) >= 0
        THEN TO_NUMBER(NULLIF(TRIM(s.FEMALE_WORKER), '')
        DEFAULT NULL ON CONVERSION ERROR) END AS C_FEMALE_TOTAL,

    CASE WHEN TO_NUMBER(NULLIF(TRIM(s.TOTAL_WORKERS), '')
        DEFAULT NULL ON CONVERSION ERROR) >= 0
        THEN TO_NUMBER(NULLIF(TRIM(s.TOTAL_WORKERS), '')
        DEFAULT NULL ON CONVERSION ERROR) END AS C_TOTAL_WORKERS,

    -- Establishment starting year
    TO_NUMBER(NULLIF(TRIM(s.Q5_2), '')
        DEFAULT NULL ON CONVERSION ERROR) AS C_START_YEAR

FROM STG_NISR_ESTABLISHMENT s;


-- STEP 2: Verify the number of records in the clean table.

PROMPT STEP 2: Checking cleaned record count...

SELECT
    (SELECT COUNT(*)
     FROM STG_NISR_ESTABLISHMENT) AS ORIGINAL_RECORDS,

    (SELECT COUNT(*)
     FROM STG_NISR_ESTABLISHMENT_CLEAN) AS CLEANED_RECORDS
FROM dual;


-- STEP 3: Check whether any district codes failed conversion.

PROMPT STEP 3: Checking district code conversion...

SELECT
    COUNT(*) AS total_records,
    COUNT(C_DISTRICT_CODE) AS converted_district_codes,
    COUNT(CASE
        WHEN NULLIF(TRIM(Q1_2), '') IS NOT NULL
         AND C_DISTRICT_CODE IS NULL
        THEN 1
    END) AS failed_conversions
FROM STG_NISR_ESTABLISHMENT_CLEAN;


-- STEP 4: Check activity code conversion.

PROMPT STEP 4: Checking activity code conversion...

SELECT
    COUNT(*) AS total_records,
    COUNT(C_ACTIVITY_CODE) AS converted_activity_codes,
    COUNT(CASE
        WHEN NULLIF(TRIM(Q6_1), '') IS NOT NULL
         AND C_ACTIVITY_CODE IS NULL
        THEN 1
    END) AS failed_conversions
FROM STG_NISR_ESTABLISHMENT_CLEAN;


-- STEP 5: Check ages and branch values.

PROMPT STEP 5: Checking age and branch information...

SELECT
    COUNT(C_MANAGER_AGE) AS valid_manager_ages,
    COUNT(C_OWNER_AGE) AS valid_owner_ages,
    COUNT(C_BRANCH_COUNT) AS valid_branch_counts,
    COUNT(C_BRANCH_WORKER_TOTAL) AS valid_branch_worker_totals
FROM STG_NISR_ESTABLISHMENT_CLEAN;


-- STEP 6: Check employment information.

PROMPT STEP 6: Checking employment values...

SELECT
    COUNT(C_TOTAL_WORKERS) AS records_with_total_workers,
    COUNT(C_RWANDAN_TOTAL) AS records_with_rwandan_workers,
    COUNT(C_FOREIGN_TOTAL) AS records_with_foreign_workers,
    COUNT(CASE
        WHEN C_TOTAL_WORKERS < 0
          OR C_RWANDAN_TOTAL < 0
          OR C_FOREIGN_TOTAL < 0
        THEN 1
    END) AS negative_worker_values
FROM STG_NISR_ESTABLISHMENT_CLEAN;


-- STEP 7: Check starting year conversion.

PROMPT STEP 7: Checking starting year...

SELECT
    COUNT(C_START_YEAR) AS records_with_start_year,
    MIN(C_START_YEAR) AS earliest_start_year,
    MAX(C_START_YEAR) AS latest_start_year
FROM STG_NISR_ESTABLISHMENT_CLEAN;


-- STEP 8: Check staging identifiers were preserved.

PROMPT STEP 8: Checking staging identifiers...

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT STG_ROW_ID) AS unique_staging_ids,
    MIN(STG_ROW_ID) AS first_staging_id,
    MAX(STG_ROW_ID) AS last_staging_id
FROM STG_NISR_ESTABLISHMENT_CLEAN;

PROMPT ============================================================
PROMPT DATA CLEANING AND VALIDATION COMPLETED
PROMPT ============================================================

/*
IMPORTANT DATA NOTES:

- The original staging table remains unchanged.
- The cleaned table retains the original 68 source variables.
- Numeric values are stored in additional C_ columns.
- Invalid or negative values in the selected numeric fields are
  represented as NULL in the corresponding cleaned columns.
- Original values remain available in the source columns for review.
- Missing values are not automatically replaced with zero.
- Starting years are preserved as reported, including unusual years.
- Questionnaire multi-response fields are retained for later
  reconciliation before loading junction tables.
- Exact duplicate source records are not automatically deleted.
*/
