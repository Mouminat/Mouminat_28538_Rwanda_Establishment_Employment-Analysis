# Phase V --- PL/SQL Development: Design Answers

**Student:** Mouminat Kampire\
**Student ID:** 28538\
**Group:** C\
**Schema:** `MOUMINAT_PROJECT`\
**Project:** Rwanda Establishment Distribution and Employment Analysis
System

## 1. Which business problem does each procedure and function solve, and why should that logic live in the database?

The project needs repeatable summaries of establishments and workers by
district and economic activity.

-   `P_REFRESH_DISTRICT_SNAPSHOT` refreshes the district-level summary.
-   `P_REFRESH_ACTIVITY_SNAPSHOT` refreshes the economic-activity
    summary.
-   `P_OPEN_DISTRICT_REPORT` returns a district report for a selected
    province through a `SYS_REFCURSOR`.
-   `F_ESTABLISHMENT_COUNT` returns establishment counts.
-   `F_WORKERS_BY_DISTRICT` returns worker totals for a district.
-   `F_DISTRICT_ESTABLISHMENT_PCT` calculates a district's percentage
    contribution.

Keeping this logic in PL/SQL centralizes business rules close to the
data, avoids duplicating calculations in different applications, and
reduces unnecessary data transfer.

## 2. How will your code keep working if the data type or size of a column changes later?

Use `%TYPE` for variables and parameters based on table columns, and
`%ROWTYPE` for records representing complete table rows. These
declarations follow the underlying column definitions when they change.
Dependent SQL statements and objects must still be retested after a
schema change.

## 3. Which values in your code might change in the future, and how will you avoid writing them directly into the code?

Province, district, and economic-activity values should be read from
database tables rather than hard-coded. Establishment and worker totals
must always be calculated from the current source data. Snapshot dates
should be supplied as parameters or generated consistently. Values that
represent changing business policy should be stored as data or
configuration rather than repeated as literals.

## 4. Which Oracle errors can each subprogram raise, and how will you turn them into messages a user can understand?

Possible errors include missing records (`NO_DATA_FOUND`), duplicate
values (`DUP_VAL_ON_INDEX`), invalid input, constraint violations, and
unexpected database errors. The program should validate inputs and raise
meaningful application errors for expected problems. Unexpected errors
should retain useful context and should not be silently ignored. The
actual test output should be recorded for each invalid-input case.

## 5. Where should each COMMIT happen: inside the procedure or in the program that calls it? Why?

The snapshot refresh procedures are designed as complete units of work.
They use a savepoint, commit after successful refresh, and roll back to
the savepoint if the refresh fails. They also record the run in
`P5_RUN_LOG`. Read-only reporting procedures should not commit. An
internal commit is a deliberate design choice because it also limits the
caller's ability to roll back earlier work in the same transaction.

## 6. What does each window-function result tell you about your business, and what decision could someone make from it?

-   `ROW_NUMBER` assigns a unique position to districts within each
    province, helping identify the leading districts.
-   `RANK` ranks districts while preserving ties.
-   `LAG` compares a district's value with the previous row in the
    selected ordering.
-   Running `SUM` shows cumulative contribution across the ordered rows.

These results can help decision-makers compare districts, identify
high-contribution areas, and understand cumulative regional totals. Each
query's partition and ordering rules determine what the result means.

## 7. How will you prove that every object you created compiled without errors?

Run the compile-check script and inspect `USER_OBJECTS` for
`STATUS = 'VALID'`. Inspect `USER_ERRORS` for compilation errors. The
Phase V compile-check output already obtained showed the expected
objects as `VALID`: the three functions, package specification, package
body, and three procedures. Compilation proves that Oracle accepted the
object definitions; it does not prove every business scenario works
correctly.

## 8. What naming convention will you use, and why does a convention matter?

The project uses: - `P_` for procedures. - `F_` for functions. - `PKG_`
for packages. - `P5_` for Phase V snapshot and run-log tables. - `p_`
for parameters. - `v_` or `l_` for local variables. - `c_` for cursors.

Consistent prefixes make code easier to read, distinguish object types
and variable scope, and simplify maintenance.

## Recorded Phase V execution results

The following results were already obtained during execution:

-   Source precheck: `ESTABLISHMENT` = **269,326** rows; `EMPLOYMENT` =
    **269,326** rows.
-   District snapshot: **30** rows.
-   Activity snapshot: **21** rows.
-   Kigali province summary: **64,884 establishments** and **295,672
    workers**.
-   Kigali district results:
    -   Gasabo: 25,110 establishments; 130,859 workers.
    -   Nyarugenge: 22,704 establishments; 89,758 workers.
    -   Kicukiro: 17,070 establishments; 75,055 workers.
-   Compile check: the listed Phase V functions, procedures, package
    specification and package body were reported `VALID`.

## Items to check before final submission

1.  The official instructions request one script per object in numbered
    `plsql/procedures/`, `plsql/functions/`, and `plsql/packages/`
    folders. Your current scripts group several objects together. Check
    whether your lecturer accepts the grouped files; if not, split the
    existing code without changing its logic.
2.  Make sure the repository contains the analytics queries with a short
    business question explaining each query.
3.  Add genuine screenshots showing the PDB name. Include the precheck,
    snapshot counts, procedure/function tests, package output,
    analytics, compile check, and `USER_ERRORS`.
4.  The rubric asks for normal, edge-case, invalid-input, and rollback
    tests for every relevant subprogram. Record only tests you actually
    ran. If any are missing, run those specific tests and capture the
    output.

**Important:** The execution results above are based on the outputs
already shared. This README does not claim that every possible input or
failure case has been tested.
