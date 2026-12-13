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
-- PHASE IV
-- Project: Rwanda Establishment Distribution and Employment
--          Analysis System
-- File: 04_views.sql
-- Purpose: Create four reporting views using the verified
--          column names in the project tables.
--
-- Run as: MOUMINAT_ADMIN
-- PDB: GRPC_28538_MOUMINAT_ESTEMP_DB
--
-- Note: These views do not insert, update, or delete data.
-- Missing employment values are kept as NULL; they are not
-- automatically changed to zero.
-- ============================================================

-- 1. Establishment details with district, province and
--    optional economic activity.
CREATE OR REPLACE VIEW VW_ESTABLISHMENT_DETAILS AS
SELECT
    e.ESTABLISHMENT_ID,
    p.PROVINCE_ID,
    p.PROVINCE_CODE,
    p.PROVINCE_NAME,
    d.DISTRICT_ID,
    d.DISTRICT_CODE,
    d.DISTRICT_NAME,
    ea.ACTIVITY_ID,
    ea.ACTIVITY_CODE,
    ea.ACTIVITY_NAME,
    e.VILLAGE_TYPE_CODE,
    e.WORKING_PLACE_CODE,
    e.WORKING_STATUS_CODE,
    e.MANAGER_SEX_CODE,
    e.MANAGER_AGE,
    e.INSTITUTIONAL_SECTOR_CODE,
    e.MIXED_SECTOR_CATEGORY_CODE,
    e.OWNER_NATIONALITY_CODE,
    e.LEGAL_STATUS_CODE,
    e.MANAGEMENT_SEPARATED_FLAG,
    e.OWNER_IS_MANAGER_FLAG,
    e.OWNER_SEX_CODE,
    e.OWNER_AGE,
    e.REGULAR_ACCOUNTS_FLAG,
    e.ESTABLISHMENT_TYPE_CODE,
    e.BRANCH_COUNT,
    e.BRANCH_WORKER_TOTAL,
    e.TURNOVER_CATEGORY_CODE,
    e.CAPITAL_CATEGORY_CODE,
    e.GOODS_TRANSACTION_CODE,
    e.SERVICES_TRANSACTION_CODE,
    e.HAS_TIN_FLAG,
    e.START_YEAR,
    e.START_YEAR_GROUP,
    e.SIZE_CATEGORY_CODE,
    e.FORMALITY_CODE
FROM ESTABLISHMENT e
JOIN DISTRICT d
    ON d.DISTRICT_ID = e.DISTRICT_ID
JOIN PROVINCE p
    ON p.PROVINCE_ID = d.PROVINCE_ID
LEFT JOIN ECONOMIC_ACTIVITY ea
    ON ea.ACTIVITY_ID = e.ACTIVITY_ID;

-- 2. Employment measures with establishment identifier.
--    One row per establishment that has an EMPLOYMENT record.
CREATE OR REPLACE VIEW VW_EMPLOYMENT_SUMMARY AS
SELECT
    e.ESTABLISHMENT_ID,
    d.DISTRICT_NAME,
    p.PROVINCE_NAME,
    e.ACTIVITY_ID,
    ea.ACTIVITY_NAME,
    em.RWANDAN_MALE,
    em.RWANDAN_FEMALE,
    em.RWANDAN_TOTAL,
    em.FOREIGN_MALE,
    em.FOREIGN_FEMALE,
    em.FOREIGN_TOTAL,
    em.MALE_TOTAL,
    em.FEMALE_TOTAL,
    em.TOTAL_WORKERS
FROM EMPLOYMENT em
JOIN ESTABLISHMENT e
    ON e.ESTABLISHMENT_ID = em.ESTABLISHMENT_ID
JOIN DISTRICT d
    ON d.DISTRICT_ID = e.DISTRICT_ID
JOIN PROVINCE p
    ON p.PROVINCE_ID = d.PROVINCE_ID
LEFT JOIN ECONOMIC_ACTIVITY ea
    ON ea.ACTIVITY_ID = e.ACTIVITY_ID;

-- 3. Establishment registration details.
--    An establishment may appear more than once when it has
--    multiple registration institutions.
CREATE OR REPLACE VIEW VW_ESTABLISHMENT_REGISTRATION AS
SELECT
    e.ESTABLISHMENT_ID,
    p.PROVINCE_NAME,
    d.DISTRICT_NAME,
    ri.INSTITUTION_ID,
    ri.INSTITUTION_CODE,
    ri.INSTITUTION_NAME,
    er.OTHER_DESCRIPTION
FROM ESTABLISHMENT_REGISTRATION er
JOIN ESTABLISHMENT e
    ON e.ESTABLISHMENT_ID = er.ESTABLISHMENT_ID
JOIN DISTRICT d
    ON d.DISTRICT_ID = e.DISTRICT_ID
JOIN PROVINCE p
    ON p.PROVINCE_ID = d.PROVINCE_ID
JOIN REGISTRATION_INSTITUTION ri
    ON ri.INSTITUTION_ID = er.INSTITUTION_ID;

-- 4. Establishment tax details.
--    An establishment may appear more than once when it has
--    multiple tax types.
CREATE OR REPLACE VIEW VW_ESTABLISHMENT_TAX AS
SELECT
    e.ESTABLISHMENT_ID,
    p.PROVINCE_NAME,
    d.DISTRICT_NAME,
    tt.TAX_TYPE_ID,
    tt.TAX_CODE,
    tt.TAX_NAME
FROM ESTABLISHMENT_TAX et
JOIN ESTABLISHMENT e
    ON e.ESTABLISHMENT_ID = et.ESTABLISHMENT_ID
JOIN DISTRICT d
    ON d.DISTRICT_ID = e.DISTRICT_ID
JOIN PROVINCE p
    ON p.PROVINCE_ID = d.PROVINCE_ID
JOIN TAX_TYPE tt
    ON tt.TAX_TYPE_ID = et.TAX_TYPE_ID;

-- ============================================================
-- VERIFICATION 1: The four views should appear in this result.
-- ============================================================
SELECT
    VIEW_NAME
FROM USER_VIEWS
WHERE VIEW_NAME IN (
    'VW_ESTABLISHMENT_DETAILS',
    'VW_EMPLOYMENT_SUMMARY',
    'VW_ESTABLISHMENT_REGISTRATION',
    'VW_ESTABLISHMENT_TAX'
)
ORDER BY VIEW_NAME;

-- ============================================================
-- VERIFICATION 2: Check whether any of the four views are
-- invalid. Expected result: no rows.
-- ============================================================
SELECT
    OBJECT_NAME,
    STATUS
FROM USER_OBJECTS
WHERE OBJECT_TYPE = 'VIEW'
  AND OBJECT_NAME IN (
      'VW_ESTABLISHMENT_DETAILS',
      'VW_EMPLOYMENT_SUMMARY',
      'VW_ESTABLISHMENT_REGISTRATION',
      'VW_ESTABLISHMENT_TAX'
  )
ORDER BY OBJECT_NAME;

-- ============================================================
-- VERIFICATION 3: Expected count = 4.
-- ============================================================
SELECT COUNT(*) AS TOTAL_PROJECT_VIEWS
FROM USER_VIEWS
WHERE VIEW_NAME IN (
    'VW_ESTABLISHMENT_DETAILS',
    'VW_EMPLOYMENT_SUMMARY',
    'VW_ESTABLISHMENT_REGISTRATION',
    'VW_ESTABLISHMENT_TAX'
);
