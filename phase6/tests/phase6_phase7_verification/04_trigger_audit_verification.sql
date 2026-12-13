
/*
Project: Rwanda Establishment Distribution and Employment Analysis System
Student: Mouminat Kampire
Student ID: 28538
Group: C
Course: INSY 8311 – Database Development with PL/SQL

CONNECTION: MOUMINAT_ADMIN
Purpose: Verify employment policy functions, triggers and audit records.
*/

-- 1. Check employment trigger status
SELECT trigger_name, table_name, status
FROM user_triggers
WHERE table_name = 'EMPLOYMENT'
ORDER BY trigger_name;

-- 2. Check policy functions
SELECT object_name, object_type, status
FROM user_objects
WHERE object_name IN (
    'FN_IS_WEEKDAY',
    'FN_IS_PUBLIC_HOLIDAY',
    'FN_IS_RESTRICTED_DAY'
)
ORDER BY object_type, object_name;

-- 3. Check current restriction status
SELECT
    SYSDATE AS database_date,
    TO_CHAR(SYSDATE, 'DAY') AS database_day,
    FN_IS_WEEKDAY(TRUNC(SYSDATE)) AS weekday_result,
    FN_IS_PUBLIC_HOLIDAY(TRUNC(SYSDATE)) AS holiday_result,
    FN_IS_RESTRICTED_DAY(TRUNC(SYSDATE)) AS restricted_result
FROM dual;

-- 4. Inspect employment policy triggers
SELECT name, line, text
FROM user_source
WHERE type = 'TRIGGER'
  AND name IN (
      'TRG_EMP_BI_POLICY',
      'TRG_EMP_BU_POLICY',
      'TRG_EMP_BD_POLICY'
  )
ORDER BY name, line;

-- 5. Check audit table structure
SELECT column_name, data_type
FROM user_tab_columns
WHERE table_name = 'EMPLOYMENT_AUDIT_LOG'
ORDER BY column_id;

-- 6. Display the latest audit records
SELECT
    audit_id,
    event_timestamp,
    database_user,
    table_name,
    operation_name,
    result_status,
    detail_message
FROM employment_audit_log
ORDER BY event_timestamp DESC
FETCH FIRST 10 ROWS ONLY;
