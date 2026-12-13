-- INSY 8311 | Rwanda Establishment Distribution and Employment Analysis System
-- Student: Mouminat Kampire | ID: 28538 | Group: C
-- Schema: MOUMINAT_PROJECT | Oracle 21c XE

-- One ALLOWED audit event per permitted DML statement (not per affected row).
CREATE OR REPLACE TRIGGER trg_emp_audit_compound
FOR INSERT OR UPDATE OR DELETE ON employment
COMPOUND TRIGGER
 AFTER STATEMENT IS
  l_operation VARCHAR2(10);
 BEGIN
  IF INSERTING THEN l_operation:='INSERT';
  ELSIF UPDATING THEN l_operation:='UPDATE';
  ELSE l_operation:='DELETE';
  END IF;
  p_log_employment_attempt(l_operation,'ALLOWED','Statement passed the date-policy triggers.');
 END AFTER STATEMENT;
END trg_emp_audit_compound;
/
