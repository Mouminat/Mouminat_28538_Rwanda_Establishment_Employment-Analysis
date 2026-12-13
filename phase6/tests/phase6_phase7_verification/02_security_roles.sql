
/*
Project: Rwanda Establishment Distribution and Employment Analysis System
Student: Mouminat Kampire
Student ID: 28538
Group: C
Course: INSY 8311 – Database Development with PL/SQL
Purpose: Verify database roles and user privileges.
connect as MOUMINAT_ADMIN
*/

-- 1. Check existing security roles
SELECT role
FROM dba_roles
WHERE role IN (
    'ESTEMP_READ_ROLE',
    'ESTEMP_ANALYST_ROLE'
)
ORDER BY role;

-- 2. Check privileges assigned to project roles
SELECT grantee, privilege, table_name
FROM dba_tab_privs
WHERE grantee IN (
    'ESTEMP_READ_ROLE',
    'ESTEMP_ANALYST_ROLE'
)
ORDER BY grantee, table_name, privilege;

-- 3. Check users and account status
SELECT username, account_status
FROM dba_users
WHERE username IN (
    'ESTEMP_NO_ACCESS',
    'ESTEMP_DASH_USER'
)
ORDER BY username;

-- 4. Check roles assigned to the dashboard user
SELECT grantee, granted_role
FROM dba_role_privs
WHERE grantee = 'ESTEMP_DASH_USER';

-- 5. Check system privileges assigned to the dashboard user
SELECT grantee, privilege
FROM dba_sys_privs
WHERE grantee = 'ESTEMP_DASH_USER';

-- 6. Check roles assigned to the restricted user
SELECT grantee, granted_role
FROM dba_role_privs
WHERE grantee = 'ESTEMP_NO_ACCESS';

-- 7. Check system privileges assigned to the restricted user
SELECT grantee, privilege
FROM dba_sys_privs
WHERE grantee = 'ESTEMP_NO_ACCESS';
