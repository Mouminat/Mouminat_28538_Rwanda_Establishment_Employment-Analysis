
import os
from pathlib import Path

import oracledb
import pandas as pd
import streamlit as st
from dotenv import load_dotenv


# --------------------------------------------------
# 1. PAGE CONFIGURATION
# --------------------------------------------------

st.set_page_config(
    page_title="Rwanda Establishment & Employment Analytics",
    page_icon="🇷🇼",
    layout="wide",
    initial_sidebar_state="expanded",
)

PROJECT_ROOT = Path(__file__).resolve().parent.parent
load_dotenv(PROJECT_ROOT / ".env", override=True)


# --------------------------------------------------
# 2. DESIGN AND COLOURS
# --------------------------------------------------

st.markdown(
    """
    <style>
    .stApp {
        background-color: #DCE7ED;
        color: #10243A;
    }

    [data-testid="stSidebar"] {
        background-color: #10243A;
    }

    [data-testid="stSidebar"] * {
        color: #EAF2F5;
    }

    [data-testid="stSidebar"] [data-testid="stRadio"] label {
        padding: 7px 10px;
        border-radius: 7px;
    }

    [data-testid="stSidebar"] [data-testid="stRadio"] label:hover {
        background-color: #1B3A50;
    }

    [data-testid="stMetric"] {
        background-color: #C5D7E0;
        border: 1px solid #A9C1CD;
        border-radius: 12px;
        padding: 16px;
    }

    [data-testid="stMetricLabel"] {
        color: #526477;
        font-weight: 600;
    }

    [data-testid="stMetricValue"] {
        color: #10243A;
        font-weight: 700;
    }

    h1, h2, h3 {
        color: #10243A;
    }

    [data-testid="stDataFrame"] {
        border: 1px solid #A9C1CD;
        border-radius: 8px;
    }

    hr {
        border-color: #A9C1CD;
    }
    </style>
    """,
    unsafe_allow_html=True,
)


# --------------------------------------------------
# 3. DATABASE CONNECTION
# --------------------------------------------------

def get_connection():
    username = os.getenv("ORACLE_USER")
    password = os.getenv("ORACLE_PASSWORD")
    dsn = os.getenv("ORACLE_DSN")

    if not username or not password or not dsn:
        raise ValueError(
            "Missing Oracle configuration. "
            "Check ORACLE_USER, ORACLE_PASSWORD "
            "and ORACLE_DSN in the project root .env file."
        )

    return oracledb.connect(
        user=username,
        password=password,
        dsn=dsn,
    )


# --------------------------------------------------
# 4. LOAD DATA FROM ORACLE
# --------------------------------------------------

def load_dashboard_data():

    queries = {
        "National overview": """
            SELECT
                COUNT(*) AS total_establishments,
                COUNT(DISTINCT district_id) AS total_districts,
                COUNT(DISTINCT activity_id) AS total_activities
            FROM MOUMINAT_ADMIN.VW_ESTABLISHMENT_DETAILS
        """,

        "District distribution": """
            SELECT
                district_name,
                COUNT(*) AS total_establishments
            FROM MOUMINAT_ADMIN.VW_ESTABLISHMENT_DETAILS
            GROUP BY district_name
            ORDER BY total_establishments DESC
        """,

        "Economic activities": """
            SELECT
                activity_name,
                COUNT(*) AS total_establishments
            FROM MOUMINAT_ADMIN.VW_ESTABLISHMENT_DETAILS
            GROUP BY activity_name
            ORDER BY total_establishments DESC
        """,

        "Establishment size": """
            SELECT
                size_category_code,
                COUNT(*) AS total_establishments
            FROM MOUMINAT_ADMIN.VW_ESTABLISHMENT_DETAILS
            GROUP BY size_category_code
            ORDER BY size_category_code
        """,

        "Employment analysis": """
            SELECT
                SUM(rwandan_male) AS rwandan_male,
                SUM(rwandan_female) AS rwandan_female,
                SUM(foreign_male) AS foreign_male,
                SUM(foreign_female) AS foreign_female,
                SUM(total_workers) AS total_workers
            FROM MOUMINAT_ADMIN.VW_EMPLOYMENT_SUMMARY
        """
    }

    connection = None
    cursor = None

    try:
        connection = get_connection()
        cursor = connection.cursor()

        results = {}

        for section, query in queries.items():

            try:
                cursor.execute(query)

                columns = [
                    column[0].lower()
                    for column in cursor.description
                ]

                rows = cursor.fetchall()

                results[section] = pd.DataFrame(
                    rows,
                    columns=columns
                )

            except Exception as error:
                raise RuntimeError(
                    f"Failed while loading {section}: {error}"
                ) from error

        return results

    finally:
        if cursor is not None:
            cursor.close()

        if connection is not None:
            connection.close()


# Load dashboard data
try:
    dashboard_data = load_dashboard_data()

    overview_df = dashboard_data["National overview"]
    district_df = dashboard_data["District distribution"]
    activity_df = dashboard_data["Economic activities"]
    size_df = dashboard_data["Establishment size"]
    employment_df = dashboard_data["Employment analysis"]

    database_connected = True
    database_error = ""

