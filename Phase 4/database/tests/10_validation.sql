-- ============================================================
-- Student: Mouminat Kampire | ID: 28538 | Group: C
-- Project: Rwanda Establishment Distribution and Employment Analysis System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase IV - Final data and integrity validation (read-only)
-- Run as MOUMINAT_ADMIN in GRPC_28538_MOUMINAT_ESTEMP_DB.
-- This script does not modify project data.
-- ============================================================

PROMPT 1. Staging, clean staging and loaded-row counts
SELECT 'STG_NISR_ESTABLISHMENT' AS table_name, COUNT(*) AS row_count FROM stg_nisr_establishment
UNION ALL SELECT 'STG_NISR_ESTABLISHMENT_CLEAN', COUNT(*) FROM stg_nisr_establishment_clean
UNION ALL SELECT 'ESTABLISHMENT', COUNT(*) FROM establishment
UNION ALL SELECT 'EMPLOYMENT', COUNT(*) FROM employment
UNION ALL SELECT 'STG_ESTABLISHMENT_MAP', COUNT(*) FROM stg_establishment_map;

PROMPT 2. Reference table counts
SELECT 'PROVINCE' AS table_name, COUNT(*) AS row_count FROM province
UNION ALL SELECT 'DISTRICT', COUNT(*) FROM district
UNION ALL SELECT 'ECONOMIC_ACTIVITY', COUNT(*) FROM economic_activity
UNION ALL SELECT 'ACCOUNTING_BOOK', COUNT(*) FROM accounting_book
UNION ALL SELECT 'REGISTRATION_INSTITUTION', COUNT(*) FROM registration_institution
UNION ALL SELECT 'TAX_TYPE', COUNT(*) FROM tax_type
ORDER BY table_name;

PROMPT 3. Junction table counts
SELECT 'ESTABLISHMENT_ACCOUNTING_BOOK' AS table_name, COUNT(*) AS row_count FROM establishment_accounting_book
UNION ALL SELECT 'ESTABLISHMENT_REGISTRATION', COUNT(*) FROM establishment_registration
UNION ALL SELECT 'ESTABLISHMENT_TAX', COUNT(*) FROM establishment_tax;

PROMPT 4. Accounting-book selections by code
SELECT b.book_code, b.book_name, COUNT(*) AS selection_count
FROM establishment_accounting_book x
JOIN accounting_book b ON b.book_id = x.book_id
GROUP BY b.book_code, b.book_name
ORDER BY b.book_code;

PROMPT 5. Registration selections by code
SELECT r.institution_code, r.institution_name, COUNT(*) AS selection_count
FROM establishment_registration x
JOIN registration_institution r ON r.institution_id = x.institution_id
GROUP BY r.institution_code, r.institution_name
ORDER BY r.institution_code;

PROMPT 6. Tax selections by code
SELECT t.tax_code, t.tax_name, COUNT(*) AS selection_count
FROM establishment_tax x
JOIN tax_type t ON t.tax_type_id = x.tax_type_id
GROUP BY t.tax_code, t.tax_name
ORDER BY t.tax_code;

PROMPT 7. Orphan checks: every result should be 0
SELECT 'DISTRICT_WITHOUT_PROVINCE' AS test_name, COUNT(*) AS failures
FROM district d LEFT JOIN province p ON p.province_id = d.province_id WHERE p.province_id IS NULL
UNION ALL SELECT 'ESTABLISHMENT_WITHOUT_DISTRICT', COUNT(*)
FROM establishment e LEFT JOIN district d ON d.district_id = e.district_id WHERE d.district_id IS NULL
UNION ALL SELECT 'ESTABLISHMENT_WITHOUT_ACTIVITY_PARENT', COUNT(*)
FROM establishment e LEFT JOIN economic_activity a ON a.activity_id = e.activity_id
WHERE e.activity_id IS NOT NULL AND a.activity_id IS NULL
UNION ALL SELECT 'EMPLOYMENT_WITHOUT_ESTABLISHMENT', COUNT(*)
FROM employment x LEFT JOIN establishment e ON e.establishment_id = x.establishment_id WHERE e.establishment_id IS NULL
UNION ALL SELECT 'ACCOUNTING_BOOK_JUNCTION_ORPHANS', COUNT(*)
FROM establishment_accounting_book x
LEFT JOIN establishment e ON e.establishment_id = x.establishment_id
LEFT JOIN accounting_book b ON b.book_id = x.book_id
WHERE e.establishment_id IS NULL OR b.book_id IS NULL
UNION ALL SELECT 'REGISTRATION_JUNCTION_ORPHANS', COUNT(*)
FROM establishment_registration x
LEFT JOIN establishment e ON e.establishment_id = x.establishment_id
LEFT JOIN registration_institution r ON r.institution_id = x.institution_id
WHERE e.establishment_id IS NULL OR r.institution_id IS NULL
UNION ALL SELECT 'TAX_JUNCTION_ORPHANS', COUNT(*)
FROM establishment_tax x
LEFT JOIN establishment e ON e.establishment_id = x.establishment_id
LEFT JOIN tax_type t ON t.tax_type_id = x.tax_type_id
WHERE e.establishment_id IS NULL OR t.tax_type_id IS NULL;

