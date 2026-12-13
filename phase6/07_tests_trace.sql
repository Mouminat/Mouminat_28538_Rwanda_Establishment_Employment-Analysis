-- INSY 8311 | Rwanda Establishment Distribution and Employment Analysis System
-- Student: Mouminat Kampire | ID: 28538 | Group: C
-- Schema: MOUMINAT_PROJECT | Oracle 21c XE

SET SERVEROUTPUT ON;

-- Confirm public holiday entries for the upcoming calendar month.
SELECT holiday_date,holiday_name FROM holidays
WHERE holiday_date>=TRUNC(ADD_MONTHS(SYSDATE,1),'MM')
  AND holiday_date<TRUNC(ADD_MONTHS(SYSDATE,2),'MM')
ORDER BY holiday_date;

-- Date policy examples: Friday is weekday; Saturday is weekend.
SELECT DATE '2026-12-11' test_date,fn_is_weekday(DATE '2026-12-11') is_weekday,
       fn_is_restricted_day(DATE '2026-12-11') is_restricted FROM dual;
SELECT DATE '2026-12-12' test_date,fn_is_weekday(DATE '2026-12-12') is_weekday,
       fn_is_restricted_day(DATE '2026-12-12') is_restricted FROM dual;

-- Add verified official holiday dates before relying on holiday restriction.
-- INSERT INTO holidays(holiday_date,holiday_name,is_public)
-- VALUES(DATE '2027-01-01','New Year','Y');
-- COMMIT;
-- SELECT fn_is_public_holiday(DATE '2027-01-01') FROM dual;

-- Audit log inspection (denied and allowed statements).
SELECT audit_id,event_timestamp,database_user,operation_name,result_status,detail_message
FROM employment_audit_log ORDER BY audit_id DESC FETCH FIRST 50 ROWS ONLY;

-- Do not uncomment/execute a live EMPLOYMENT DML test until a real non-holiday
-- weekend and a deliberately safe, valid test row have been arranged.
-- On a restricted date, attempt a safe INSERT/UPDATE/DELETE and verify the
-- ORA-20111/20112/20113 error plus a committed DENIED audit entry.

-- Trace transaction 1: district establishment counts.
ALTER SESSION SET SQL_TRACE=TRUE;
SELECT d.district_name,COUNT(e.establishment_id) establishment_count
FROM district d LEFT JOIN establishment e ON e.district_id=d.district_id
GROUP BY d.district_name ORDER BY establishment_count DESC;
ALTER SESSION SET SQL_TRACE=FALSE;

-- Trace transaction 2: employment totals by district.
ALTER SESSION SET SQL_TRACE=TRUE;
SELECT d.district_name,SUM(NVL(em.total_workers,0)) total_workers
FROM district d JOIN establishment e ON e.district_id=d.district_id
JOIN employment em ON em.establishment_id=e.establishment_id
GROUP BY d.district_name ORDER BY total_workers DESC;
ALTER SESSION SET SQL_TRACE=FALSE;

-- Requires permission to query V$DIAG_INFO.
SELECT value trace_file_path FROM v$diag_info WHERE name='Default Trace File';
