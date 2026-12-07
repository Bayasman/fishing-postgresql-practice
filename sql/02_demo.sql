-- Демонстрационные данные из SQLite-проекта «Рыбные места», СР-1.
-- Имена и координаты входят в учебный набор, адреса имеют домен example.test.
BEGIN;

INSERT INTO fishing.app_user (user_id, email, display_name) VALUES
    (1, 'bayas@example.test', 'Баясман'),
    (2, 'anna@example.test', 'Анна'),
    (3, 'oleg@example.test', 'Олег');

INSERT INTO fishing.waterbody (waterbody_id, name, water_type) VALUES
    (1, 'Кама', 'river'),
    (2, 'Лесное озеро', 'lake'),
    (3, 'Южный пруд', 'pond');

INSERT INTO fishing.spot (spot_id, waterbody_id, owner_id, latitude, longitude) VALUES
    (1, 1, NULL, 58.0, 56.2),
    (2, 2, 1, 58.1, 56.3),
    (3, 3, 2, 58.2, 56.4),
    (4, 1, NULL, 58.05, 56.25),
    (5, 2, 1, 58.15, 56.35);

INSERT INTO fishing.spot_title_history (spot_id, valid_from, valid_to, title) VALUES
    (1, '2026-01-01T00:00:00Z', '2026-10-11T00:00:00Z', 'Старый причал'),
    (1, '2026-10-11T00:00:00Z', NULL, 'У причала'),
    (2, '2026-01-01T00:00:00Z', NULL, 'Тихая заводь'),
    (3, '2026-01-01T00:00:00Z', NULL, 'Камыши'),
    (4, '2026-01-01T00:00:00Z', NULL, 'Поворот реки'),
    (5, '2026-01-01T00:00:00Z', NULL, 'Северный берег');

INSERT INTO fishing.trip (trip_id, user_id, started_at, ended_at, note) VALUES
    (1, 1, '2026-10-10T05:00:00Z', '2026-10-10T10:00:00Z', 'Три посещения'),
    (2, 1, '2026-10-12T06:00:00Z', '2026-10-12T08:00:00Z', 'Без улова'),
    (3, 2, '2026-10-10T06:00:00Z', '2026-10-10T09:00:00Z', 'Личный пруд'),
    (4, 1, '2026-10-20T05:00:00Z', '2026-10-20T07:00:00Z', 'Не всё взвешено'),
    (5, 3, '2026-09-30T05:00:00Z', '2026-09-30T06:00:00Z', 'Сентябрь');

INSERT INTO fishing.trip_stop (trip_id, stop_no, spot_id, arrived_at, departed_at) VALUES
    (1, 1, 1, '2026-10-10T05:00:00Z', '2026-10-10T06:30:00Z'),
    (1, 2, 2, '2026-10-10T07:00:00Z', '2026-10-10T08:00:00Z'),
    (1, 3, 1, '2026-10-10T08:30:00Z', '2026-10-10T10:00:00Z'),
    (2, 1, 4, '2026-10-12T06:00:00Z', '2026-10-12T08:00:00Z'),
    (3, 1, 3, '2026-10-10T06:00:00Z', '2026-10-10T09:00:00Z'),
    (4, 1, 2, '2026-10-20T05:00:00Z', '2026-10-20T07:00:00Z'),
    (5, 1, 1, '2026-09-30T05:00:00Z', '2026-09-30T06:00:00Z');

INSERT INTO fishing.species (species_code, name) VALUES
    ('perch', 'Окунь'),
    ('pike', 'Щука'),
    ('roach', 'Плотва');

INSERT INTO fishing.bait_group (group_code, name) VALUES
    ('animal', 'Животные насадки'),
    ('artificial', 'Искусственные приманки'),
    ('plant', 'Растительные насадки');

INSERT INTO fishing.bait (bait_code, group_code, name) VALUES
    ('corn', 'plant', 'Кукуруза'),
    ('spinner', 'artificial', 'Вращающаяся блесна'),
    ('spoon', 'artificial', 'Колеблющаяся блесна'),
    ('worm', 'animal', 'Червь');

INSERT INTO fishing.capture (trip_id, stop_no, capture_no, caught_at, species_code, bait_code, weight_g, length_cm) VALUES
    (1, 1, 1, '2026-10-10T05:30:00Z', 'perch', 'worm', 300, 22.0),
    (1, 1, 2, '2026-10-10T06:00:00Z', 'perch', 'worm', NULL, NULL),
    (1, 3, 1, '2026-10-10T09:00:00Z', 'pike', 'spoon', 1200, 48.0),
    (3, 1, 1, '2026-10-10T07:00:00Z', 'roach', 'corn', 150, 18.0),
    (4, 1, 1, '2026-10-20T05:30:00Z', NULL, NULL, NULL, NULL),
    (4, 1, 2, '2026-10-20T06:30:00Z', 'pike', 'spinner', 800, 40.0);
COMMIT;
