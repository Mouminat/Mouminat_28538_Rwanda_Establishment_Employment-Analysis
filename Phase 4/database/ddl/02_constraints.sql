-- ============================================================
-- Student: Mouminat Kampire
-- Student ID: 28538
-- Group: C
-- Project: Rwanda Establishment Distribution and Employment Analysis System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase IV: Tables, Data Loading and Validation
-- Database: Oracle Database 21c XE
-- Schema: MOUMINAT_ADMIN
-- ============================================================

-- 02_constraints.sql
-- Purpose: Add named primary, unique, foreign-key and check constraints.
-- Oracle's default parent-delete behavior is NO ACTION (no ON DELETE clause).
-- Do not add ON UPDATE CASCADE: Oracle does not support it.

-- PRIMARY KEYS
ALTER TABLE province
  ADD CONSTRAINT pk_province PRIMARY KEY (province_id);

ALTER TABLE district
  ADD CONSTRAINT pk_district PRIMARY KEY (district_id);

ALTER TABLE economic_activity
  ADD CONSTRAINT pk_economic_activity PRIMARY KEY (activity_id);

ALTER TABLE establishment
  ADD CONSTRAINT pk_establishment PRIMARY KEY (establishment_id);

ALTER TABLE employment
  ADD CONSTRAINT pk_employment PRIMARY KEY (establishment_id);

ALTER TABLE accounting_book
  ADD CONSTRAINT pk_accounting_book PRIMARY KEY (book_id);

ALTER TABLE establishment_accounting_book
  ADD CONSTRAINT pk_establishment_accounting_book
  PRIMARY KEY (establishment_id, book_id);

ALTER TABLE registration_institution
  ADD CONSTRAINT pk_registration_institution PRIMARY KEY (institution_id);

ALTER TABLE establishment_registration
  ADD CONSTRAINT pk_establishment_registration
  PRIMARY KEY (establishment_id, institution_id);

ALTER TABLE tax_type
  ADD CONSTRAINT pk_tax_type PRIMARY KEY (tax_type_id);

ALTER TABLE establishment_tax
  ADD CONSTRAINT pk_establishment_tax
  PRIMARY KEY (establishment_id, tax_type_id);

-- UNIQUE CONSTRAINTS
ALTER TABLE province
  ADD CONSTRAINT uq_province_code UNIQUE (province_code);

ALTER TABLE province
  ADD CONSTRAINT uq_province_name UNIQUE (province_name);

ALTER TABLE district
  ADD CONSTRAINT uq_district_code UNIQUE (district_code);

ALTER TABLE district
  ADD CONSTRAINT uq_district_prov_name UNIQUE (province_id, district_name);

ALTER TABLE economic_activity
  ADD CONSTRAINT uq_activity_code UNIQUE (activity_code);

ALTER TABLE accounting_book
  ADD CONSTRAINT uq_accounting_book_code UNIQUE (book_code);

ALTER TABLE accounting_book
  ADD CONSTRAINT uq_accounting_book_name UNIQUE (book_name);

ALTER TABLE registration_institution
  ADD CONSTRAINT uq_registration_inst_code UNIQUE (institution_code);

ALTER TABLE registration_institution
  ADD CONSTRAINT uq_registration_inst_name UNIQUE (institution_name);

ALTER TABLE tax_type
  ADD CONSTRAINT uq_tax_type_code UNIQUE (tax_code);

ALTER TABLE tax_type
  ADD CONSTRAINT uq_tax_type_name UNIQUE (tax_name);

-- FOREIGN KEYS
-- NO ACTION: no ON DELETE clause is written.
ALTER TABLE district
  ADD CONSTRAINT fk_district_province
  FOREIGN KEY (province_id) REFERENCES province (province_id);

ALTER TABLE establishment
  ADD CONSTRAINT fk_establishment_district
  FOREIGN KEY (district_id) REFERENCES district (district_id);

-- SET NULL: activity_id is nullable by design.
ALTER TABLE establishment
  ADD CONSTRAINT fk_establishment_activity
  FOREIGN KEY (activity_id) REFERENCES economic_activity (activity_id)
  ON DELETE SET NULL;

