-- INSY 8311 | Rwanda Establishment Distribution and Employment Analysis System
-- Student: Mouminat Kampire | ID: 28538 | Group: C
-- Schema: MOUMINAT_PROJECT | Oracle 21c XE

CREATE OR REPLACE PACKAGE BODY pkg_establishment_reports AS
 -- Private helper: callers cannot invoke this validation routine directly.
 PROCEDURE validate_province(p_code IN province.province_code%TYPE) IS
  l_count NUMBER;
 BEGIN
  IF p_code IS NULL THEN RAISE_APPLICATION_ERROR(-20068,'Province code is required.'); END IF;
  SELECT COUNT(*) INTO l_count FROM province WHERE province_code=p_code;
  IF l_count=0 THEN RAISE_APPLICATION_ERROR(-20069,'Province code not found.'); END IF;
 END;

 PROCEDURE open_province_summary(p_province_code IN province.province_code%TYPE,
                                 p_result OUT SYS_REFCURSOR) IS
 BEGIN
  validate_province(p_province_code);
  OPEN p_result FOR
   SELECT p.province_name,COUNT(e.establishment_id) establishment_count,
          NVL(SUM(NVL(em.total_workers,0)),0) total_workers
   FROM province p JOIN district d ON d.province_id=p.province_id
   LEFT JOIN establishment e ON e.district_id=d.district_id
   LEFT JOIN employment em ON em.establishment_id=e.establishment_id
   WHERE p.province_code=p_province_code
   GROUP BY p.province_name;
 EXCEPTION WHEN OTHERS THEN
  IF SQLCODE BETWEEN -20099 AND -20000 THEN RAISE; END IF;
  RAISE_APPLICATION_ERROR(-20070,'Province summary failed: '||SQLERRM);
 END;

 PROCEDURE open_top_districts(p_max_rank IN PLS_INTEGER,p_result OUT SYS_REFCURSOR) IS
 BEGIN
  IF p_max_rank IS NULL OR p_max_rank<1 OR p_max_rank>30 THEN
   RAISE_APPLICATION_ERROR(-20071,'Rank limit must be from 1 to 30.');
  END IF;
  OPEN p_result FOR
   SELECT * FROM (
    SELECT p.province_name,d.district_name,COUNT(e.establishment_id) establishment_count,
           DENSE_RANK() OVER(ORDER BY COUNT(e.establishment_id) DESC) district_rank
    FROM province p JOIN district d ON d.province_id=p.province_id
    LEFT JOIN establishment e ON e.district_id=d.district_id
    GROUP BY p.province_name,d.district_name
   ) WHERE district_rank<=p_max_rank ORDER BY district_rank;
 EXCEPTION WHEN OTHERS THEN
  IF SQLCODE BETWEEN -20099 AND -20000 THEN RAISE; END IF;
  RAISE_APPLICATION_ERROR(-20072,'Top district report failed: '||SQLERRM);
 END;

 FUNCTION province_establishment_count(p_province_code IN province.province_code%TYPE)
 RETURN NUMBER IS
  l_count NUMBER;
 BEGIN
  validate_province(p_province_code);
  SELECT COUNT(e.establishment_id) INTO l_count
  FROM province p JOIN district d ON d.province_id=p.province_id
  LEFT JOIN establishment e ON e.district_id=d.district_id
  WHERE p.province_code=p_province_code;
  RETURN l_count;
 EXCEPTION WHEN OTHERS THEN
  IF SQLCODE BETWEEN -20099 AND -20000 THEN RAISE; END IF;
  RAISE_APPLICATION_ERROR(-20073,'Province count failed: '||SQLERRM);
 END;
END pkg_establishment_reports;
/
