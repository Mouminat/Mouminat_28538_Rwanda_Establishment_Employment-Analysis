-- INSY 8311 | Rwanda Establishment Distribution and Employment Analysis System
-- Student: Mouminat Kampire | ID: 28538 | Group: C
-- Schema: MOUMINAT_PROJECT | Oracle 21c XE

SET SERVEROUTPUT ON;
PROMPT === PHASE V PRECHECK ===
SELECT USER AS connected_user, SYS_CONTEXT('USERENV','CON_NAME') AS connected_pdb FROM dual;
SELECT table_name FROM user_tables
WHERE table_name IN ('ESTABLISHMENT','EMPLOYMENT','DISTRICT','PROVINCE','ECONOMIC_ACTIVITY')
ORDER BY table_name;
SELECT 'ESTABLISHMENT' table_name, COUNT(*) row_count FROM establishment
UNION ALL SELECT 'EMPLOYMENT', COUNT(*) FROM employment;
-- Expected from the Phase IV validation shared earlier: both source counts = 269326.
-- Stop if user/PDB is not the project connection or the counts differ.
