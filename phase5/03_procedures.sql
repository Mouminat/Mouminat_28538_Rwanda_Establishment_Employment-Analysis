-- INSY 8311 | Rwanda Establishment Distribution and Employment Analysis System
-- Student: Mouminat Kampire | ID: 28538 | Group: C
-- Schema: MOUMINAT_PROJECT | Oracle 21c XE

-- Procedure 1: explicit cursor + BULK COLLECT + FORALL.

-- ============================================================
-- PHASE V: STORED PROCEDURES
-- Rwanda Establishment Distribution and Employment Analysis
-- Schema: MOUMINAT_PROJECT
-- ============================================================


-- PROCEDURE 1: Refresh district snapshot
CREATE OR REPLACE PROCEDURE p_refresh_district_snapshot(
    p_snapshot_date IN DATE,
    p_rows_written OUT NUMBER
) IS

    CURSOR c_dist IS
        SELECT
            d.district_id,
            p.province_name,
            d.district_name,
            COUNT(e.establishment_id) AS establishment_count,
            NVL(SUM(NVL(em.total_workers, 0)), 0) AS total_workers
        FROM district d
        JOIN province p
            ON p.province_id = d.province_id
        LEFT JOIN establishment e
            ON e.district_id = d.district_id
        LEFT JOIN employment em
            ON em.establishment_id = e.establishment_id
        GROUP BY
            d.district_id,
            p.province_name,
            d.district_name;

    TYPE t_rows IS TABLE OF c_dist%ROWTYPE;

    l_rows t_rows;
    l_date DATE;
    l_rows_written NUMBER := 0;
    l_error VARCHAR2(2000);

BEGIN
    SAVEPOINT sp_p5_district;

    IF p_snapshot_date IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20061,
            'Snapshot date is required.'
        );
    END IF;

    l_date := TRUNC(p_snapshot_date);
    p_rows_written := 0;

    DELETE FROM p5_district_snapshot
    WHERE snapshot_date = l_date;

    OPEN c_dist;

    LOOP
        FETCH c_dist BULK COLLECT INTO l_rows LIMIT 100;

        EXIT WHEN l_rows.COUNT = 0;

        FORALL i IN 1..l_rows.COUNT
            INSERT INTO p5_district_snapshot
            VALUES (
                l_date,
                l_rows(i).district_id,
                l_rows(i).province_name,
                l_rows(i).district_name,
                l_rows(i).establishment_count,
                l_rows(i).total_workers
            );

        l_rows_written := l_rows_written + l_rows.COUNT;
    END LOOP;

    CLOSE c_dist;

    p_rows_written := l_rows_written;

    INSERT INTO p5_run_log(
        run_name,
        rows_written,
        run_status
    )
    VALUES (
        'DISTRICT_SNAPSHOT',
        l_rows_written,
        'SUCCESS'
    );

    COMMIT;

EXCEPTION
    WHEN OTHERS THEN

        l_error := SQLERRM;

        IF c_dist%ISOPEN THEN
            CLOSE c_dist;
        END IF;

        ROLLBACK TO sp_p5_district;

        p_rows_written := l_rows_written;

        INSERT INTO p5_run_log(
            run_name,
            rows_written,
            run_status,
            error_message
        )
        VALUES (
            'DISTRICT_SNAPSHOT',
            l_rows_written,
            'FAILED',
            SUBSTR(l_error, 1, 2000)
        );

        COMMIT;

        RAISE_APPLICATION_ERROR(
            -20062,
            'District snapshot failed: ' || l_error
        );
END;
/


-- PROCEDURE 2: Refresh activity snapshot

CREATE OR REPLACE PROCEDURE p_refresh_activity_snapshot(
    p_snapshot_date IN DATE,
    p_rows_written OUT NUMBER
) IS

    l_rows_written NUMBER := 0;
    l_error VARCHAR2(2000);

BEGIN
    SAVEPOINT sp_p5_activity;

    IF p_snapshot_date IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20063,
            'Snapshot date is required.'
        );
    END IF;

    p_rows_written := 0;

    DELETE FROM p5_activity_snapshot
    WHERE snapshot_date = TRUNC(p_snapshot_date);

    INSERT INTO p5_activity_snapshot
    SELECT
        TRUNC(p_snapshot_date),
        a.activity_id,
        a.activity_name,
        COUNT(e.establishment_id),
        NVL(SUM(NVL(em.total_workers, 0)), 0)
    FROM economic_activity a
    LEFT JOIN establishment e
        ON e.activity_id = a.activity_id
    LEFT JOIN employment em
        ON em.establishment_id = e.establishment_id
    GROUP BY
        a.activity_id,
        a.activity_name;

    l_rows_written := SQL%ROWCOUNT;

    p_rows_written := l_rows_written;

    INSERT INTO p5_run_log(
        run_name,
        rows_written,
        run_status
    )
    VALUES (
        'ACTIVITY_SNAPSHOT',
        l_rows_written,
        'SUCCESS'
    );

    COMMIT;

EXCEPTION
    WHEN OTHERS THEN

        l_error := SQLERRM;

        ROLLBACK TO sp_p5_activity;

        p_rows_written := l_rows_written;

        INSERT INTO p5_run_log(
            run_name,
            rows_written,
            run_status,
            error_message
        )
        VALUES (
            'ACTIVITY_SNAPSHOT',
            l_rows_written,
            'FAILED',
            SUBSTR(l_error, 1, 2000)
        );

        COMMIT;

        RAISE_APPLICATION_ERROR(
            -20064,
            'Activity snapshot failed: ' || l_error
        );
END;
/


-- PROCEDURE 3: Read-only district report using REF CURSOR

CREATE OR REPLACE PROCEDURE p_open_district_report(
    p_province_code IN province.province_code%TYPE,
    p_result OUT SYS_REFCURSOR
) IS

    l_exists NUMBER;

BEGIN
    IF p_province_code IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20065,
            'Province code is required.'
        );
    END IF;

    SELECT COUNT(*)
    INTO l_exists
    FROM province
    WHERE province_code = p_province_code;

    IF l_exists = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20066,
            'Province code not found.'
        );
    END IF;

    OPEN p_result FOR
        SELECT
            p.province_name,
            d.district_name,
            COUNT(e.establishment_id) AS establishment_count,
            NVL(SUM(NVL(em.total_workers, 0)), 0) AS total_workers
        FROM province p
        JOIN district d
            ON d.province_id = p.province_id
        LEFT JOIN establishment e
            ON e.district_id = d.district_id
        LEFT JOIN employment em
            ON em.establishment_id = e.establishment_id
        WHERE p.province_code = p_province_code
        GROUP BY
            p.province_name,
            d.district_name
        ORDER BY establishment_count DESC;

EXCEPTION
    WHEN OTHERS THEN

        IF SQLCODE BETWEEN -20099 AND -20000 THEN
            RAISE;
        END IF;

        RAISE_APPLICATION_ERROR(
            -20067,
            'District report failed: ' || SQLERRM
        );
END;
/

