BEGIN;
CREATE SCHEMA fishing;

CREATE TABLE fishing.app_user (
    user_id integer PRIMARY KEY CHECK (user_id > 0),
    email varchar(120) NOT NULL UNIQUE,
    display_name varchar(80) NOT NULL CHECK (btrim(display_name) <> ''),
    CHECK (email = lower(btrim(email)) AND position('@' IN email) > 1)
);

CREATE TABLE fishing.waterbody (
    waterbody_id integer PRIMARY KEY CHECK (waterbody_id > 0),
    name varchar(100) NOT NULL CHECK (btrim(name) <> ''),
    water_type text NOT NULL CHECK (water_type IN ('lake', 'pond', 'reservoir', 'river'))
);

CREATE TABLE fishing.spot (
    spot_id integer PRIMARY KEY CHECK (spot_id > 0),
    waterbody_id integer NOT NULL REFERENCES fishing.waterbody,
    owner_id integer REFERENCES fishing.app_user,
    latitude double precision NOT NULL CHECK (latitude BETWEEN -90 AND 90),
    longitude double precision NOT NULL CHECK (longitude BETWEEN -180 AND 180)
);

CREATE TABLE fishing.spot_title_history (
    spot_id integer REFERENCES fishing.spot ON DELETE CASCADE,
    valid_from timestamptz,
    valid_to timestamptz,
    title varchar(100) NOT NULL CHECK (btrim(title) <> ''),
    PRIMARY KEY (spot_id, valid_from),
    CHECK (valid_to IS NULL OR valid_from < valid_to)
);

CREATE UNIQUE INDEX one_current_title ON fishing.spot_title_history (spot_id)
    WHERE valid_to IS NULL;

CREATE TABLE fishing.trip (
    trip_id integer PRIMARY KEY CHECK (trip_id > 0),
    user_id integer NOT NULL REFERENCES fishing.app_user,
    started_at timestamptz NOT NULL,
    ended_at timestamptz NOT NULL,
    note varchar(500) NOT NULL DEFAULT '',
    CHECK (started_at < ended_at)
);

CREATE TABLE fishing.trip_stop (
    trip_id integer REFERENCES fishing.trip ON DELETE CASCADE,
    stop_no integer CHECK (stop_no > 0),
    spot_id integer NOT NULL REFERENCES fishing.spot,
    arrived_at timestamptz NOT NULL,
    departed_at timestamptz NOT NULL,
    PRIMARY KEY (trip_id, stop_no),
    CHECK (arrived_at < departed_at)
);

CREATE TABLE fishing.species (
    species_code varchar(30) PRIMARY KEY CHECK (btrim(species_code) <> '' AND species_code <> '__unknown__'),
    name varchar(80) NOT NULL UNIQUE CHECK (btrim(name) <> '')
);

CREATE TABLE fishing.bait_group (
    group_code varchar(20) PRIMARY KEY CHECK (btrim(group_code) <> '' AND group_code <> '__unknown__'),
    name varchar(60) NOT NULL UNIQUE CHECK (btrim(name) <> '')
);

CREATE TABLE fishing.bait (
    bait_code varchar(30) PRIMARY KEY CHECK (btrim(bait_code) <> '' AND bait_code <> '__unknown__'),
    group_code varchar(20) NOT NULL REFERENCES fishing.bait_group,
    name varchar(80) NOT NULL CHECK (btrim(name) <> ''),
    UNIQUE (group_code, name)
);

CREATE TABLE fishing.capture (
    trip_id integer,
    stop_no integer,
    capture_no integer CHECK (capture_no > 0),
    caught_at timestamptz NOT NULL,
    species_code varchar(30) REFERENCES fishing.species,
    bait_code varchar(30) REFERENCES fishing.bait,
    weight_g integer CHECK (weight_g BETWEEN 1 AND 100000),
    length_cm double precision CHECK (length_cm > 0 AND length_cm <= 300),
    PRIMARY KEY (trip_id, stop_no, capture_no),
    FOREIGN KEY (trip_id, stop_no) REFERENCES fishing.trip_stop ON DELETE CASCADE
);
COMMIT;
