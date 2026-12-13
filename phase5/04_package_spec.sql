-- INSY 8311 | Rwanda Establishment Distribution and Employment Analysis System
-- Student: Mouminat Kampire | ID: 28538 | Group: C
-- Schema: MOUMINAT_PROJECT | Oracle 21c XE

CREATE OR REPLACE PACKAGE pkg_establishment_reports AS
 PROCEDURE open_province_summary(p_province_code IN province.province_code%TYPE,
                                 p_result OUT SYS_REFCURSOR);
 PROCEDURE open_top_districts(p_max_rank IN PLS_INTEGER,p_result OUT SYS_REFCURSOR);
 FUNCTION province_establishment_count(p_province_code IN province.province_code%TYPE)
 RETURN NUMBER;
END pkg_establishment_reports;
/