-- CASCADE: employment is dependent on its establishment.
ALTER TABLE employment
  ADD CONSTRAINT fk_employment_establishment
  FOREIGN KEY (establishment_id) REFERENCES establishment (establishment_id)
  ON DELETE CASCADE;

ALTER TABLE establishment_accounting_book
  ADD CONSTRAINT fk_eab_establishment
  FOREIGN KEY (establishment_id) REFERENCES establishment (establishment_id)
  ON DELETE CASCADE;

ALTER TABLE establishment_accounting_book
  ADD CONSTRAINT fk_eab_book
  FOREIGN KEY (book_id) REFERENCES accounting_book (book_id);

ALTER TABLE establishment_registration
  ADD CONSTRAINT fk_er_establishment
  FOREIGN KEY (establishment_id) REFERENCES establishment (establishment_id)
  ON DELETE CASCADE;

ALTER TABLE establishment_registration
  ADD CONSTRAINT fk_er_institution
  FOREIGN KEY (institution_id) REFERENCES registration_institution (institution_id);

ALTER TABLE establishment_tax
  ADD CONSTRAINT fk_et_establishment
  FOREIGN KEY (establishment_id) REFERENCES establishment (establishment_id)
  ON DELETE CASCADE;

ALTER TABLE establishment_tax
  ADD CONSTRAINT fk_et_tax_type
  FOREIGN KEY (tax_type_id) REFERENCES tax_type (tax_type_id);

-- CHECK CONSTRAINTS
-- Nullable columns remain nullable: a CHECK passes when the value is NULL.
ALTER TABLE establishment
  ADD CONSTRAINT ck_establishment_manager_age
  CHECK (manager_age IS NULL OR manager_age > 0);

ALTER TABLE establishment
  ADD CONSTRAINT ck_establishment_owner_age
  CHECK (owner_age IS NULL OR owner_age > 0);

ALTER TABLE establishment
  ADD CONSTRAINT ck_establishment_branch_count
  CHECK (branch_count IS NULL OR branch_count >= 0);

ALTER TABLE establishment
  ADD CONSTRAINT ck_establishment_branch_workers
  CHECK (branch_worker_total IS NULL OR branch_worker_total >= 0);

ALTER TABLE employment
  ADD CONSTRAINT ck_employment_rwandan_male
  CHECK (rwandan_male IS NULL OR rwandan_male >= 0);

ALTER TABLE employment
  ADD CONSTRAINT ck_employment_rwandan_female
  CHECK (rwandan_female IS NULL OR rwandan_female >= 0);

ALTER TABLE employment
  ADD CONSTRAINT ck_employment_rwandan_total
  CHECK (rwandan_total IS NULL OR rwandan_total >= 0);

ALTER TABLE employment
  ADD CONSTRAINT ck_employment_foreign_male
  CHECK (foreign_male IS NULL OR foreign_male >= 0);

ALTER TABLE employment
  ADD CONSTRAINT ck_employment_foreign_female
  CHECK (foreign_female IS NULL OR foreign_female >= 0);

ALTER TABLE employment
  ADD CONSTRAINT ck_employment_foreign_total
  CHECK (foreign_total IS NULL OR foreign_total >= 0);

ALTER TABLE employment
  ADD CONSTRAINT ck_employment_male_total
  CHECK (male_total IS NULL OR male_total >= 0);

ALTER TABLE employment
  ADD CONSTRAINT ck_employment_female_total
  CHECK (female_total IS NULL OR female_total >= 0);

ALTER TABLE employment
  ADD CONSTRAINT ck_employment_total_workers
  CHECK (total_workers IS NULL OR total_workers >= 0);

-- Verify that the constraints are ENABLED and VALIDATED.
SELECT table_name, constraint_name, constraint_type, status, validated
FROM user_constraints
WHERE table_name IN (
  'PROVINCE', 'DISTRICT', 'ECONOMIC_ACTIVITY', 'ESTABLISHMENT',
  'EMPLOYMENT', 'ACCOUNTING_BOOK', 'ESTABLISHMENT_ACCOUNTING_BOOK',
  'REGISTRATION_INSTITUTION', 'ESTABLISHMENT_REGISTRATION',
  'TAX_TYPE', 'ESTABLISHMENT_TAX'
)
ORDER BY table_name, constraint_type, constraint_name;

-- End of 02_constraints.sql
