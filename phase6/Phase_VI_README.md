# Phase VI --- Date Policy, Auditing, Security and Performance Analysis

**Course:** INSY 8311 --- Database Development with PL/SQL\
**Project:** Rwanda Establishment Distribution and Employment Analysis
System\
**Student:** Mouminat Kampire\
**Student ID:** 28538\
**Group:** C\
**Database:** Oracle Database 21c XE\
**Connected database user used during testing:** `MOUMINAT_ADMIN`

------------------------------------------------------------------------

## 1. Phase VI objectives

Phase VI implements and tests controls for the `EMPLOYMENT` table. The
main objectives are to:

1.  Maintain a holiday calendar and enforce a date-based DML policy.
2.  Provide functions that identify weekdays, public holidays and
    restricted dates.
3.  Use simple triggers to prevent prohibited `INSERT`, `UPDATE` and
    `DELETE` statements.
4.  Use a compound trigger to record successful permitted DML
    statements.
5.  Maintain an audit log, including attempts that are rejected.
6.  Configure least-privilege reporting roles and demonstrate safe
    dynamic SQL using bind variables.
7.  Use SQL Trace and TKPROF to examine query performance.
8.  Compile the Phase VI objects and summarize test results and
    limitations.

## 2. Holiday calendar and date rule

The `HOLIDAYS` table stores public holiday dates and their names. The
policy implemented for `EMPLOYMENT` is:

-   DML is prohibited Monday through Friday.
-   DML is prohibited on a public holiday, including when the holiday
    falls on a weekend.
-   DML is permitted on Saturday and Sunday only when the date is not a
    public holiday.
-   The policy controls `INSERT`, `UPDATE` and `DELETE`; it does not
    prevent ordinary `SELECT` access.

The test run confirmed that **12 December 2026**, a Saturday, was not
restricted before the temporary test holiday was inserted. A temporary
public holiday was then inserted for the test date to simulate a
restricted date without changing the system clock.

The temporary test records named `TEMP AUDIT TEST` and `TEMP DML TEST`
were subsequently checked and were absent from `HOLIDAYS`. The audit
evidence was retained.

**Important:** The test confirms the policy's behavior using the holiday
calendar. The holiday table should contain accurate, approved public
holiday data for the dates on which the system is used.

## 3. Date-checking functions

The following functions implement the date policy:

  --------------------------------------------------------------------------------
  Function                         Purpose                 NULL handling
  -------------------------------- ----------------------- -----------------------
  `FN_IS_WEEKDAY(p_date)`          Returns `Y` for         Raises application
                                   Monday--Friday and `N`  error `-20101`.
                                   for Saturday--Sunday.   

  `FN_IS_PUBLIC_HOLIDAY(p_date)`   Checks whether the date Raises application
                                   exists in `HOLIDAYS`    error `-20103`.
                                   with `is_public = 'Y'`. 

  `FN_IS_RESTRICTED_DAY(p_date)`   Returns `Y` when the    Its behavior is
                                   date is a weekday or    governed by the called
                                   public holiday;         functions; unexpected
                                   otherwise returns `N`.  errors are handled with
                                                           `-20105`.
  --------------------------------------------------------------------------------

The weekday function uses English day abbreviations through
`NLS_DATE_LANGUAGE=ENGLISH`, avoiding dependence on the session's
language setting. The functions also include application-error handling
for unexpected failures.

### Date-policy test evidence

The test output showed:

  Date          Day          Weekday?                         Restricted?
  ------------- ---------- ---------- -----------------------------------
  11-Dec-2026   Friday              Y                                   Y
  12-Dec-2026   Saturday            N   N (before temporary holiday test)

A temporary public holiday was then added for 12-Dec-2026. With that row
present, the date was treated as restricted. The temporary row was
removed after the DML tests.

## 4. Simple triggers

Three `BEFORE` statement triggers enforce the policy on `EMPLOYMENT`:

  Trigger               Event           Rejection error
  --------------------- --------------- -----------------
  `TRG_EMP_BI_POLICY`   Before INSERT   `-20111`
  `TRG_EMP_BU_POLICY`   Before UPDATE   `-20112`
  `TRG_EMP_BD_POLICY`   Before DELETE   `-20113`

When the date is restricted, each trigger records a `DENIED` audit event
and raises its corresponding application error. This prevents the DML
statement from proceeding.

### DML rejection test results

A temporary public holiday was inserted for the test date. The following
statements were then attempted:

``` sql
UPDATE employment
SET total_workers = total_workers
WHERE 1 = 0;
```

``` sql
INSERT INTO employment (establishment_id)
SELECT -1
FROM dual
WHERE 1 = 0;
```

``` sql
DELETE FROM employment
WHERE 1 = 0;
```

The database rejected the statements with:

