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
-- File: 03_indexes.sql
-- Purpose: Create useful indexes on foreign-key columns that
--          are not already covered by an existing index.
--
-- Run as: MOUMINAT_ADMIN
-- PDB: GRPC_28538_MOUMINAT_ESTEMP_DB
--
-- Existing PK/UK indexes were inspected before preparing this
-- script. This script intentionally avoids duplicate indexes.
-- ============================================================

-- 1. ESTABLISHMENT: foreign key to DISTRICT
CREATE INDEX IX_ESTABLISHMENT_DISTRICT
    ON ESTABLISHMENT (DISTRICT_ID)
    TABLESPACE ESTEMP_IDX;

-- 2. ESTABLISHMENT: foreign key to ECONOMIC_ACTIVITY
CREATE INDEX IX_ESTABLISHMENT_ACTIVITY
    ON ESTABLISHMENT (ACTIVITY_ID)
    TABLESPACE ESTEMP_IDX;

-- 3. ESTABLISHMENT_ACCOUNTING_BOOK: BOOK_ID is the second
--    column in the composite primary-key index.
CREATE INDEX IX_EAB_BOOK
    ON ESTABLISHMENT_ACCOUNTING_BOOK (BOOK_ID)
    TABLESPACE ESTEMP_IDX;

-- 4. ESTABLISHMENT_REGISTRATION: INSTITUTION_ID is the second
--    column in the composite primary-key index.
CREATE INDEX IX_ER_INSTITUTION
    ON ESTABLISHMENT_REGISTRATION (INSTITUTION_ID)
    TABLESPACE ESTEMP_IDX;

-- 5. ESTABLISHMENT_TAX: TAX_TYPE_ID is the second column in
--    the composite primary-key index.
CREATE INDEX IX_ET_TAX_TYPE
    ON ESTABLISHMENT_TAX (TAX_TYPE_ID)
    TABLESPACE ESTEMP_IDX;

-- ============================================================
-- Verification: should return the five indexes created above.
-- ============================================================
SELECT
    table_name,
    index_name,
    uniqueness,
    tablespace_name,
    status
FROM user_indexes
WHERE index_name IN (
    'IX_ESTABLISHMENT_DISTRICT',
    'IX_ESTABLISHMENT_ACTIVITY',
    'IX_EAB_BOOK',
    'IX_ER_INSTITUTION',
    'IX_ET_TAX_TYPE'
)
ORDER BY table_name, index_name;

-- Expected result after successful execution: 5 indexes,
-- all NONUNIQUE and VALID.
