SHOW USER;

SHOW CON_NAME;

CREATE USER mouminat_admin
IDENTIFIED BY "YOUR_PASSWORD_HERE";

GRANT DBA TO mouminat_admin;


-- INSY 8311 - Phase III
-- Student ID: 28538
-- Group: C
-- Project: Rwanda Establishment Distribution and Employment Analysis System

-- 1. Create DATA tablespace
CREATE TABLESPACE estemp_data
DATAFILE 'C:\APP\IHSAN\PRODUCT\21C\ORADATA\XE\estemp_data01.dbf'
SIZE 100M
AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

-- 2. Create INDEX tablespace
CREATE TABLESPACE estemp_idx
DATAFILE 'C:\APP\IHSAN\PRODUCT\21C\ORADATA\XE\estemp_idx01.dbf'
SIZE 50M
AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- 3. Create TEMPORARY tablespace
CREATE TEMPORARY TABLESPACE estemp_temp
TEMPFILE 'C:\APP\IHSAN\PRODUCT\21C\ORADATA\XE\estemp_temp01.dbf'
SIZE 50M
AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- 4. Set administrator's default and temporary tablespaces
ALTER USER mouminat_admin
DEFAULT TABLESPACE estemp_data
TEMPORARY TABLESPACE estemp_temp;

-- 5. Give unlimited quota on data and index tablespaces
ALTER USER mouminat_admin QUOTA UNLIMITED ON estemp_data;
ALTER USER mouminat_admin QUOTA UNLIMITED ON estemp_idx;
