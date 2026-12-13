-- ============================================================
-- Student: Mouminat Kampire | ID: 28538 | Group: C
-- Project: Rwanda Establishment Distribution and Employment Analysis System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase IV - Demonstration queries: joins, GROUP BY, subqueries and views
-- Run as MOUMINAT_ADMIN in GRPC_28538_MOUMINAT_ESTEMP_DB.
-- Read-only queries; no data is changed.
-- ============================================================

-- 1. JOIN: establishment, district, province and activity
SELECT e.establishment_id, p.province_name, d.district_name,
       a.activity_name, e.size_category_code
FROM establishment e
JOIN district d ON d.district_id = e.district_id
JOIN province p ON p.province_id = d.province_id
LEFT JOIN economic_activity a ON a.activity_id = e.activity_id
FETCH FIRST 50 ROWS ONLY;

-- 2. GROUP BY: establishments per district
SELECT p.province_name, d.district_name, COUNT(*) AS establishment_count
FROM establishment e
JOIN district d ON d.district_id = e.district_id
JOIN province p ON p.province_id = d.province_id
GROUP BY p.province_name, d.district_name
ORDER BY establishment_count DESC;

-- 3. GROUP BY: employment by economic activity
SELECT a.activity_name, COUNT(*) AS establishment_records,
       SUM(em.total_workers) AS total_workers
FROM employment em
JOIN establishment e ON e.establishment_id = em.establishment_id
LEFT JOIN economic_activity a ON a.activity_id = e.activity_id
GROUP BY a.activity_name
ORDER BY total_workers DESC NULLS LAST;

-- 4. SUBQUERY: districts above average establishment count
SELECT district_name, establishment_count
FROM (
  SELECT d.district_name, COUNT(*) AS establishment_count
  FROM establishment e JOIN district d ON d.district_id = e.district_id
  GROUP BY d.district_name
)
WHERE establishment_count > (
  SELECT AVG(district_count)
  FROM (SELECT COUNT(*) AS district_count FROM establishment GROUP BY district_id)
)
ORDER BY establishment_count DESC;

-- 5. VIEW: establishment details
SELECT * FROM vw_establishment_details FETCH FIRST 50 ROWS ONLY;

-- 6. VIEW: employment summary
SELECT * FROM vw_employment_summary FETCH FIRST 50 ROWS ONLY;

-- 7. VIEW: registration options
SELECT institution_code, institution_name, COUNT(*) AS selections
FROM vw_establishment_registration
GROUP BY institution_code, institution_name
ORDER BY selections DESC;

-- 8. VIEW: tax options
SELECT tax_code, tax_name, COUNT(*) AS selections
FROM vw_establishment_tax
GROUP BY tax_code, tax_name
ORDER BY selections DESC;