except Exception as error:
    database_connected = False
    database_error = str(error)


# --------------------------------------------------
# 5. SIDEBAR
# --------------------------------------------------

with st.sidebar:

    st.markdown("## 🇷🇼 RWANDA")
    st.caption("ESTABLISHMENT ANALYTICS")

    st.divider()

    st.markdown("### NAVIGATION")

    selected_page = st.radio(
        "Select a page",
        [
            "National Overview",
            "District Distribution",
            "Economic Activities",
            "Establishment Size",
            "Employment Analysis",
        ],
        label_visibility="collapsed",
    )

    st.divider()

    if database_connected:
        st.success("Oracle Database Connected")
        st.caption("Live data source · Oracle PDB")
    else:
        st.error("Database Connection Failed")
        st.caption("Check database access.")

    st.divider()

    st.caption("ACADEMIC PROJECT")
    st.markdown("**Developed by:**")
    st.caption("Mouminat Kampire Uwababyeyi")
    st.caption("INSY 8311 · Database Development with PL/SQL")


# --------------------------------------------------
# 6. STOP IF DATABASE IS NOT CONNECTED
# --------------------------------------------------

if not database_connected:

    st.error("Unable to load dashboard data from Oracle.")

    st.code(database_error)

    st.info(
        "Check the failing query and confirm that "
        "the dashboard user has permission to access its view."
    )

    st.stop()


# --------------------------------------------------
# 7. COMMON VALUES
# --------------------------------------------------

total_establishments = int(
    overview_df["total_establishments"].iloc[0] or 0
)

total_districts = int(
    overview_df["total_districts"].iloc[0] or 0
)

total_activities = int(
    overview_df["total_activities"].iloc[0] or 0
)

employment = employment_df.iloc[0]

rwandan_workers = int(
    (employment["rwandan_male"] or 0)
    + (employment["rwandan_female"] or 0)
)

foreign_workers = int(
    (employment["foreign_male"] or 0)
    + (employment["foreign_female"] or 0)
)

total_workers = int(
    employment["total_workers"] or 0
)

reconciled_workers = rwandan_workers + foreign_workers


# --------------------------------------------------
# 8. MAIN HEADER
# --------------------------------------------------

st.title("Rwanda Establishment & Employment Analytics")

st.caption(
    "An interactive analysis of establishment distribution, "
    "economic activities and employment across Rwanda."
)

st.caption(
    "Data source: NISR Rwanda Establishment Census 2023"
)

st.divider()


# --------------------------------------------------
# 9. NATIONAL OVERVIEW
# --------------------------------------------------

if selected_page == "National Overview":

    st.header("National Overview")

    analysis_tab, data_tab = st.tabs(
        ["📊 Analysis", "📋 View Data"]
    )

    with analysis_tab:

        st.write(
            "A national summary of establishments, "
            "district coverage and economic activities."
        )

        col1, col2, col3 = st.columns(3)

        col1.metric(
            "Total Establishments",
            f"{total_establishments:,}"
        )

        col2.metric(
            "Districts Covered",
            f"{total_districts:,}"
        )

        col3.metric(
            "Economic Activities",
            f"{total_activities:,}"
        )

        st.divider()

        left_col, right_col = st.columns(2)

        with left_col:

            st.subheader("Top 10 Districts")

            st.bar_chart(
                district_df.head(10).set_index(
                    "district_name"
                )[["total_establishments"]],
                horizontal=True,
                color="#159A9C",
            )

        with right_col:

            st.subheader("Top 5 Economic Activities")

            st.bar_chart(
                activity_df.head(5).set_index(
                    "activity_name"
                )[["total_establishments"]],
                horizontal=True,
                color="#176B70",
            )

    with data_tab:

        st.subheader("District Records")
        st.caption(f"{len(district_df):,} district records")

        st.dataframe(
            district_df,
            use_container_width=True,
            hide_index=True,
        )

        st.divider()

        st.subheader("Economic Activity Records")
        st.caption(f"{len(activity_df):,} activity records")

        st.dataframe(
            activity_df,
            use_container_width=True,
            hide_index=True,
        )


# --------------------------------------------------
# 10. DISTRICT DISTRIBUTION
# --------------------------------------------------

elif selected_page == "District Distribution":

    st.header("District Distribution")

    analysis_tab, data_tab = st.tabs(
        ["📊 Analysis", "📋 View Data"]
    )

    with analysis_tab:

        st.write(
            "Explore how establishments are distributed "
            "across Rwanda's districts."
        )

        st.metric(
            "Districts Covered",
            f"{total_districts:,}"
        )

        st.subheader("Establishments by District")

        st.bar_chart(
            district_df.set_index("district_name")[
                ["total_establishments"]
            ],
            horizontal=True,
            color="#159A9C",
        )

    with data_tab:

        st.subheader("District Establishment Data")

        st.caption(f"{len(district_df):,} district records")

        st.dataframe(
            district_df,
            use_container_width=True,
            hide_index=True,
        )

        st.download_button(
            "⬇ Download District Data",
            data=district_df.to_csv(
                index=False
            ).encode("utf-8"),
            file_name="district_distribution.csv",
            mime="text/csv",
        )


