BEGIN ISOLATION LEVEL REPEATABLE READ;
CALL mart.refresh_capture();
CALL mart.refresh_capture();

DO $$
BEGIN
    BEGIN
        INSERT INTO fishing.app_user VALUES (999, 'bayas@example.test', 'Повтор');
        RAISE EXCEPTION 'UNIQUE пропустил повторную почту';
    EXCEPTION WHEN unique_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO fishing.trip VALUES (999, NULL, now(), now() + interval '1 hour', '');
        RAISE EXCEPTION 'NOT NULL пропустил выезд без автора';
    EXCEPTION WHEN not_null_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO fishing.capture (trip_id, stop_no, capture_no, caught_at)
        VALUES (1, 999, 1, now());
        RAISE EXCEPTION 'Составной FK пропустил поимку вне посещения';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO fishing.capture (trip_id, stop_no, capture_no, caught_at, weight_g)
        VALUES (1, 1, 999, TIMESTAMPTZ '2026-10-10 05:45+00', 0);
        RAISE EXCEPTION 'CHECK пропустил нулевую массу';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    IF EXISTS (
        WITH expected AS (
            SELECT c.trip_id, c.stop_no, c.capture_no,
                   (c.caught_at AT TIME ZONE 'UTC')::date AS day_key,
                   t.user_id, v.spot_id, coalesce(c.species_code, '__unknown__') AS species_key,
                   coalesce(c.bait_code, '__unknown__') AS bait_key, 1::smallint AS capture_count,
                   c.weight_g, c.length_cm
            FROM fishing.capture c
            JOIN fishing.trip_stop v USING (trip_id, stop_no)
            JOIN fishing.trip t USING (trip_id)
        ), differences AS (
            (SELECT * FROM expected EXCEPT SELECT * FROM mart.fact_capture)
            UNION ALL
            (SELECT * FROM mart.fact_capture EXCEPT SELECT * FROM expected)
        )
        SELECT FROM differences
    ) THEN
        RAISE EXCEPTION 'Факты снежинки отличаются от источника';
    END IF;
END;
$$;
SELECT 'Ограничения, повторная загрузка и сверка фактов: OK' AS check_result;
ROLLBACK;
