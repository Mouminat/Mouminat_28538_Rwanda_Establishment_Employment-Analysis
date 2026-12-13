
/*
Project: Rwanda Establishment Distribution and Employment Analysis System
Student: Mouminat Kampire
Student ID: 28538
Group: C
Course: INSY 8311 – Database Development with PL/SQL
Purpose: Inspect and verify safe district lookup using bind variables.
*/

-- 1. Inspect the safe lookup procedure
SELECT line, text
FROM user_source
WHERE name = 'P_SAFE_DISTRICT_LOOKUP'
  AND type = 'PROCEDURE'
ORDER BY line;

-- 2. Check that the procedure exists and is valid
SELECT object_name, object_type, status
FROM user_objects
WHERE object_name = 'P_SAFE_DISTRICT_LOOKUP';

-- 3. Test a valid district lookup
SET SERVEROUTPUT ON;

DECLARE
    v_result SYS_REFCURSOR;
    v_establishment_id establishment.establishment_id%TYPE;
    v_district_id establishment.district_id%TYPE;
    v_activity_id establishment.activity_id%TYPE;
BEGIN
    p_safe_district_lookup(1, v_result);

    FETCH v_result
    INTO v_establishment_id, v_district_id, v_activity_id;

    IF v_result%FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Lookup successful.');
        DBMS_OUTPUT.PUT_LINE('Establishment ID: ' || v_establishment_id);
        DBMS_OUTPUT.PUT_LINE('District ID: ' || v_district_id);
        DBMS_OUTPUT.PUT_LINE('Activity ID: ' || v_activity_id);
    ELSE
        DBMS_OUTPUT.PUT_LINE('No establishments found for district 1.');
    END IF;

    CLOSE v_result;
EXCEPTION
    WHEN OTHERS THEN
        IF v_result%ISOPEN THEN
            CLOSE v_result;
        END IF;
        DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/

-- 4. Inspect the procedure's bind-variable implementation
SELECT line, text
FROM user_source
WHERE name = 'P_SAFE_DISTRICT_LOOKUP'
  AND type = 'PROCEDURE'
  AND (UPPER(text) LIKE '%:ID%'
       OR UPPER(text) LIKE '%USING%')
ORDER BY line;
