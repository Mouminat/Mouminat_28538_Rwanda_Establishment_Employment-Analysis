-- ============================================================
-- Phase IV: Load Final Project Tables
-- Project: Rwanda Establishment Distribution and Employment
-- Analysis System
-- Purpose: Load province reference data
-- ============================================================

PROMPT Loading province reference data...

MERGE INTO province p
USING (
    SELECT 1 AS province_code, 'Kigali' AS province_name FROM dual
    UNION ALL
    SELECT 2, 'South' FROM dual
    UNION ALL
    SELECT 3, 'West' FROM dual
    UNION ALL
    SELECT 4, 'North' FROM dual
    UNION ALL
    SELECT 5, 'East' FROM dual
) src
ON (p.province_code = src.province_code)
WHEN NOT MATCHED THEN
    INSERT (province_code, province_name)
    VALUES (src.province_code, src.province_name);

COMMIT;

PROMPT Province loading completed.

SELECT province_id, province_code, province_name
FROM province
ORDER BY province_code;

-- Step 2 — Load all 30 districts

PROMPT Loading district reference data...

MERGE INTO district d
USING (
    SELECT 11 district_code, 'Nyarugenge' district_name, 1 province_code FROM dual
    UNION ALL SELECT 12, 'Gasabo', 1 FROM dual
    UNION ALL SELECT 13, 'Kicukiro', 1 FROM dual

    UNION ALL SELECT 21, 'Nyanza', 2 FROM dual
    UNION ALL SELECT 22, 'Gisagara', 2 FROM dual
    UNION ALL SELECT 23, 'Nyaruguru', 2 FROM dual
    UNION ALL SELECT 24, 'Huye', 2 FROM dual
    UNION ALL SELECT 25, 'Nyamagabe', 2 FROM dual
    UNION ALL SELECT 26, 'Ruhango', 2 FROM dual
    UNION ALL SELECT 27, 'Muhanga', 2 FROM dual
    UNION ALL SELECT 28, 'Kamonyi', 2 FROM dual

    UNION ALL SELECT 31, 'Karongi', 3 FROM dual
    UNION ALL SELECT 32, 'Rutsiro', 3 FROM dual
    UNION ALL SELECT 33, 'Rubavu', 3 FROM dual
    UNION ALL SELECT 34, 'Nyabihu', 3 FROM dual
    UNION ALL SELECT 35, 'Ngororero', 3 FROM dual
    UNION ALL SELECT 36, 'Rusizi', 3 FROM dual
    UNION ALL SELECT 37, 'Nyamasheke', 3 FROM dual

    UNION ALL SELECT 41, 'Rulindo', 4 FROM dual
    UNION ALL SELECT 42, 'Gakenke', 4 FROM dual
    UNION ALL SELECT 43, 'Musanze', 4 FROM dual
    UNION ALL SELECT 44, 'Burera', 4 FROM dual
    UNION ALL SELECT 45, 'Gicumbi', 4 FROM dual

    UNION ALL SELECT 51, 'Rwamagana', 5 FROM dual
    UNION ALL SELECT 52, 'Nyagatare', 5 FROM dual
    UNION ALL SELECT 53, 'Gatsibo', 5 FROM dual
    UNION ALL SELECT 54, 'Kayonza', 5 FROM dual
    UNION ALL SELECT 55, 'Kirehe', 5 FROM dual
    UNION ALL SELECT 56, 'Ngoma', 5 FROM dual
    UNION ALL SELECT 57, 'Bugesera', 5 FROM dual
) src
ON (d.district_code = src.district_code)

WHEN NOT MATCHED THEN
    INSERT (
        district_code,
        district_name,
        province_id
    )
    VALUES (
        src.district_code,
        src.district_name,
        (SELECT p.province_id
         FROM province p
         WHERE p.province_code = src.province_code)
    );

COMMIT;

PROMPT District loading completed.

SELECT
    p.province_name,
    d.district_code,
    d.district_name
FROM district d
JOIN province p
    ON d.province_id = p.province_id
ORDER BY d.district_code;


-- Step 3 — Load economic activity reference data


PROMPT Loading economic activity reference data...