# --------------------------------------------------
# 11. ECONOMIC ACTIVITIES
# --------------------------------------------------

elif selected_page == "Economic Activities":

    st.header("Economic Activities")

    analysis_tab, data_tab = st.tabs(
        ["📊 Analysis", "📋 View Data"]
    )

    with analysis_tab:

        st.write(
            "Analyze the number of establishments "
            "operating in different economic activities."
        )

        st.metric(
            "Economic Activities",
            f"{total_activities:,}"
        )

        st.subheader("Establishments by Economic Activity")

        st.bar_chart(
            activity_df.set_index("activity_name")[
                ["total_establishments"]
            ],
            horizontal=True,
            color="#176B70",
        )

    with data_tab:

        st.subheader("Economic Activity Data")

        st.caption(f"{len(activity_df):,} activity records")

        st.dataframe(
            activity_df,
            use_container_width=True,
            hide_index=True,
        )

        st.download_button(
            "⬇ Download Economic Activity Data",
            data=activity_df.to_csv(
                index=False
            ).encode("utf-8"),
            file_name="economic_activities.csv",
            mime="text/csv",
        )


# --------------------------------------------------
# 12. ESTABLISHMENT SIZE
# --------------------------------------------------

elif selected_page == "Establishment Size":

    st.header("Establishment Size Distribution")

    analysis_tab, data_tab = st.tabs(
        ["📊 Analysis", "📋 View Data"]
    )

    with analysis_tab:

        st.write(
            "Examine the distribution of establishments "
            "according to the size categories recorded "
            "in the source data."
        )

        st.subheader("Establishments by Size Category")

        st.bar_chart(
            size_df.set_index("size_category_code")[
                ["total_establishments"]
            ],
            color="#159A9C",
        )

    with data_tab:

        st.subheader("Establishment Size Data")

        st.caption(f"{len(size_df):,} size-category records")

        st.dataframe(
            size_df,
            use_container_width=True,
            hide_index=True,
        )

        st.download_button(
            "⬇ Download Establishment Size Data",
            data=size_df.to_csv(
                index=False
            ).encode("utf-8"),
            file_name="establishment_size.csv",
            mime="text/csv",
        )

        st.caption(
            "Size category codes are displayed as recorded "
            "in the source database."
        )


# --------------------------------------------------
# 13. EMPLOYMENT ANALYSIS
# --------------------------------------------------

elif selected_page == "Employment Analysis":

    st.header("Employment Analysis")

    analysis_tab, data_tab = st.tabs(
        ["📊 Analysis", "📋 View Data"]
    )

    with analysis_tab:

        st.write(
            "Explore employment totals by nationality "
            "and gender using the Oracle employment summary view."
        )

        col1, col2, col3 = st.columns(3)

        col1.metric(
            "Total Workers",
            f"{total_workers:,}"
        )

        col2.metric(
            "Rwandan Workers",
            f"{rwandan_workers:,}"
        )

        col3.metric(
            "Foreign Workers",
            f"{foreign_workers:,}"
        )

        st.divider()

        st.subheader(
            "Employment by Gender and Nationality"
        )

        employment_chart = pd.DataFrame(
            {
                "Workers": [
                    int(employment["rwandan_male"] or 0),
                    int(employment["rwandan_female"] or 0),
                    int(employment["foreign_male"] or 0),
                    int(employment["foreign_female"] or 0),
                ]
            },
            index=[
                "Rwandan Male",
                "Rwandan Female",
                "Foreign Male",
                "Foreign Female",
            ],
        )

        st.bar_chart(
            employment_chart,
            color="#159A9C",
        )

        st.subheader("Employment Reconciliation")

        if reconciled_workers == total_workers:

            st.success(
                "Employment totals reconciled successfully."
            )

        else:

            st.warning(
                "Employment totals do not match. "
                "Review the source data and aggregation."
            )

    with data_tab:

        st.subheader("Employment Summary Data")

        employment_data = pd.DataFrame(
            {
                "Employment Category": [
                    "Rwandan Male",
                    "Rwandan Female",
                    "Foreign Male",
                    "Foreign Female",
                    "Total Workers",
                ],

                "Number of Workers": [
                    int(employment["rwandan_male"] or 0),
                    int(employment["rwandan_female"] or 0),
                    int(employment["foreign_male"] or 0),
                    int(employment["foreign_female"] or 0),
                    total_workers,
                ],
            }
        )

        st.dataframe(
            employment_data,
            use_container_width=True,
            hide_index=True,
        )

        st.download_button(
            "⬇ Download Employment Data",
            data=employment_data.to_csv(
                index=False
            ).encode("utf-8"),
            file_name="employment_summary.csv",
            mime="text/csv",
        )
