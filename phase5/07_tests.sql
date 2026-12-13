-- INSY 8311 | Rwanda Establishment Distribution and Employment Analysis System
-- Student: Mouminat Kampire | ID: 28538 | Group: C
-- Schema: MOUMINAT_PROJECT | Oracle 21c XE

SET SERVEROUTPUT ON;
DECLARE l_rows NUMBER;
BEGIN
 p_refresh_district_snapshot(TRUNC(SYSDATE),l_rows);
 DBMS_OUTPUT.PUT_LINE('District snapshot rows='||l_rows);
 IF l_rows<>30 THEN RAISE_APPLICATION_ERROR(-20080,'Expected 30 districts.'); END IF;
 p_refresh_activity_snapshot(TRUNC(SYSDATE),l_rows);
 DBMS_OUTPUT.PUT_LINE('Activity snapshot rows='||l_rows);
 IF l_rows<>21 THEN RAISE_APPLICATION_ERROR(-20081,'Expected 21 activities.'); END IF;
END;
/

SELECT * FROM p5_run_log ORDER BY run_id;
SELECT * FROM p5_district_snapshot WHERE snapshot_date=TRUNC(SYSDATE)
ORDER BY province_name,establishment_count DESC;

SELECT district_id,district_name,
 f_establishment_count(district_id) establishment_count,
 f_workers_by_district(district_id) total_workers,
 f_district_establishment_pct(district_id) national_share_pct
FROM district WHERE district_id=(SELECT MIN(district_id) FROM district);

VARIABLE rc REFCURSOR;
DECLARE l_code province.province_code%TYPE;
BEGIN
 SELECT MIN(province_code) INTO l_code FROM province;
 pkg_establishment_reports.open_province_summary(l_code,:rc);
END;
/
PRINT rc;

VARIABLE rc2 REFCURSOR;
DECLARE l_code province.province_code%TYPE;
BEGIN
 SELECT MIN(province_code) INTO l_code FROM province;
 p_open_district_report(l_code,:rc2);
END;
/
PRINT rc2;

-- Optional negative test; uncomment to verify application error handling.
-- SELECT f_establishment_count(-999999) FROM dual;
