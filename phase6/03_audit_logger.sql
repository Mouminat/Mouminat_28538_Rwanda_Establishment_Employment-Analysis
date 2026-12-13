-- INSY 8311 | Rwanda Establishment Distribution and Employment Analysis System
-- Student: Mouminat Kampire | ID: 28538 | Group: C
-- Schema: MOUMINAT_PROJECT | Oracle 21c XE

CREATE OR REPLACE PROCEDURE p_log_employment_attempt(
 p_operation IN VARCHAR2,p_result IN VARCHAR2,p_detail IN VARCHAR2
) IS
 PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
 INSERT INTO employment_audit_log(database_user,client_identifier,table_name,
  operation_name,result_status,detail_message)
 VALUES(SYS_CONTEXT('USERENV','SESSION_USER'),
  SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER'),'EMPLOYMENT',UPPER(p_operation),
  UPPER(p_result),SUBSTR(p_detail,1,1000));
 COMMIT;
EXCEPTION WHEN OTHERS THEN
 ROLLBACK;
 RAISE_APPLICATION_ERROR(-20106,'Audit logger failed: '||SQLERRM);
END;
/
