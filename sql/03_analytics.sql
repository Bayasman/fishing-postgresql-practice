-- Октябрь определяется по UTC и времени начала посещения.
CREATE VIEW fishing.waterbody_october_yield AS
WITH october_stops AS (
    SELECT trip_id, stop_no, spot_id
    FROM fishing.trip_stop
    WHERE arrived_at >= TIMESTAMPTZ '2026-10-01 00:00+00'
      AND arrived_at <  TIMESTAMPTZ '2026-11-01 00:00+00'
), per_stop AS (
    SELECT v.trip_id, v.stop_no, v.spot_id,
           count(c.capture_no) AS fish,
           count(c.weight_g) AS weighed,
           sum(c.weight_g) AS known_weight_g
    FROM october_stops v
    LEFT JOIN fishing.capture c USING (trip_id, stop_no)
    GROUP BY v.trip_id, v.stop_no, v.spot_id
)
SELECT w.waterbody_id, w.name AS waterbody,
       count(*) AS visits, sum(v.fish)::bigint AS caught_fish,
       sum(v.weighed)::bigint AS weighed_fish,
       sum(v.known_weight_g)::bigint AS known_weight_g
FROM per_stop v
JOIN fishing.spot s ON s.spot_id = v.spot_id
JOIN fishing.waterbody w USING (waterbody_id)
GROUP BY w.waterbody_id;

-- Журнал: одно посещение в строке, в том числе без поимок.
CREATE VIEW fishing.visit_journal AS
SELECT v.trip_id, v.stop_no, v.arrived_at, u.display_name AS angler,
       w.waterbody_id, w.name AS waterbody, h.title AS spot_title,
       count(c.capture_no) AS caught_fish,
       count(c.weight_g) AS weighed_fish,
       sum(c.weight_g) AS known_weight_g
FROM fishing.trip_stop v
INNER JOIN fishing.trip t USING (trip_id)
INNER JOIN fishing.app_user u USING (user_id)
INNER JOIN fishing.spot s USING (spot_id)
INNER JOIN fishing.waterbody w USING (waterbody_id)
LEFT JOIN LATERAL (
    SELECT title
    FROM fishing.spot_title_history sh
    WHERE sh.spot_id = v.spot_id AND sh.valid_from <= v.arrived_at
      AND (sh.valid_to > v.arrived_at OR sh.valid_to IS NULL)
    ORDER BY sh.valid_from DESC LIMIT 1
) h ON true
LEFT JOIN fishing.capture c USING (trip_id, stop_no)
GROUP BY v.trip_id, v.stop_no, v.arrived_at, u.display_name, w.waterbody_id, h.title;

SELECT * FROM fishing.waterbody_october_yield
ORDER BY visits DESC, waterbody_id;

SELECT * FROM fishing.visit_journal
ORDER BY arrived_at, trip_id, stop_no;

-- Нумерация посещений и накопительный улов отдельно на каждом водоёме.
SELECT waterbody_id, waterbody, trip_id, stop_no, arrived_at, caught_fish,
       row_number() OVER visit_order AS visit_number,
       sum(caught_fish) OVER (
           visit_order ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS cumulative_fish
FROM fishing.visit_journal
WHERE arrived_at >= TIMESTAMPTZ '2026-10-01 00:00+00'
  AND arrived_at <  TIMESTAMPTZ '2026-11-01 00:00+00'
WINDOW visit_order AS (PARTITION BY waterbody_id ORDER BY arrived_at, trip_id, stop_no)
ORDER BY waterbody_id, visit_number;
