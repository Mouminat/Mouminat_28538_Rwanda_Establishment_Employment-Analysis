# Rwanda Establishment Distribution and Employment Analysis System

## Project Overview

The **Rwanda Establishment Distribution and Employment Analysis System** is a database and analytics project developed for **INSY 8311 – Database Development with PL/SQL**.

The project uses the **Rwanda Establishment Census 2023**, published by the National Institute of Statistics of Rwanda (NISR). It stores and organizes establishment information in Oracle Database, applies PL/SQL routines for reporting and analysis, enforces database rules, records selected database operations, and presents results through an interactive Streamlit dashboard.

The dashboard provides read-only access to establishment and employment summaries. The database remains responsible for enforcing permissions and business rules.

## Project Information

| Item | Details |
|---|---|
| Project | Rwanda Establishment Distribution and Employment Analysis System |
| Student | Mouminat Kampire Uwababyeyi|
| Student ID | 28538 |
| Group | C |
| Course | INSY 8311 – Database Development with PL/SQL |
| Instructor | Eric Maniraguha |
| Database | Oracle Database 21c XE |
| Dashboard | Python, Streamlit, Pandas and python-oracledb |
| Data source | NISR Rwanda Establishment Census 2023 |

## Problem Statement

Establishment and employment information is more useful when it is stored in a structured database and can be explored through clear summaries. Working directly with raw data or individual SQL queries can make it difficult for users to compare districts, economic activities, establishment sizes and employment.

This project organizes the census data in Oracle and provides database reports and a dashboard to make these summaries easier to access.

## Project Objectives

- Store establishment census data in a structured relational database.
- Design and document the database using normalization, an ERD and a data dictionary.
- Clean and load the source data into Oracle tables.
- Use PL/SQL procedures, functions, packages and analytical SQL for reporting.
- Apply database rules, access control and audit logging.
- Provide an interactive, read-only dashboard connected to Oracle.
- Present establishment distribution and employment information in an understandable form.

## Data Source and Results

**Source:** National Institute of Statistics of Rwanda (NISR), Rwanda Establishment Census 2023.

