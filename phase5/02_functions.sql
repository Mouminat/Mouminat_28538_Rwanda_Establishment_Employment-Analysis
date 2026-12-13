-- INSY 8311 | Rwanda Establishment Distribution and Employment Analysis System
-- Student: Mouminat Kampire | ID: 28538 | Group: C
-- Schema: MOUMINAT_PROJECT | Oracle 21c XE

CREATE OR REPLACE FUNCTION f_establishment_count(p_district_id IN district.district_id%TYPE)
RETURN NUMBER IS
 l_count NUMBER;
 l_exists NUMBER;
BEGIN
 IF p_district_id IS NULL THEN RAISE_APPLICATION_ERROR(-20051,'District ID is required.'); END IF;
 SELECT COUNT(*) INTO l_exists FROM district WHERE district_id=p_district_id;
 IF l_exists=0 THEN RAISE_APPLICATION_ERROR(-20052,'District does not exist.'); END IF;
 SELECT COUNT(*) INTO l_count FROM establishment WHERE district_id=p_district_id;
 RETURN l_count;
EXCEPTION WHEN OTHERS THEN
 IF SQLCODE BETWEEN -20099 AND -20000 THEN RAISE; END IF;
 RAISE_APPLICATION_ERROR(-20053,'Establishment count failed: '||SQLERRM);
END;
/

CREATE OR REPLACE FUNCTION f_workers_by_district(p_district_id IN district.district_id%TYPE)
RETURN NUMBER IS
 l_total NUMBER;
 l_exists NUMBER;
BEGIN
 IF p_district_id IS NULL THEN RAISE_APPLICATION_ERROR(-20054,'District ID is required.'); END IF;
 SELECT COUNT(*) INTO l_exists FROM district WHERE district_id=p_district_id;
 IF l_exists=0 THEN RAISE_APPLICATION_ERROR(-20055,'District does not exist.'); END IF;
 SELECT NVL(SUM(NVL(em.total_workers,0)),0) INTO l_total
 FROM establishment e LEFT JOIN employment em ON em.establishment_id=e.establishment_id
 WHERE e.district_id=p_district_id;
 RETURN l_total;
EXCEPTION WHEN OTHERS THEN
 IF SQLCODE BETWEEN -20099 AND -20000 THEN RAISE; END IF;
 RAISE_APPLICATION_ERROR(-20056,'Worker total failed: '||SQLERRM);
END;
/

CREATE OR REPLACE FUNCTION f_district_establishment_pct(p_district_id IN district.district_id%TYPE)
RETURN NUMBER IS
 l_district NUMBER;
 l_all NUMBER;
 l_exists NUMBER;
BEGIN
 IF p_district_id IS NULL THEN RAISE_APPLICATION_ERROR(-20057,'District ID is required.'); END IF;
 SELECT COUNT(*) INTO l_exists FROM district WHERE district_id=p_district_id;
 IF l_exists=0 THEN RAISE_APPLICATION_ERROR(-20058,'District does not exist.'); END IF;
 SELECT COUNT(*) INTO l_district FROM establishment WHERE district_id=p_district_id;
 SELECT COUNT(*) INTO l_all FROM establishment;
 IF l_all=0 THEN RETURN 0; END IF;
 RETURN ROUND(100*l_district/l_all,4);
EXCEPTION WHEN OTHERS THEN
 IF SQLCODE BETWEEN -20099 AND -20000 THEN RAISE; END IF;
 RAISE_APPLICATION_ERROR(-20059,'District percentage failed: '||SQLERRM);
END;
/
