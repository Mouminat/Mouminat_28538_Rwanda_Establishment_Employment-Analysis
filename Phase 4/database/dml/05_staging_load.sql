-- ============================================================
-- Student: Mouminat Kampire
-- Student ID: 28538
-- Group: C
-- Project: Rwanda Establishment Distribution and Employment Analysis System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase IV: Tables, Data Loading and Validation
-- Database: Oracle Database 21c XE
-- Schema: MOUMINAT_ADMIN
-- PDB: GRPC_28538_MOUMINAT_ESTEMP_DB
-- ============================================================

-- ============================================================
-- PHASE IV - RAW SOURCE DATA STAGING
-- Project: Rwanda Establishment Distribution and Employment
--          Analysis System
-- File: 05_create_staging_table.sql
--
-- Purpose:
--   Create a raw staging table for the 68 variables in the
--   supplied NISR Establishment Census 2023 Stata dataset.
--
-- IMPORTANT:
--   1. Run as MOUMINAT_ADMIN in GRPC_28538_MOUMINAT_ESTEMP_DB.
--   2. Import the CSV file using SQL Developer Import Data.
--   3. Map the 68 CSV columns to the matching source columns.
--   4. Do not map STG_ROW_ID; Oracle generates it automatically.
--   5. Do not replace missing source values with zero.
--   6. Keep this staging data unchanged; perform cleaning in a
--      separate step/table.
--
-- Source dataset: data-rwa-nisr-ec-2023v2(4).dta
-- Observed source rows: 269,326
-- Observed source variables: 68
-- ============================================================

CREATE TABLE STG_NISR_ESTABLISHMENT (
    "Q1_2" VARCHAR2(4000),
    "Q1_1" VARCHAR2(4000),
    "Q1_5_1" VARCHAR2(4000),
    "Q2" VARCHAR2(4000),
    "Q3" VARCHAR2(4000),
    "Q4_2" VARCHAR2(4000),
    "Q4_3" VARCHAR2(4000),
    "Q7" VARCHAR2(4000),
    "Q8" VARCHAR2(4000),
    "Q9" VARCHAR2(4000),
    "Q10" VARCHAR2(4000),
    "Q11" VARCHAR2(4000),
    "Q12" VARCHAR2(4000),
    "Q13" VARCHAR2(4000),
    "OWNER_AGE" VARCHAR2(4000),
    "Q15_1" VARCHAR2(4000),
    "Q15_2" VARCHAR2(4000),
    "Q15_2A" VARCHAR2(4000),
    "Q15_2B" VARCHAR2(4000),
    "Q15_2C" VARCHAR2(4000),
    "Q15_2D" VARCHAR2(4000),
    "Q15_2E" VARCHAR2(4000),
    "Q16" VARCHAR2(4000),
    "Q17_2" VARCHAR2(4000),
    "Q17_3" VARCHAR2(4000),
    "RWANDAN_MALE" VARCHAR2(4000),
    "RWANDAN_FEMALE" VARCHAR2(4000),
    "RWANDAN_WORKERS" VARCHAR2(4000),
    "FOREIGN_MALE" VARCHAR2(4000),
    "FOREIGN_FEMALE" VARCHAR2(4000),
    "FOREGNER_WORKERS" VARCHAR2(4000),
    "MALE_WORKER" VARCHAR2(4000),
    "FEMALE_WORKER" VARCHAR2(4000),
    "TOTAL_WORKERS" VARCHAR2(4000),
    "Q20" VARCHAR2(4000),
    "Q21" VARCHAR2(4000),
    "Q22" VARCHAR2(4000),
    "Q22_OTHER" VARCHAR2(4000),
    "Q22A" VARCHAR2(4000),
    "Q22B" VARCHAR2(4000),
    "Q22C" VARCHAR2(4000),
    "Q22D" VARCHAR2(4000),
    "Q22E" VARCHAR2(4000),
    "Q22F" VARCHAR2(4000),
    "Q22G" VARCHAR2(4000),
    "Q22H" VARCHAR2(4000),
    "Q22I" VARCHAR2(4000),
    "Q22J" VARCHAR2(4000),
    "Q22Z" VARCHAR2(4000),
    "Q23_1" VARCHAR2(4000),
    "Q23_2" VARCHAR2(4000),
    "Q24" VARCHAR2(4000),
    "Q24A" VARCHAR2(4000),
    "Q24B" VARCHAR2(4000),
    "Q24C" VARCHAR2(4000),
    "Q24D" VARCHAR2(4000),
    "Q24E" VARCHAR2(4000),
    "Q24F" VARCHAR2(4000),
    "Q24G" VARCHAR2(4000),
    "Q24H" VARCHAR2(4000),
    "Q24Z" VARCHAR2(4000),
    "Q25" VARCHAR2(4000),
    "Q6_1" VARCHAR2(4000),
    "Q5_2" VARCHAR2(4000),
    "START_Y" VARCHAR2(4000),
    "OWNER_SEX" VARCHAR2(4000),
    "SIZE2" VARCHAR2(4000),
    "FI" VARCHAR2(4000),
    STG_ROW_ID NUMBER GENERATED ALWAYS AS IDENTITY
        CONSTRAINT PK_STG_NISR_ESTABLISHMENT PRIMARY KEY
)
TABLESPACE ESTEMP_DATA;

-- Verify the staging table columns.
SELECT COUNT(*) AS SOURCE_COLUMN_COUNT
FROM USER_TAB_COLUMNS
WHERE TABLE_NAME = 'STG_NISR_ESTABLISHMENT'
  AND COLUMN_NAME <> 'STG_ROW_ID';

-- Expected SOURCE_COLUMN_COUNT: 68