-   `ORA-20112` for UPDATE.
-   `ORA-20111` for INSERT.
-   `ORA-20113` for DELETE.

The statements used `WHERE 1 = 0`, so they affected no employment rows.
This safely tested statement-level trigger enforcement and audit
behavior without changing employment data. It does **not** demonstrate
successful modification or deletion of a real employment row.

## 5. Compound trigger and audit log

`TRG_EMP_AUDIT_COMPOUND` is a compound trigger that records an `ALLOWED`
event after a permitted DML statement completes. It records one event
per successful statement, rather than one event per affected row.

`EMPLOYMENT_AUDIT_LOG` stores audit information, including the database
user, operation, result status, timestamp and detail message.

The procedure `P_LOG_EMPLOYMENT_ATTEMPT` uses an autonomous transaction.
This allows a denied attempt to be recorded and committed independently,
even when the original DML statement is rejected and rolled back.

### Verified audit records

The audit query returned these records:

    Audit ID Operation   Status    Detail
  ---------- ----------- --------- --------------------------------------------
           1 UPDATE      ALLOWED   Statement passed the date-policy triggers.
           2 UPDATE      DENIED    Weekday/public holiday restriction.
           3 INSERT      DENIED    Weekday/public holiday restriction.
           4 DELETE      DENIED    Weekday/public holiday restriction.
           5 DELETE      DENIED    Weekday/public holiday restriction.

The `ALLOWED` record came from this permitted Saturday statement:

``` sql
UPDATE employment
SET total_workers = total_workers
WHERE 1 = 0;
```

It affected zero rows but successfully exercised statement-level audit
logging.

The two DELETE records represent two rejected DELETE attempts. The audit
records remained available after the temporary holiday test data was
removed.

## 6. Security and SQL injection protection

### 6.1 Reporting roles

The security script creates two least-privilege roles:

-   `ESTEMP_READ_ROLE`
-   `ESTEMP_ANALYST_ROLE`

The read role receives `SELECT` privileges on the approved reporting
views. The analyst role receives `SELECT` privileges on the approved
snapshots and `EXECUTE` privileges on approved reporting routines.

The script does not grant these roles direct `INSERT`, `UPDATE` or
`DELETE` privileges on `EMPLOYMENT`.

### Verified security configuration

-   Both roles were confirmed in `DBA_ROLES`.
-   A query against `DBA_TAB_PRIVS` returned no direct table-level
    grants on `EMPLOYMENT` to either reporting role.

**Limitation:** The roles were created, but the script's example grant
to a separate reporting account is commented out. A separate
least-privilege user was not used to test access. Therefore, this phase
confirms role creation and the absence of direct DML grants to those
roles; it does not claim that end-to-end permission enforcement was
tested through a separate user. The check of `DBA_TAB_PRIVS` also does
not, by itself, rule out privileges inherited through other roles or
system privileges.

### 6.2 Safe dynamic SQL

The procedure `P_SAFE_DISTRICT_LOOKUP` accepts a district ID and returns
a `SYS_REFCURSOR`. It uses a bind placeholder and supplies the input
separately:

``` sql
OPEN p_result FOR
    'SELECT establishment_id, district_id, activity_id
     FROM establishment
     WHERE district_id = :id'
USING p_district_id;
```

The input is not concatenated into the SQL statement. Oracle therefore
treats the supplied district ID as a value, not as executable SQL text.

### Procedure tests

  ---------------------------------------------------------------------------
  Test                                Observed result
  ----------------------------------- ---------------------------------------
  NULL district ID                    Rejected with
                                      `ORA-20120: District ID is required.`

  Valid district ID `1`               Lookup returned establishment ID `86`,
                                      district ID `1`, activity ID `7`.

  Text `1 OR 1=1` supplied to numeric Rejected with `ORA-06502`
  parameter                           character-to-number conversion error.

  Compiled source inspection          Confirmed `:id` and
                                      `USING p_district_id`.
  ---------------------------------------------------------------------------

The compiled source was inspected in `USER_SOURCE` and confirmed to
contain the bind-variable implementation.

**Limitation:** The text-input test demonstrates that a non-numeric
value is rejected by the numeric parameter. It is not, on its own, a
complete adversarial SQL injection test. The main SQL injection
protection evidenced here is the use of a bind variable. A separate
reporting-user authorization test and a broader security penetration
test remain outside the verified results.

## 7. SQL Trace and TKPROF performance analysis

SQL Trace was used to capture the execution of two reporting queries.
The trace was processed using TKPROF. The TKPROF report was generated on
**11-Dec-2026** and references the trace file:

`xe_ora_1344.trc`

### 7.1 Query 1 --- Establishment count by district

