CREATE INDEX trip_stop_arrived_cover ON fishing.trip_stop (arrived_at)
    INCLUDE (trip_id, stop_no, spot_id);
