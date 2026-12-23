INSERT INTO members (full_name, phone, email, handicap, reg_date) VALUES
('John Whitehorn', '+1-555-***-0101', 'j.whitehorn@lagolf.us', 12.5, TO_DATE('10.03.2025', 'DD.MM.YYYY')),
('Amy Bradley', '+1-555-***-0102', 'a.bradley@lagolf.us', 18.0, TO_DATE('15.04.2025', 'DD.MM.YYYY')),
('Michael Leland', '+1-555-***-0103', 'm.leland@lagolf.us', 9.2, TO_DATE('20.05.2025', 'DD.MM.YYYY')),
('Ryan Virianos', '+1-555-***-0104', 'r.virianos@lagolf.us', 24.5, TO_DATE('12.08.2025', 'DD.MM.YYYY')),
('Chase Phillips', '+1-555-***-0105', NULL, 28.0, TO_DATE('18.01.2026', 'DD.MM.YYYY')),
('Tyler Brooks', '+1-555-***-0106', 't.brooks@lagolf.us', 36.0, TO_DATE('10.12.2026', 'DD.MM.YYYY'));

INSERT INTO instructors (full_name, specialization, hire_date, phone) VALUES
('James Carter', 'Long Drive & Swing', TO_DATE('15.05.2022', 'DD.MM.YYYY'), '+1-555-***-0201'),
('Juliet Miller', 'Short Game & Putting', TO_DATE('10.04.2023', 'DD.MM.YYYY'), '+1-555-***-0202'),
('Robert Reed', 'Course Strategy', TO_DATE('01.06.2024', 'DD.MM.YYYY'), '+1-555-***-0203'),
('Andrew Walker', 'Beginners & Basics', TO_DATE('01.11.2026', 'DD.MM.YYYY'), NULL);

INSERT INTO courses (name, holes_count, par, difficulty, round_price) VALUES
('Los Angeles Links', 18, 72, 'Сложное', 180.00),
('Leaf Links Country Club', 18, 70, 'Среднее', 140.00),
('Pine Ridge Valley', 9, 36, 'Лёгкое', 85.00),
('Redwood Academy', 9, 27, 'Лёгкое', 55.00);

INSERT INTO bookings (member_id, course_id, instructor_id, play_date, players_count) VALUES
(1, 1, 1, TO_TIMESTAMP('25.12.2026 10:00', 'DD.MM.YYYY HH24:MI'), 2),
(2, 1, 2, TO_TIMESTAMP('25.12.2026 13:00', 'DD.MM.YYYY HH24:MI'), 3),
(1, 1, NULL, TO_TIMESTAMP('26.12.2026 11:00', 'DD.MM.YYYY HH24:MI'), 1),
(3, 2, 1, TO_TIMESTAMP('27.12.2026 09:30', 'DD.MM.YYYY HH24:MI'), 4),
(4, 2, 3, TO_TIMESTAMP('27.12.2026 14:00', 'DD.MM.YYYY HH24:MI'), 2),
(5, 3, 2, TO_TIMESTAMP('28.12.2026 10:00', 'DD.MM.YYYY HH24:MI'), 2),
(3, 3, NULL, TO_TIMESTAMP('29.12.2026 12:00', 'DD.MM.YYYY HH24:MI'), 1);

INSERT INTO equipment (name, category, daily_price, total_qty) VALUES
('Golden Putter "Midas Gold"', 'Клюшки', 120.00, 1),
('Custom Driver "De Santa Pro"', 'Клюшки', 65.00, 2),
('Club Set "Leaf Links Classic"', 'Клюшки', 50.00, 6),
('Driver "Epsilon Pro"', 'Клюшки', 135.00, 1),
('Iron Set "Titleist T100"', 'Клюшки', 55.00, 5),
('Driver "TaylorMade Stealth"', 'Клюшки', 45.00, 4),
('Wedge Kit "Callaway Jaws"', 'Клюшки', 35.00, 6),
('Golf Cart LS Country Club (LS-05-V)', 'Гольф-кар', 95.00, 4),
('Golf Cart Caddy (VC-86-VI)', 'Гольф-кар', 105.00, 3),
('Golf Cart Tour (SA-04-CJ)', 'Гольф-кар', 85.00, 5),
('Golf Cart VIP (LV-777-NV)', 'Гольф-кар', 150.00, 2),
('Golf Cart Cruiser (LC-08-IV)', 'Гольф-кар', 90.00, 3),
('Golf Cart Sport (BC-13-US)', 'Гольф-кар', 110.00, 2),
('Sun Mountain Push Cart', 'Аксессуары', 18.00, 10),
('Bushnell Laser Rangefinder', 'Аксессуары', 25.00, 6);

INSERT INTO equipment_rentals (member_id, equipment_id, rental_date, planned_return_date, actual_return_date) VALUES
(1, 3, CURRENT_DATE - 15, CURRENT_DATE - 13, CURRENT_DATE - 13),
(2, 8, CURRENT_DATE - 10, CURRENT_DATE - 8, CURRENT_DATE - 8),
(4, 14, CURRENT_DATE - 7, CURRENT_DATE - 6, CURRENT_DATE - 5),
(1, 1, CURRENT_DATE - 1, CURRENT_DATE + 3, NULL),
(5, 11, CURRENT_DATE, CURRENT_DATE + 2, NULL),
(4, 4, CURRENT_DATE - 2, CURRENT_DATE + 1, NULL),
(3, 2, CURRENT_DATE - 8, CURRENT_DATE - 3, NULL),
(2, 9, CURRENT_DATE - 5, CURRENT_DATE - 1, NULL);
