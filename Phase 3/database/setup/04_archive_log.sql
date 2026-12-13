
-- INSY 8311 - Database Development with PL/SQL
-- Student: Mouminat
-- Student ID: 28538
-- Group: C
-- Project: Rwanda Establishment Distribution and Employment Analysis System
-- Task 4: Archive Logging

-- ARCHIVELOG is configured at the CDB level.
-- A PDB operates within the shared CDB database engine.
-- Redo logging and archive destinations are managed by the CDB.
-- Therefore, ARCHIVELOG cannot be enabled independently for one PDB.

-- Local Oracle XE configuration:
-- 1. Configure the Fast Recovery Area.
-- 2. Shut down the database.
-- 3. Start the database in MOUNT mode.
-- 4. Enable ARCHIVELOG.
-- 5. Open the database.
-- 6. Verify using ARCHIVE LOG LIST.

-- Switch to the CDB root
ALTER SESSION SET CONTAINER = CDB$ROOT;

-- Check current archive log mode
SELECT LOG_MODE
FROM V$DATABASE;

-- Check recovery area settings
SHOW PARAMETER db_recovery_file_dest;
SHOW PARAMETER db_recovery_file_dest_size;
SHOW PARAMETER log_archive_dest;

-- Configure the recovery area
ALTER SYSTEM SET DB_RECOVERY_FILE_DEST_SIZE = 2G SCOPE=BOTH;

ALTER SYSTEM SET DB_RECOVERY_FILE_DEST =
'C:\APP\IHSAN\PRODUCT\21C\ORADATA\XE\FRA'
SCOPE=BOTH;

-- Database restart and ARCHIVELOG commands
-- Executed separately in SQL*Plus as SYSDBA:
-- SHUTDOWN IMMEDIATE;
-- STARTUP MOUNT;
-- ALTER DATABASE ARCHIVELOG;
-- ALTER DATABASE OPEN;
-- ARCHIVE LOG LIST;

-- Verify recovery area settings
SHOW PARAMETER db_recovery_file_dest;
SHOW PARAMETER db_recovery_file_dest_size;

-- ARCHIVELOG successfully enabled on the local CDB.
-- Recovery area size: 2 GB.
-- Archive destination: USE_DB_RECOVERY_FILE_DEST.
