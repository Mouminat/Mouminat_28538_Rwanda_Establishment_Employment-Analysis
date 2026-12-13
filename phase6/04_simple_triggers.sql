-- INSY 8311 | Rwanda Establishment Distribution and Employment Analysis System
-- Student: Mouminat Kampire | ID: 28538 | Group: C
-- Schema: MOUMINAT_PROJECT | Oracle 21c XE

CREATE OR REPLACE TRIGGER trg_emp_bi_policy
BEFORE INSERT ON employment
BEGIN
 IF fn_is_restricted_day(TRUNC(SYSDATE))='Y' THEN
  p_log_employment_attempt('INSERT','DENIED','Weekday/public holiday restriction.');
  RAISE_APPLICATION_ERROR(-20111,'INSERT denied: employment DML is allowed only on non-holiday weekends.');
 END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_emp_bu_policy
BEFORE UPDATE ON employment
BEGIN
 IF fn_is_restricted_day(TRUNC(SYSDATE))='Y' THEN
  p_log_employment_attempt('UPDATE','DENIED','Weekday/public holiday restriction.');
  RAISE_APPLICATION_ERROR(-20112,'UPDATE denied: employment DML is allowed only on non-holiday weekends.');
 END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_emp_bd_policy
BEFORE DELETE ON employment
BEGIN
 IF fn_is_restricted_day(TRUNC(SYSDATE))='Y' THEN
  p_log_employment_attempt('DELETE','DENIED','Weekday/public holiday restriction.');
  RAISE_APPLICATION_ERROR(-20113,'DELETE denied: employment DML is allowed only on non-holiday weekends.');
 END IF;
END;
/
