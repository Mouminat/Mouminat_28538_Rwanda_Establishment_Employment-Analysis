-- ============================================================
-- Student: Mouminat Kampire | ID: 28538 | Group: C
-- Project: Rwanda Establishment Distribution and Employment Analysis System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase IV - Constraint violation tests
-- Run as MOUMINAT_ADMIN in GRPC_28538_MOUMINAT_ESTEMP_DB.
-- All tests use deliberately invalid values and must not alter
-- valid project data. No COMMIT is issued in this script.
-- Run with F5 (Run Script) so DBMS_OUTPUT is displayed.
-- ============================================================

SET SERVEROUTPUT ON;

PROMPT 1. Constraint metadata: all enabled and validated constraints
SELECT constraint_type, status, validated, COUNT(*) AS constraint_count
FROM user_constraints
WHERE table_name IN (
  'PROVINCE','DISTRICT','ECONOMIC_ACTIVITY','ESTABLISHMENT','EMPLOYMENT',
  'ACCOUNTING_BOOK','ESTABLISHMENT_ACCOUNTING_BOOK',
  'REGISTRATION_INSTITUTION','ESTABLISHMENT_REGISTRATION',
  'TAX_TYPE','ESTABLISHMENT_TAX'
)
GROUP BY constraint_type, status, validated
ORDER BY constraint_type, status, validated;

PROMPT 2. Test NOT NULL constraint
DECLARE
BEGIN
  BEGIN
    INSERT INTO province (province_code, province_name)
    VALUES (NULL, 'ZZ_TEST_NOT_NULL');
    RAISE_APPLICATION_ERROR(-20001, 'FAIL: NOT NULL constraint did not reject NULL.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE = -1400 THEN
        DBMS_OUTPUT.PUT_LINE('PASS: NOT NULL rejected a NULL province_code.');
      ELSE
        RAISE;
      END IF;
  END;
END;
/

PROMPT 3. Test primary-key uniqueness
DECLARE
  v_id province.province_id%TYPE;
BEGIN
  SELECT MIN(province_id) INTO v_id FROM province;
  BEGIN
    INSERT INTO province (province_id, province_code, province_name)
    VALUES (v_id, -8, 'ZZ_TEST_DUP_PK');
    RAISE_APPLICATION_ERROR(-20002, 'FAIL: duplicate primary key was accepted.');
  EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
      DBMS_OUTPUT.PUT_LINE('PASS: duplicate province primary key was rejected.');
  END;
END;
/

PROMPT 4. Test UNIQUE constraint
DECLARE
  v_code province.province_code%TYPE;
BEGIN
  SELECT MIN(province_code) INTO v_code FROM province;
  BEGIN
    INSERT INTO province (province_code, province_name)
    VALUES (v_code, 'ZZ_TEST_DUP_UNIQUE');
    RAISE_APPLICATION_ERROR(-20003, 'FAIL: duplicate province_code was accepted.');
  EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
      DBMS_OUTPUT.PUT_LINE('PASS: duplicate province_code was rejected.');
  END;
END;
/

PROMPT 5. Test FOREIGN KEY constraint
DECLARE
BEGIN
  BEGIN
    INSERT INTO district (district_code, district_name, province_id)
    VALUES (-998, 'ZZ_TEST_BAD_FK', -999999);
    RAISE_APPLICATION_ERROR(-20004, 'FAIL: invalid province foreign key was accepted.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE = -2291 THEN
        DBMS_OUTPUT.PUT_LINE('PASS: invalid district.province_id was rejected.');
      ELSE
        RAISE;
      END IF;
  END;
END;
/

PROMPT 6. Test CHECK constraint
DECLARE
  v_district_id district.district_id%TYPE;
BEGIN
  SELECT MIN(district_id) INTO v_district_id FROM district;
  IF v_district_id IS NULL THEN
    RAISE_APPLICATION_ERROR(-20005, 'Cannot run CHECK test: DISTRICT has no rows.');
  END IF;
  BEGIN
    INSERT INTO establishment (district_id, manager_age)
    VALUES (v_district_id, -1);
    RAISE_APPLICATION_ERROR(-20006, 'FAIL: negative manager_age was accepted.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE = -2290 THEN
        DBMS_OUTPUT.PUT_LINE('PASS: CHECK rejected negative manager_age.');
      ELSE
        RAISE;
      END IF;
  END;
END;
/

PROMPT Constraint violation tests completed. Expected: five PASS messages.
