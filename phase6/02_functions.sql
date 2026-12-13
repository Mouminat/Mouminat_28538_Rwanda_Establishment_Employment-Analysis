-- INSY 8311 | Rwanda Establishment Distribution and Employment Analysis System
-- Student: Mouminat Kampire | ID: 28538 | Group: C
-- Schema: MOUMINAT_PROJECT | Oracle 21c XE

CREATE OR REPLACE FUNCTION fn_is_weekday(p_date IN DATE) RETURN CHAR IS
 l_day VARCHAR2(3);
BEGIN
 IF p_date IS NULL THEN RAISE_APPLICATION_ERROR(-20101,'Date is required.'); END IF;
 l_day:=TO_CHAR(TRUNC(p_date),'DY','NLS_DATE_LANGUAGE=ENGLISH');
 RETURN CASE WHEN l_day IN('MON','TUE','WED','THU','FRI') THEN 'Y' ELSE 'N' END;
EXCEPTION WHEN OTHERS THEN
 IF SQLCODE BETWEEN -20199 AND -20100 THEN RAISE; END IF;
 RAISE_APPLICATION_ERROR(-20102,'Weekday check failed: '||SQLERRM);
END;
/

CREATE OR REPLACE FUNCTION fn_is_public_holiday(p_date IN DATE) RETURN CHAR IS
 l_count NUMBER;
BEGIN
 IF p_date IS NULL THEN RAISE_APPLICATION_ERROR(-20103,'Date is required.'); END IF;
 SELECT COUNT(*) INTO l_count FROM holidays
 WHERE holiday_date>=TRUNC(p_date) AND holiday_date<TRUNC(p_date)+1 AND is_public='Y';
 RETURN CASE WHEN l_count>0 THEN 'Y' ELSE 'N' END;
EXCEPTION WHEN OTHERS THEN
 IF SQLCODE BETWEEN -20199 AND -20100 THEN RAISE; END IF;
 RAISE_APPLICATION_ERROR(-20104,'Holiday check failed: '||SQLERRM);
END;
/

CREATE OR REPLACE FUNCTION fn_is_restricted_day(p_date IN DATE) RETURN CHAR IS
BEGIN
 IF fn_is_weekday(p_date)='Y' OR fn_is_public_holiday(p_date)='Y' THEN RETURN 'Y'; END IF;
 RETURN 'N';
EXCEPTION WHEN OTHERS THEN
 IF SQLCODE BETWEEN -20199 AND -20100 THEN RAISE; END IF;
 RAISE_APPLICATION_ERROR(-20105,'Restriction check failed: '||SQLERRM);
END;
/
