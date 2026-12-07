-- Запускается только внутри транзакции sql/07_benchmark.psql.
SET LOCAL max_parallel_workers_per_gather = 0;
DROP INDEX IF EXISTS fishing.trip_stop_arrived_cover;

INSERT INTO fishing.trip (trip_id, user_id, started_at, ended_at, note)
SELECT 1000000 + n, 1, arrived_at, arrived_at + interval '1 hour', 'Нагрузочная запись'
FROM (
    SELECT n, TIMESTAMPTZ '2025-01-01 00:00+00'
           + make_interval(days => n % 250, secs => n % 86400) AS arrived_at
    FROM generate_series(1, 220000) g(n)
) AS sample;

INSERT INTO fishing.trip_stop (trip_id, stop_no, spot_id, arrived_at, departed_at)
SELECT trip_id, 1, 1, started_at, ended_at
FROM fishing.trip
WHERE trip_id > 1000000 AND trip_id <= 1220000;

ANALYZE fishing.trip_stop;
ANALYZE fishing.capture;
