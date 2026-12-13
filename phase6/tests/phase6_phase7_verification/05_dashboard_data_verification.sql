
/*
Project: Rwanda Establishment Distribution and Employment Analysis System
Student: Mouminat Kampire
Student ID: 28538
Group: C
Course: INSY 8311 – Database Development with PL/SQL

CONNECTION: ESTEMP_DASH_USER
Purpose: Verify dashboard access to reporting views and analytical data.
*/

-- 1. Confirm the connected dashboard user
SELECT USER AS connected_user
FROM dual;

-- 2. Check access to employment summary
SELECT COUNT(*) AS employment_records
FROM MOUMINAT_ADMIN.VW_EMPLOYMENT_SUMMARY;

-- 3. Check establishment and district totals
SELECT
    COUNT(*) AS total_establishments,
    COUNT(DISTINCT district_id) AS total_districts
FROM MOUMINAT_ADMIN.VW_ESTABLISHMENT_DETAILS;

-- 4. Top 15 districts by establishment count
SELECT
    district_name,
    COUNT(*) AS establishment_count
FROM MOUMINAT_ADMIN.VW_ESTABLISHMENT_DETAILS
WHERE district_name IS NOT NULL
GROUP BY district_name
ORDER BY establishment_count DESC
FETCH FIRST 15 ROWS ONLY;

-- 5. Establishments by economic activity
SELECT
    activity_name,
    COUNT(*) AS establishment_count
FROM MOUMINAT_ADMIN.VW_ESTABLISHMENT_DETAILS
GROUP BY activity_name
ORDER BY establishment_count DESC;

-- 6. Establishments by size category
SELECT
    size_category_code,
    COUNT(*) AS establishment_count
FROM MOUMINAT_ADMIN.VW_ESTABLISHMENT_DETAILS
GROUP BY size_category_code
ORDER BY size_category_code;

-- 7. Employment totals by category
SELECT
    SUM(rwandan_male) AS rwandan_male,
    SUM(rwandan_female) AS rwandan_female,
    SUM(foreign_male) AS foreign_male,
    SUM(foreign_female) AS foreign_female,
    SUM(total_workers) AS total_workers
FROM MOUMINAT_ADMIN.VW_EMPLOYMENT_SUMMARY;