PROMPT 8. Employment arithmetic checks: every result should be 0
SELECT 'RWANDAN_TOTAL_MISMATCH' AS test_name, COUNT(*) AS failures
FROM employment
WHERE rwandan_total IS NOT NULL AND rwandan_male IS NOT NULL AND rwandan_female IS NOT NULL
  AND rwandan_total <> rwandan_male + rwandan_female
UNION ALL SELECT 'FOREIGN_TOTAL_MISMATCH', COUNT(*)
FROM employment
WHERE foreign_total IS NOT NULL AND foreign_male IS NOT NULL AND foreign_female IS NOT NULL
  AND foreign_total <> foreign_male + foreign_female
UNION ALL SELECT 'SEX_TOTAL_MISMATCH', COUNT(*)
FROM employment
WHERE total_workers IS NOT NULL AND male_total IS NOT NULL AND female_total IS NOT NULL
  AND total_workers <> male_total + female_total
UNION ALL SELECT 'NATIONALITY_TOTAL_MISMATCH', COUNT(*)
FROM employment
WHERE total_workers IS NOT NULL AND rwandan_total IS NOT NULL AND foreign_total IS NOT NULL
  AND total_workers <> rwandan_total + foreign_total;

PROMPT 9. Constraint state: every row should be ENABLED and VALIDATED
SELECT constraint_name, table_name, constraint_type, status, validated
FROM user_constraints
WHERE table_name IN (
  'PROVINCE','DISTRICT','ECONOMIC_ACTIVITY','ESTABLISHMENT','EMPLOYMENT',
  'ACCOUNTING_BOOK','ESTABLISHMENT_ACCOUNTING_BOOK',
  'REGISTRATION_INSTITUTION','ESTABLISHMENT_REGISTRATION',
  'TAX_TYPE','ESTABLISHMENT_TAX'
)
AND (status <> 'ENABLED' OR validated <> 'VALIDATED')
ORDER BY table_name, constraint_name;

PROMPT 10. View validity: expected four VALID views
SELECT object_name, status
FROM user_objects
WHERE object_type = 'VIEW'
  AND object_name IN (
    'VW_ESTABLISHMENT_DETAILS','VW_EMPLOYMENT_SUMMARY',
    'VW_ESTABLISHMENT_REGISTRATION','VW_ESTABLISHMENT_TAX'
  )
ORDER BY object_name;

PROMPT 11. Query examples: joins, GROUP BY, subquery, and views
-- Join + GROUP BY: establishments by province and district
SELECT p.province_name, d.district_name, COUNT(*) AS establishment_count
FROM establishment e
JOIN district d ON d.district_id = e.district_id
JOIN province p ON p.province_id = d.province_id
GROUP BY p.province_name, d.district_name
ORDER BY p.province_name, establishment_count DESC;

-- GROUP BY: workers by economic activity
SELECT a.activity_name, SUM(em.total_workers) AS workers
FROM employment em
JOIN establishment e ON e.establishment_id = em.establishment_id
LEFT JOIN economic_activity a ON a.activity_id = e.activity_id
GROUP BY a.activity_name
ORDER BY workers DESC NULLS LAST;

-- Subquery: districts with establishment counts above the national district average
SELECT district_name, establishment_count
FROM (
  SELECT d.district_name, COUNT(*) AS establishment_count
  FROM establishment e JOIN district d ON d.district_id = e.district_id
  GROUP BY d.district_name
)
WHERE establishment_count > (
  SELECT AVG(district_count)
  FROM (
    SELECT COUNT(*) AS district_count
    FROM establishment
    GROUP BY district_id
  )
)
ORDER BY establishment_count DESC;

-- View test: employment summary
SELECT * FROM vw_employment_summary FETCH FIRST 20 ROWS ONLY;

PROMPT 12. Index validity
SELECT index_name, table_name, uniqueness, tablespace_name, status
FROM user_indexes
WHERE index_name IN (
  'IX_ESTABLISHMENT_DISTRICT','IX_ESTABLISHMENT_ACTIVITY',
  'IX_EAB_BOOK','IX_ER_INSTITUTION','IX_ET_TAX_TYPE'
)
ORDER BY index_name;
