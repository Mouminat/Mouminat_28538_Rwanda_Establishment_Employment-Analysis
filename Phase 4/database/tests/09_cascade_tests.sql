-- ============================================================
-- Student: Mouminat Kampire | ID: 28538 | Group: C
-- Project: Rwanda Establishment Distribution and Employment Analysis System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase IV - Referential action tests
-- Run as MOUMINAT_ADMIN in GRPC_28538_MOUMINAT_ESTEMP_DB.
-- Synthetic records use negative source codes and are rolled back.
-- Do not COMMIT this test. Run with F5 (Run Script).
-- ============================================================

SET SERVEROUTPUT ON;

DECLARE
  v_province_id   province.province_id%TYPE;
  v_district_id   district.district_id%TYPE;
  v_activity_id   economic_activity.activity_id%TYPE;
  v_est_id        establishment.establishment_id%TYPE;
  v_book_id       accounting_book.book_id%TYPE;
  v_inst_id       registration_institution.institution_id%TYPE;
  v_tax_id        tax_type.tax_type_id%TYPE;
  v_count         NUMBER;
  v_activity_now  establishment.activity_id%TYPE;
BEGIN
  -- Create isolated test parents.
  INSERT INTO province (province_code, province_name)
  VALUES (-9, 'ZZ_PHASE4_CASCADE_TEST')
  RETURNING province_id INTO v_province_id;

  INSERT INTO district (district_code, district_name, province_id)
  VALUES (-999, 'ZZ_PHASE4_CASCADE_TEST', v_province_id)
  RETURNING district_id INTO v_district_id;

  INSERT INTO economic_activity (activity_code, activity_name)
  VALUES (-99999, 'ZZ_PHASE4_CASCADE_TEST')
  RETURNING activity_id INTO v_activity_id;

  INSERT INTO establishment (district_id, activity_id)
  VALUES (v_district_id, v_activity_id)
  RETURNING establishment_id INTO v_est_id;

  SELECT MIN(book_id) INTO v_book_id FROM accounting_book;
  SELECT MIN(institution_id) INTO v_inst_id FROM registration_institution;
  SELECT MIN(tax_type_id) INTO v_tax_id FROM tax_type;

  IF v_book_id IS NULL OR v_inst_id IS NULL OR v_tax_id IS NULL THEN
    RAISE_APPLICATION_ERROR(-20010, 'Reference options are missing; cascade test cannot continue.');
  END IF;

  INSERT INTO employment (establishment_id, total_workers)
  VALUES (v_est_id, 0);
  INSERT INTO establishment_accounting_book (establishment_id, book_id)
  VALUES (v_est_id, v_book_id);
  INSERT INTO establishment_registration (establishment_id, institution_id)
  VALUES (v_est_id, v_inst_id);
  INSERT INTO establishment_tax (establishment_id, tax_type_id)
  VALUES (v_est_id, v_tax_id);

  -- ON DELETE SET NULL: remove the activity parent; establishment remains.
  DELETE FROM economic_activity WHERE activity_id = v_activity_id;
  SELECT activity_id INTO v_activity_now
  FROM establishment WHERE establishment_id = v_est_id;
  IF v_activity_now IS NOT NULL THEN
    RAISE_APPLICATION_ERROR(-20011, 'FAIL: ON DELETE SET NULL did not clear activity_id.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: ON DELETE SET NULL preserved the establishment and cleared activity_id.');

  -- NO ACTION: province cannot be deleted while its district references it.
  BEGIN
    DELETE FROM province WHERE province_id = v_province_id;
    RAISE_APPLICATION_ERROR(-20012, 'FAIL: NO ACTION did not block province deletion.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE = -2292 THEN
        DBMS_OUTPUT.PUT_LINE('PASS: NO ACTION blocked deletion of a province referenced by a district.');
      ELSE
        RAISE;
      END IF;
  END;

  -- ON DELETE CASCADE: deleting establishment removes all dependent rows.
  DELETE FROM establishment WHERE establishment_id = v_est_id;

  SELECT COUNT(*) INTO v_count FROM employment WHERE establishment_id = v_est_id;
  IF v_count <> 0 THEN RAISE_APPLICATION_ERROR(-20013, 'FAIL: employment row was not cascaded.'); END IF;
  SELECT COUNT(*) INTO v_count FROM establishment_accounting_book WHERE establishment_id = v_est_id;
  IF v_count <> 0 THEN RAISE_APPLICATION_ERROR(-20014, 'FAIL: accounting-book junction row was not cascaded.'); END IF;
  SELECT COUNT(*) INTO v_count FROM establishment_registration WHERE establishment_id = v_est_id;
  IF v_count <> 0 THEN RAISE_APPLICATION_ERROR(-20015, 'FAIL: registration junction row was not cascaded.'); END IF;
  SELECT COUNT(*) INTO v_count FROM establishment_tax WHERE establishment_id = v_est_id;
  IF v_count <> 0 THEN RAISE_APPLICATION_ERROR(-20016, 'FAIL: tax junction row was not cascaded.'); END IF;

  DBMS_OUTPUT.PUT_LINE('PASS: ON DELETE CASCADE removed employment and all three junction rows.');

  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('PASS: test transaction rolled back; no synthetic records were retained.');
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    RAISE;
END;
/

-- Verify the negative test codes were not retained. Expected: 0.
SELECT COUNT(*) AS TEST_PROVINCE_ROWS_REMAINING
FROM province
WHERE province_code = -9;