The query joins `DISTRICT` to `ESTABLISHMENT`, counts establishments by
district and sorts the result by establishment count.

  Metric                        TKPROF result
  --------------------------- ---------------
  CPU time                       0.16 seconds
  Elapsed time                   0.22 seconds
  Physical reads (`disk`)                   0
  Consistent gets (`query`)             1,678
  Rows processed                           60

The execution plan included an index fast full scan on
`IX_ESTABLISHMENT_DISTRICT`, an outer hash join, hash aggregation and
sorting.

### 7.2 Query 2 --- Employment totals by district

The query joins `DISTRICT`, `ESTABLISHMENT` and `EMPLOYMENT`, sums the
worker totals by district and sorts the results.

  Metric                        TKPROF result
  --------------------------- ---------------
  CPU time                       0.22 seconds
  Elapsed time                   0.38 seconds
  Physical reads (`disk`)                   0
  Consistent gets (`query`)             9,556
  Rows processed                           60

The execution plan included full table scans of `ESTABLISHMENT` and
`EMPLOYMENT`, followed by a hash join, hash aggregation and sorting.

### 7.3 Comparison and interpretation

Query 2 used approximately **1.73 times** the elapsed time and **5.69
times** the consistent gets of Query 1 in this trace run. Both queries
returned 60 rows.

The higher consistent-get count for Query 2 reflects the additional
table data and join work required to calculate employment totals. It
should not be described as being 5.69 times slower: consistent gets
measure logical buffer reads, not elapsed time.

The report's overall total for non-recursive statements was 0.38 seconds
CPU time and 0.61 seconds elapsed time. The trace file's reported 95
seconds is the total trace-session duration, including time outside the
execution of the two measured queries; it is not the elapsed time of
either query.

These measurements describe this particular test run and database
environment. They are not a universal performance guarantee.

## 8. Compilation check

The Phase VI compilation check returned **11 objects**, all with status
`VALID`:

  --------------------------------------------------------------------------------
  Object type           Objects                                              Count
  --------------------- ----------------------------- ----------------------------
  Functions             `FN_IS_PUBLIC_HOLIDAY`,                                  3
                        `FN_IS_RESTRICTED_DAY`,       
                        `FN_IS_WEEKDAY`               

  Procedures            `P_LOG_EMPLOYMENT_ATTEMPT`,                              2
                        `P_SAFE_DISTRICT_LOOKUP`      

  Tables                `EMPLOYMENT_AUDIT_LOG`,                                  2
                        `HOLIDAYS`                    

  Triggers              `TRG_EMP_AUDIT_COMPOUND`,                                4
                        `TRG_EMP_BD_POLICY`,          
                        `TRG_EMP_BI_POLICY`,          
                        `TRG_EMP_BU_POLICY`           

  **Total**             **All listed objects VALID**                        **11**
  --------------------------------------------------------------------------------

This confirms that all listed Phase VI functions, procedures, tables and
triggers were valid at the time of the check.

## 9. Conclusion and limitations

Phase VI implemented a date-based DML policy for `EMPLOYMENT`,
date-checking functions, three simple enforcement triggers, a compound
audit trigger, an autonomous audit logger, reporting roles and a
bind-variable-based lookup procedure. The tests confirmed that
restricted INSERT, UPDATE and DELETE statements were rejected and that
both allowed and denied statement attempts were recorded. The safe
lookup procedure rejected NULL input and returned a result for a valid
district ID. TKPROF provided measured execution statistics for two
reporting queries. All 11 listed Phase VI objects compiled with status
`VALID`.

The following limitations must remain clear:

1.  DML trigger tests used zero-row statements. They verified
    statement-level trigger behavior without changing employment rows;
    they did not test actual row modifications.
2.  Separate-user permission enforcement was not tested because no
    separate reporting account was used.
3.  The bind-variable implementation was verified, but a comprehensive
    SQL injection penetration test was not performed.
4.  The holiday calendar must be maintained with accurate official
    public holiday dates.
5.  TKPROF measurements represent one execution environment and one test
    run; performance may differ under other workloads.

Overall, the verified results demonstrate that the Phase VI database
objects compile and that the implemented date policy, statement-level
audit behavior and safe lookup procedure work as tested.

------------------------------------------------------------------------

## Evidence to retain

Keep the following evidence with the Phase VI submission:

-   SQL scripts: `01_tables.sql` through `08_compile_check.sql`.
-   Output showing the date-policy function results.
-   Output showing rejected INSERT, UPDATE and DELETE attempts.
-   Audit query output showing the ALLOWED and DENIED records.
-   Output confirming both roles exist and showing no direct
    `EMPLOYMENT` grants to those roles.
-   NULL and valid-input procedure test outputs.
-   `USER_SOURCE` output showing the bind variable and `USING` clause.
-   The compilation check showing all 11 objects as `VALID`.
-   The TKPROF `.prf` report and, if available, its original `.trc`
    trace file.