MERGE INTO economic_activity e
USING (
    SELECT 1 activity_code, 'Agriculture, Forestry and Fishing' activity_name FROM dual
    UNION ALL SELECT 2, 'Mining And Quarrying' FROM dual
    UNION ALL SELECT 3, 'Manufacturing' FROM dual
    UNION ALL SELECT 4, 'Electricity, gas, steam and air conditioning supply' FROM dual
    UNION ALL SELECT 5, 'Water supply; sewerage, waste management and remediation activities' FROM dual
    UNION ALL SELECT 6, 'Construction' FROM dual
    UNION ALL SELECT 7, 'Wholesale And Retail Trade; Repair Of Motor Vehicles And Motorcycles' FROM dual
    UNION ALL SELECT 8, 'Transportation And Storage' FROM dual
    UNION ALL SELECT 9, 'Accommodation And Food Service Activities' FROM dual
    UNION ALL SELECT 10, 'Information And Communication' FROM dual
    UNION ALL SELECT 11, 'Financial And Insurance Activities' FROM dual
    UNION ALL SELECT 12, 'Real Estate Activities' FROM dual
    UNION ALL SELECT 13, 'Professional, Scientific And Technical Activities' FROM dual
    UNION ALL SELECT 14, 'Administrative And Support Service Activities' FROM dual
    UNION ALL SELECT 15, 'Public Administration And Defence; Compulsory Social Security' FROM dual
    UNION ALL SELECT 16, 'Education' FROM dual
    UNION ALL SELECT 17, 'Human Health And Social Work Activities' FROM dual
    UNION ALL SELECT 18, 'Arts, Entertainment And Recreation' FROM dual
    UNION ALL SELECT 19, 'Other Service Activities' FROM dual
    UNION ALL SELECT 20, 'Activities Of Households As Employers; Undifferentiated Goods And Services Producing Activities Of Households For Own Use' FROM dual
    UNION ALL SELECT 21, 'Activities Of Extraterritorial Organizations And Bodies' FROM dual
) src
ON (e.activity_code = src.activity_code)

WHEN NOT MATCHED THEN
    INSERT (activity_code, activity_name)
    VALUES (src.activity_code, src.activity_name);

COMMIT;

PROMPT Economic activity loading completed.

SELECT
    activity_code,
    activity_name
FROM economic_activity
ORDER BY activity_code;

---- economic activity section ----


-- ============================================================
-- 4.1 LOAD ACCOUNTING BOOK REFERENCE DATA
-- ============================================================

PROMPT Loading accounting book reference data...

MERGE INTO accounting_book b
USING (
    SELECT 'A' book_code, 'Ledgers' book_name FROM dual
    UNION ALL SELECT 'B', 'Journals' FROM dual
    UNION ALL SELECT 'C', 'Balance sheet' FROM dual
    UNION ALL SELECT 'D', 'Income statement (Profit and loss account)' FROM dual
    UNION ALL SELECT 'E', 'Invoice' FROM dual
) src
ON (b.book_code = src.book_code)
WHEN NOT MATCHED THEN
    INSERT (book_code, book_name)
    VALUES (src.book_code, src.book_name);

COMMIT;


-- ============================================================
-- 4.2 LOAD REGISTRATION INSTITUTION REFERENCE DATA
-- ============================================================

PROMPT Loading registration institution reference data...

MERGE INTO registration_institution r
USING (
    SELECT 'A' institution_code, 'Sector' institution_name FROM dual
    UNION ALL SELECT 'B', 'District' FROM dual
    UNION ALL SELECT 'C', 'Rwanda Cooperative Agency (RCA)' FROM dual
    UNION ALL SELECT 'D', 'Private Sector Federation (PSF)' FROM dual
    UNION ALL SELECT 'E', 'Rwanda Governance Board (RGB)' FROM dual
    UNION ALL SELECT 'F', 'Rwanda Social Security Board (RSSB)' FROM dual
    UNION ALL SELECT 'G', 'Rwanda Development Board (RDB)' FROM dual
    UNION ALL SELECT 'H', 'Rwanda Revenue Authority (RRA)' FROM dual
    UNION ALL SELECT 'I', 'Directorate of Immigration and Emigration' FROM dual
    UNION ALL SELECT 'J', 'Other' FROM dual
    UNION ALL SELECT 'Z', 'No registration' FROM dual
) src
ON (r.institution_code = src.institution_code)
WHEN NOT MATCHED THEN
    INSERT (institution_code, institution_name)
    VALUES (src.institution_code, src.institution_name);

COMMIT;


-- ============================================================
-- 4.3 LOAD TAX TYPE REFERENCE DATA
-- ============================================================

PROMPT Loading tax type reference data...

MERGE INTO tax_type t
USING (
    SELECT 'A' tax_code, 'VAT' tax_name FROM dual
    UNION ALL SELECT 'B', 'TPR/PAYE' FROM dual
    UNION ALL SELECT 'C', 'Income tax' FROM dual
    UNION ALL SELECT 'D', 'Excise duties tax' FROM dual
    UNION ALL SELECT 'E', 'Import duties tax' FROM dual
    UNION ALL SELECT 'F', 'Trading license tax' FROM dual
    UNION ALL SELECT 'G', 'Rental income tax' FROM dual
    UNION ALL SELECT 'H', 'Flat tax' FROM dual
    UNION ALL SELECT 'Z', 'No tax' FROM dual
) src
ON (t.tax_code = src.tax_code)
WHEN NOT MATCHED THEN
    INSERT (tax_code, tax_name)
    VALUES (src.tax_code, src.tax_name);

COMMIT;


-- ============================================================
-- 4.4 VERIFY REFERENCE DATA
-- ============================================================