**Dataset catalogue:**  
[https://statistics.gov.rw/data-sources/censuses/Establishment-Census/establishment-census-2023](url)

The implemented database and dashboard currently report:

| Measure | Result |
|---|---:|
| Establishments | 269,326 |
| Districts represented | 30 |
| Economic activity categories | 19 |
| Total workers | 927,739 |

Employment totals are based on the employment summary view used by the project. Establishment-size categories are displayed using the source category codes. Labels should only be added where supported by the official source documentation.

**Microdata catalogue:**
[https://microdata.statistics.gov.rw/index.php/catalog/112/overview](url)

## System Components

### 1. Oracle Database

The project uses Oracle Database 21c XE and a dedicated project pluggable database (PDB). The schema contains the project tables, views, PL/SQL program units, triggers, roles and audit objects.

### 2. Database Design

The database design work includes:

- Data quality assessment.
- Normalization from Unnormalized Form (UNF) to Third Normal Form (3NF).
- Entity Relationship Diagram (ERD).
- Data dictionary.
- Relational tables and relationships.

The design and database documentation are organized within the relevant project phase folders.
[link of UML](https://drive.google.com/file/d/1dUon5WKpqdkCQ5TzlfpPnccoVQjUgC4D/view?usp=sharing)

[link of ERD](https://drive.google.com/file/d/1GOv_jzP0bezLdo5vftNYuErf7I1qwaAs/view?usp=sharing)
### 3. PL/SQL Reporting and Analysis

The project includes procedures, functions, a reporting package and analytical SQL.


Implemented reporting procedures include:

- `P_REFRESH_DISTRICT_SNAPSHOT`
- `P_REFRESH_ACTIVITY_SNAPSHOT`
- `P_OPEN_DISTRICT_REPORT`

Implemented functions include:

- `F_ESTABLISHMENT_COUNT`
- `F_WORKERS_BY_DISTRICT`
- `F_DISTRICT_ESTABLISHMENT_PCT`

The package `PKG_ESTABLISHMENT_REPORTS` groups related reporting operations.

Analytical queries use SQL window functions, including:

- `ROW_NUMBER()` to rank districts within provinces.
- `LAG()` to compare a district with the previous row in a ranking.
- `RANK()` to rank economic activities.
- A cumulative `SUM()` window calculation.

The SQL implementation is organized under the relevant phase folders, particularly `phase5/` and `phase6/`.

### 4. Security, Rules and Auditing

The project applies database-level controls to employment data.

The employment policy triggers are:

- `TRG_EMP_BI_POLICY` checks INSERT operations on `EMPLOYMENT`.
- `TRG_EMP_BU_POLICY` checks UPDATE operations on `EMPLOYMENT`.
- `TRG_EMP_BD_POLICY` checks DELETE operations on `EMPLOYMENT`.

The project also includes:

- `FN_IS_WEEKDAY` identifies weekdays.
- `FN_IS_PUBLIC_HOLIDAY` checks the `HOLIDAYS` table for public holidays.
- `FN_IS_RESTRICTED_DAY` combines the weekday and public-holiday checks.
- `P_LOG_EMPLOYMENT_ATTEMPT` records operation details in `EMPLOYMENT_AUDIT_LOG`.

Role-based access is configured through `ESTEMP_READ_ROLE` and `ESTEMP_ANALYST_ROLE`. The dashboard connects using `ESTEMP_DASH_USER`, which has `CREATE SESSION` and the read role rather than using the schema owner account.

The procedure `P_SAFE_DISTRICT_LOOKUP` uses a bind variable and a `USING` clause to pass the district identifier as a value rather than concatenating user input into dynamic SQL.

**Verification note:** The current date-policy functions were checked using a Monday and a Saturday test date. The Monday returned `restricted = Y`; the Saturday returned `restricted = N`. The audit table also contains historical DENIED records dated Saturday, 12 December 2026. The reason for those historical records was not established by the available evidence, so they should not be treated as proof that the current policy denied operations on that Saturday.

### 5. Interactive Dashboard

The dashboard is built with Python and Streamlit. It connects to the Oracle PDB and reads from schema-qualified reporting views.

The dashboard includes five pages:

1. National Overview
2. District Distribution
3. Economic Activities
4. Establishment Size
5. Employment Analysis

Users can explore the displayed summaries and download supported data as CSV files. The dashboard is read-only and does not provide INSERT, UPDATE or DELETE actions.

## Technology Stack

- **Oracle Database 21c XE** – relational database.
- **PL/SQL** – stored procedures, functions, packages and triggers.
- **Python 3.14** – dashboard application runtime.
- **Streamlit 1.68.0** – interactive dashboard.
- **Pandas 3.1.2** – tabular data handling.
- **python-oracledb 26.2.0** – Python connection to Oracle.
- **Oracle SQL Developer** – database development and testing.
- **draw.io** – project diagrams.

## Repository Structure

The repository is organized into project phases, documentation, database implementation files, verification scripts and the dashboard.

```text
PROJECT ROOT/
├── README.md
├── .gitignore
├── Phase 0 Project pl_Sql Proposal/
│   ├── README.md
│   ├── data/
│   ├── docs/
│   ├── innovation/
│   ├── screenshots/
│   └── sql/
├── Phase 1/
│   ├── Docs/
│   └── README .md
├── Phase 2/
│   ├── Data/
│   └── docs/
├── Phase 3/
│   ├── database/
│   └── screenshoot/
├── Phase 4/
│   ├── README_PHASE_IV_STATUS.md
│   ├── database/
│   ├── docs/
│   ├── queries/
│   └── screenshots/
├── dashboard/
│   └── app.py
├── doc/
│   └── pipeline/
├── docs/
│   ├── phase6_report.pdf
│   ├── pipeline/
│   │   ├── data_pipeline.png
│   │   └── README.md
│   └── presentation/
│       └── Rwanda_Establishment_Employment_Analytics_Presentation.pptx
├── phase5/
│   ├── SQL scripts
│   ├── Phase_V_README.md
│   └── Screenshoot/
├── phase6/
│   ├── SQL scripts
│   ├── Phase_VI_README.md
│   ├── Screenshoot/
│   ├── docs/
│   └── tests/
└── test_oracle.py
```

The folders contain the project proposal, business process documentation, source dataset, database design, Oracle setup, data loading, PL/SQL implementation, security, auditing, verification scripts and final dashboard deliverables.

## Installation and Configuration

### Requirements

Install or configure:

- Oracle Database 21c XE.
- Oracle SQL Developer.
- Python 3.14.
- The Python packages listed below.

Install the dashboard dependencies:

```bash
python -m pip install streamlit==1.68.0 pandas==3.1.2 oracledb==26.2.0 python-dotenv
```

If using the Python installation configured for this project on Windows:

```bash
C:/Python314/python.exe -m pip install streamlit==1.68.0 pandas==3.1.2 oracledb==26.2.0 python-dotenv
```

### Database Connection

The dashboard reads its connection settings from a `.env` file in the project root. Create this file locally and provide the credentials for the restricted dashboard account.

```env
ORACLE_USER=ESTEMP_DASH_USER
ORACLE_PASSWORD=YOUR_PRIVATE_PASSWORD
ORACLE_DSN=localhost:1521/grpc_28538_mouminat_estemp_db
```

Replace `YOUR_PRIVATE_PASSWORD` with the password configured locally for `ESTEMP_DASH_USER`.

**Security:** Do not commit `.env` to GitHub. Do not put database passwords in source code, screenshots, documentation or presentations. The `.env.example` file may contain variable names and placeholder values only.

### Running the Dashboard

From the project root, run:

```bash
C:/Python314/python.exe -m streamlit run dashboard/app.py
```

Open the local URL printed by Streamlit in the terminal.

In the verified project setup, the dashboard ran at:

```text
[http://localhost:8504](http://localhost:8501)
```

The port may differ if another application is already using it.

## Database Setup and Execution

Run the SQL setup scripts using Oracle SQL Developer with the appropriate database administrator privileges. Then connect to the project schema to run the project objects, data loading, PL/SQL routines, triggers, grants and verification scripts.

The database implementation and scripts are organized within the relevant project phase folders. Follow the actual filenames and dependencies in those folders; do not run scripts in an arbitrary order.

After database setup:

1. Confirm that the project PDB is open and the project schema is accessible.
2. Run the data preparation and loading scripts in their documented order.
3. Compile and verify the procedures, functions, package and triggers.
4. Apply the required roles and object privileges.
5. Run the SQL tests and review their results.
6. Configure the dashboard `.env` file locally.
7. Start the Streamlit dashboard and confirm the Oracle connection.

## Data Pipeline

The project data pipeline contains eight stages:

1. **Data source** – NISR Rwanda Establishment Census 2023.
2. **Quality check and design** – data quality checks, normalization, ERD and data dictionary.
3. **Database** – Oracle PDB, users and tablespaces.
4. **Cleaning and loading** – data transformation and loading into database tables.
5. **Business logic** – procedures, functions, packages and analytical SQL.
6. **Rules, security and auditing** – triggers, access control and audit logging.
7. **Innovation** – Streamlit dashboard connected to the Oracle database.
8. **Final results** – dashboard summaries and establishment and employment insights.

See `docs/pipeline/data_pipeline.png` and `docs/pipeline/README.md`
[link]
(https://drive.google.com/file/d/1e6siPfkpS5n7wO-KoY1ot_uY62Zd2IhH/view?usp=sharing)

## Presentation

The project presentation is available here:

[View PowerPoint Presentation](docs/presentation/Rwanda_Establishment_Employment_Analytics_Presentation.pptx)

The presentation introduces the project problem, solution, database design, PL/SQL implementation, security, dashboard and results.

## Challenges and Lessons

The project involved several implementation and integration challenges:

- **Data quality and relational design:** Source data needed to be assessed and organized before it could be used consistently in the database.
- **Database and dashboard integration:** The dashboard initially encountered view-access errors. The connection was corrected to use schema-qualified views and a dedicated read-only account.
- **Privilege management:** Separate read and analyst roles were used to control access to database objects.
- **Security verification:** Policy functions, triggers, access privileges and bind-variable use were inspected and tested. Historical audit records were kept distinct from current date-policy test results.
- **Application configuration:** Database credentials were moved to a local `.env` file rather than being placed directly in the application source.

## Future Improvements

- Add comparisons across multiple census periods when comparable datasets become available.
- Provide additional dashboard filters and reporting options.
- Improve audit-log monitoring and reporting.
- Extend access through additional approved roles where required.
- Add further automated tests for data quality, reporting and security controls.

## References

- - National Institute of Statistics of Rwanda (NISR). (2023).
  *Rwanda Establishment Census 2023*.
  https://statistics.gov.rw/data-sources/censuses/Establishment-Census/establishment-census-2023
- Oracle. *Oracle Database 21c Documentation*. https://docs.oracle.com/en/database/oracle/oracle-database/21/
- Streamlit. *Streamlit Documentation*. https://docs.streamlit.io/
- Python Software Foundation. *Python Documentation*. https://docs.python.org/3/

## Project Demonstration

The project demonstration should show:

1. The GitHub repository and project README.
2. The project Oracle PDB and database structure.
3. Selected PL/SQL procedures, functions and package.
4. A trigger restriction and corresponding audit evidence.
5. The live Streamlit dashboard connected to Oracle.
