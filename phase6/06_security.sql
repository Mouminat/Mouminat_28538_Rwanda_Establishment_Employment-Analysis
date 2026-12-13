-- INSY 8311 | Rwanda Establishment Distribution and Employment Analysis System
-- Student: Mouminat Kampire | ID: 28538 | Group: C
-- Schema: MOUMINAT_PROJECT | Oracle 21c XE

-- Least-privilege roles for read-only reporting and approved analytics.
-- Run as schema owner with CREATE ROLE privilege.
CREATE ROLE estemp_read_role;
CREATE ROLE estemp_analyst_role;

GRANT SELECT ON vw_establishment_details TO estemp_read_role;
GRANT SELECT ON vw_employment_summary TO estemp_read_role;
GRANT SELECT ON vw_establishment_registration TO estemp_read_role;
GRANT SELECT ON vw_establishment_tax TO estemp_read_role;

GRANT SELECT ON p5_district_snapshot TO estemp_analyst_role;
GRANT SELECT ON p5_activity_snapshot TO estemp_analyst_role;
GRANT EXECUTE ON pkg_establishment_reports TO estemp_analyst_role;
GRANT EXECUTE ON f_establishment_count TO estemp_analyst_role;
GRANT EXECUTE ON f_workers_by_district TO estemp_analyst_role;

-- No DML privileges on EMPLOYMENT are granted to these reporting roles.
-- Grant a role to a real database user only after that account exists and is approved:
-- GRANT estemp_read_role TO reporting_user;

-- Safe dynamic SQL example: typed bind variable, not concatenated user input.
CREATE OR REPLACE PROCEDURE p_safe_district_lookup(
 p_district_id IN district.district_id%TYPE,p_result OUT SYS_REFCURSOR
) IS
BEGIN
 IF p_district_id IS NULL THEN RAISE_APPLICATION_ERROR(-20120,'District ID is required.'); END IF;
 OPEN p_result FOR
  'SELECT establishment_id,district_id,activity_id FROM establishment WHERE district_id=:id'
  USING p_district_id;
EXCEPTION WHEN OTHERS THEN
 IF SQLCODE BETWEEN -20199 AND -20100 THEN RAISE; END IF;
 RAISE_APPLICATION_ERROR(-20121,'Safe lookup failed: '||SQLERRM);
END;
/