PROMPT Verifying accounting books...

SELECT * FROM accounting_book ORDER BY book_code;

PROMPT Verifying registration institutions...

SELECT * FROM registration_institution ORDER BY institution_code;

PROMPT Verifying tax types...

SELECT * FROM tax_type ORDER BY tax_code;


--- 1. Confirm the six tables


SELECT 'PROVINCE' AS reference_table, COUNT(*) AS total_rows
FROM province
UNION ALL
SELECT 'DISTRICT', COUNT(*) FROM district
UNION ALL
SELECT 'ECONOMIC_ACTIVITY', COUNT(*) FROM economic_activity
UNION ALL
SELECT 'ACCOUNTING_BOOK', COUNT(*) FROM accounting_book
UNION ALL
SELECT 'REGISTRATION_INSTITUTION', COUNT(*) FROM registration_institution
UNION ALL
SELECT 'TAX_TYPE', COUNT(*) FROM tax_type;


-- ============================================================
-- ETL SUPPORT: STAGING TO ESTABLISHMENT ID MAPPING
-- Purpose: Preserve the link between each raw source row
--          and its generated establishment_id.
-- ============================================================

CREATE TABLE STG_ESTABLISHMENT_MAP (
    STG_ROW_ID NUMBER NOT NULL,
    ESTABLISHMENT_ID NUMBER(10) NOT NULL,

    CONSTRAINT PK_STG_ESTABLISHMENT_MAP
        PRIMARY KEY (STG_ROW_ID),

    CONSTRAINT UQ_STG_ESTABLISHMENT_MAP
        UNIQUE (ESTABLISHMENT_ID),

    CONSTRAINT FK_STG_MAP_SOURCE
        FOREIGN KEY (STG_ROW_ID)
        REFERENCES STG_NISR_ESTABLISHMENT (STG_ROW_ID),

    CONSTRAINT FK_STG_MAP_ESTABLISHMENT
        FOREIGN KEY (ESTABLISHMENT_ID)
        REFERENCES ESTABLISHMENT (ESTABLISHMENT_ID)
)
TABLESPACE ESTEMP_DATA;



-- ============================================================
-- STEP 8: PRE-LOAD VALIDATION
-- Purpose: Confirm staging records match reference data
-- ============================================================

PROMPT Checking staging records before final loading...

-- 1. Total staging records
SELECT COUNT(*) AS total_staging_records
FROM stg_nisr_establishment;

-- 2. Check district codes
SELECT
    COUNT(*) AS total_records,
    COUNT(d.district_id) AS valid_districts,
    COUNT(*) - COUNT(d.district_id) AS unmatched_districts
FROM stg_nisr_establishment s
LEFT JOIN district d
    ON d.district_code =
       TO_NUMBER(NULLIF(TRIM(s.q1_2), '')
                 DEFAULT NULL ON CONVERSION ERROR);

-- 3. Check economic activity codes
SELECT
    COUNT(*) AS total_records,
    COUNT(e.activity_id) AS valid_activity_codes,
    COUNT(
        CASE
            WHEN NULLIF(TRIM(s.q6_1), '') IS NOT NULL
             AND e.activity_id IS NULL
            THEN 1
        END
    ) AS unmatched_activity_codes,
    COUNT(
        CASE
            WHEN NULLIF(TRIM(s.q6_1), '') IS NULL
            THEN 1
        END
    ) AS missing_activity_codes
FROM stg_nisr_establishment s
LEFT JOIN economic_activity e
    ON e.activity_code =
       TO_NUMBER(NULLIF(TRIM(s.q6_1), '')
                 DEFAULT NULL ON CONVERSION ERROR);

PROMPT Pre-load validation completed.


SELECT COUNT(*) AS total_staging_records
FROM stg_nisr_establishment;

SELECT
    COUNT(*) AS total_records,
    COUNT(d.district_id) AS valid_districts,
    COUNT(*) - COUNT(d.district_id) AS unmatched_districts
FROM stg_nisr_establishment s
LEFT JOIN district d
    ON d.district_code =
       TO_NUMBER(NULLIF(TRIM(s.q1_2), '')
                 DEFAULT NULL ON CONVERSION ERROR);


SELECT
    COUNT(*) AS total_records,
    COUNT(e.activity_id) AS valid_activity_codes,
    COUNT(
        CASE
            WHEN NULLIF(TRIM(s.q6_1), '') IS NOT NULL
             AND e.activity_id IS NULL
            THEN 1
        END
    ) AS unmatched_activity_codes,
    COUNT(
        CASE
            WHEN NULLIF(TRIM(s.q6_1), '') IS NULL
            THEN 1
        END
    ) AS missing_activity_codes
FROM stg_nisr_establishment s
LEFT JOIN economic_activity e
    ON e.activity_code =
       TO_NUMBER(NULLIF(TRIM(s.q6_1), '')
                 DEFAULT NULL ON CONVERSION ERROR);