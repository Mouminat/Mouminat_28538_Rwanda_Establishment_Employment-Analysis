
/*
Project: Rwanda Establishment Distribution and Employment Analysis System
Student: Mouminat Kampire
Student ID: 28538
Group: C
Course: INSY 8311 – Database Development with PL/SQL
Purpose: Verify database environment and connection.
*/

-- 1. Check database date and day
SELECT
    SYSDATE AS database_date,
    TO_CHAR(SYSDATE, 'DAY') AS database_day
FROM dual;

-- 2. Check connected database user
SELECT USER AS connected_user
FROM dual;

-- 3. Check database and PDB information
SELECT
    SYS_CONTEXT('USERENV', 'DB_NAME') AS database_name,
    SYS_CONTEXT('USERENV', 'CON_NAME') AS container_name,
    SYS_CONTEXT('USERENV', 'SERVICE_NAME') AS service_name
FROM dual;

-- 4. Check current session and database time zones
SELECT
    SYSDATE AS database_date,
    CURRENT_DATE AS session_date,
    SESSIONTIMEZONE AS session_timezone,
    DBTIMEZONE AS database_timezone
FROM dual;
