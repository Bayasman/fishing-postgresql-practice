BEGIN ISOLATION LEVEL REPEATABLE READ;
CREATE SCHEMA mart;

CREATE TABLE mart.dim_date (day_key date PRIMARY KEY);
CREATE TABLE mart.dim_angler (user_id integer PRIMARY KEY, display_name text NOT NULL);
CREATE TABLE mart.dim_waterbody (
    waterbody_id integer PRIMARY KEY, name text NOT NULL, water_type text NOT NULL
);
CREATE TABLE mart.dim_spot (
    spot_id integer PRIMARY KEY, waterbody_id integer NOT NULL REFERENCES mart.dim_waterbody
);
CREATE TABLE mart.dim_species (species_key text PRIMARY KEY, name text NOT NULL);
CREATE TABLE mart.dim_bait_group (group_code text PRIMARY KEY, name text NOT NULL);
CREATE TABLE mart.dim_bait (
    bait_key text PRIMARY KEY, group_code text NOT NULL REFERENCES mart.dim_bait_group,
    name text NOT NULL
);
CREATE TABLE mart.fact_capture (
    trip_id integer, stop_no integer, capture_no integer,
    day_key date NOT NULL REFERENCES mart.dim_date,
    user_id integer NOT NULL REFERENCES mart.dim_angler,
    spot_id integer NOT NULL REFERENCES mart.dim_spot,
    species_key text NOT NULL REFERENCES mart.dim_species,
    bait_key text NOT NULL REFERENCES mart.dim_bait,
    capture_count smallint NOT NULL DEFAULT 1 CHECK (capture_count = 1),
    weight_g integer CHECK (weight_g BETWEEN 1 AND 100000),
    length_cm double precision CHECK (length_cm > 0 AND length_cm <= 300),
    PRIMARY KEY (trip_id, stop_no, capture_no)
);

CREATE PROCEDURE mart.refresh_capture()
LANGUAGE sql
AS $$
    TRUNCATE mart.fact_capture, mart.dim_date, mart.dim_angler, mart.dim_spot,
             mart.dim_waterbody, mart.dim_species, mart.dim_bait, mart.dim_bait_group;
    INSERT INTO mart.dim_date
    SELECT DISTINCT (caught_at AT TIME ZONE 'UTC')::date FROM fishing.capture;
    INSERT INTO mart.dim_angler SELECT user_id, display_name FROM fishing.app_user;
    INSERT INTO mart.dim_waterbody SELECT waterbody_id, name, water_type FROM fishing.waterbody;
    INSERT INTO mart.dim_spot SELECT spot_id, waterbody_id FROM fishing.spot;
    INSERT INTO mart.dim_species VALUES ('__unknown__', 'Вид не указан');
    INSERT INTO mart.dim_species SELECT species_code, name FROM fishing.species;
    INSERT INTO mart.dim_bait_group VALUES ('__unknown__', 'Группа не указана');
    INSERT INTO mart.dim_bait_group SELECT group_code, name FROM fishing.bait_group;
    INSERT INTO mart.dim_bait VALUES ('__unknown__', '__unknown__', 'Приманка не указана');
    INSERT INTO mart.dim_bait SELECT bait_code, group_code, name FROM fishing.bait;
    INSERT INTO mart.fact_capture (
        trip_id, stop_no, capture_no, day_key, user_id, spot_id,
        species_key, bait_key, weight_g, length_cm
    )
    SELECT c.trip_id, c.stop_no, c.capture_no, (c.caught_at AT TIME ZONE 'UTC')::date,
           t.user_id, v.spot_id, coalesce(c.species_code, '__unknown__'),
           coalesce(c.bait_code, '__unknown__'), c.weight_g, c.length_cm
    FROM fishing.capture c
    JOIN fishing.trip_stop v USING (trip_id, stop_no)
    JOIN fishing.trip t USING (trip_id);
$$;

CALL mart.refresh_capture();
COMMIT;

-- Сверка улова в разрезе водоёмов, отдельно от метрик посещаемости.
SELECT w.waterbody_id, w.name AS waterbody, sum(f.capture_count) AS caught_fish,
       count(f.weight_g) AS weighed_fish, sum(f.weight_g) AS known_weight_g
FROM mart.fact_capture f
JOIN mart.dim_spot s USING (spot_id)
JOIN mart.dim_waterbody w USING (waterbody_id)
GROUP BY w.waterbody_id, w.name
ORDER BY w.waterbody_id;
