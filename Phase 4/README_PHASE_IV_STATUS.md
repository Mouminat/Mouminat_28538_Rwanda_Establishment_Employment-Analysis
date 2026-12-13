# Phase IV implementation status

Project: Rwanda Establishment Distribution and Employment Analysis System  
Student: Mouminat Kampire | ID: 28538 | Group: C  
Course: INSY 8311 - Database Development with PL/SQL  
Database: Oracle Database 21c XE | Schema: `MOUMINAT_ADMIN`  
PDB: `GRPC_28538_MOUMINAT_ESTEMP_DB`

## Included in this working package

- `docs/design/data_dictionary.md` - updated physical data dictionary, including the verified accounting-book F meaning and the actual registration/tax reconciliation decisions.
- `database/ddl/01_create_tables.sql` through `04_views.sql` - existing DDL scripts, with the required student header on each script.
- `database/dml/05_staging_load.sql` - raw staging table creation script and SQL Developer import instructions. The CSV import itself is performed in SQL Developer, not by this DDL statement.
- `database/tests/08_constraint_tests.sql` - controlled tests for NOT NULL, PK, UNIQUE, FK and CHECK violations.
- `database/tests/09_cascade_tests.sql` - synthetic-data tests for CASCADE, SET NULL and NO ACTION. The test rolls back.
- `database/tests/10_validation.sql` - read-only row-count, orphan, employment arithmetic, constraint, view and index checks.
- `queries/phase4_test_queries.sql` - JOIN, GROUP BY, subquery and view examples.

## Not yet included: two scripts requiring reconciliation with the scripts actually executed

- `database/dml/06_clean.sql`
- `database/dml/07_load_tables.sql`

These must be assembled from the exact cleaning and loading SQL used in the working database. In particular, `07_load_tables.sql` must contain the verified reference-data, establishment/employment, mapping and three junction-table load logic in parent-before-child order. It must be a clean-install script and must **not** be run against the already populated project database. Do not substitute a guessed script: doing so could duplicate the 269,326 loaded rows or change the documented source reconciliation decisions.

## Current verified loaded results

- Raw staging: 269,326 rows; clean staging: 269,326 rows.
- `ESTABLISHMENT`: 269,326 rows.
- `EMPLOYMENT`: 269,326 rows.
- `STG_ESTABLISHMENT_MAP`: 269,326 rows.
- Accounting-book junction: 76,866 rows.
- Registration junction: 858,296 rows.
- Tax junction: 340,492 rows.

The three junction-table distributions and their source reconciliation rules are documented in `docs/design/data_dictionary.md`.

## Evidence still to capture in SQL Developer

Run the constraint, cascade and validation scripts only after reviewing them. Save result screenshots under `screenshots/`, with the connected PDB name visible. Do not rerun the raw import or main data loader against the populated database.
