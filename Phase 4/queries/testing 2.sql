SELECT
    object_name AS view_name,
    status
FROM user_objects
WHERE object_type = 'VIEW'
ORDER BY object_name;

SELECT 'VW_EMPLOYMENT_SUMMARY' AS view_name, COUNT(*) AS total_rows
FROM VW_EMPLOYMENT_SUMMARY
UNION ALL
SELECT 'VW_ESTABLISHMENT_DETAILS', COUNT(*)
FROM VW_ESTABLISHMENT_DETAILS
UNION ALL
SELECT 'VW_ESTABLISHMENT_REGISTRATION', COUNT(*)
FROM VW_ESTABLISHMENT_REGISTRATION
UNION ALL
SELECT 'VW_ESTABLISHMENT_TAX', COUNT(*)
FROM VW_ESTABLISHMENT_TAX;




SELECT 'RAW STAGING' AS table_name, COUNT(*) AS total_rows
FROM STG_NISR_ESTABLISHMENT
UNION ALL
SELECT 'CLEAN STAGING', COUNT(*)
FROM STG_NISR_ESTABLISHMENT_CLEAN
UNION ALL
SELECT 'ESTABLISHMENT', COUNT(*)
FROM ESTABLISHMENT
UNION ALL
SELECT 'EMPLOYMENT', COUNT(*)
FROM EMPLOYMENT
UNION ALL
SELECT 'ACCOUNTING BOOK', COUNT(*)
FROM ESTABLISHMENT_ACCOUNTING_BOOK
UNION ALL
SELECT 'REGISTRATION', COUNT(*)
FROM ESTABLISHMENT_REGISTRATION
UNION ALL
SELECT 'TAX', COUNT(*)
FROM ESTABLISHMENT_TAX;

SELECT 'PROVINCE' AS table_name, COUNT(*) AS total_rows FROM PROVINCE
UNION ALL
SELECT 'DISTRICT', COUNT(*) FROM DISTRICT
UNION ALL
SELECT 'ECONOMIC_ACTIVITY', COUNT(*) FROM ECONOMIC_ACTIVITY
UNION ALL
SELECT 'ACCOUNTING_BOOK', COUNT(*) FROM ACCOUNTING_BOOK
UNION ALL
SELECT 'REGISTRATION_INSTITUTION', COUNT(*) FROM REGISTRATION_INSTITUTION
UNION ALL
SELECT 'TAX_TYPE', COUNT(*) FROM TAX_TYPE;

SELECT b.book_code, b.book_name, COUNT(*) AS selections
FROM establishment_accounting_book eab
JOIN accounting_book b ON b.book_id = eab.book_id
GROUP BY b.book_code, b.book_name
ORDER BY b.book_code;


SELECT table_name, column_name
FROM user_tab_columns
WHERE table_name IN (
    'ESTABLISHMENT_REGISTRATION',
    'REGISTRATION_INSTITUTION',
    'ESTABLISHMENT_TAX',
    'TAX_TYPE'
)
ORDER BY table_name, column_id;


--- reistration selection

SELECT ri.institution_code,
       ri.institution_name,
       COUNT(*) AS selections
FROM establishment_registration er
JOIN registration_institution ri
  ON ri.institution_id = er.institution_id
GROUP BY ri.institution_code, ri.institution_name
ORDER BY ri.institution_code;

---tax check

SELECT tt.tax_code,
       tt.tax_name,
       COUNT(*) AS selections
FROM establishment_tax et
JOIN tax_type tt
  ON tt.tax_type_id = et.tax_type_id
GROUP BY tt.tax_code, tt.tax_name
ORDER BY tt.tax_code;