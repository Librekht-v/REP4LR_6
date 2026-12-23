INSERT INTO members (full_name, phone, email, handicap, reg_date) VALUES
('Смирнов Алексей Петрович', '+79111234567', 'smirnov@mail.ru', 12.5, '2025-03-10'),
('Кузнецова Ольга Владимировна', '+79112345678', 'kuznecova@mail.ru', 18.0, '2025-04-15'),
('Попов Дмитрий Сергеевич', '+79113456789', 'popov@mail.ru', 9.2, '2025-05-20'),
('Васильева Елена Андреевна', '+79114567890', 'vasileva@mail.ru', 24.5, '2025-08-12'),
('Соколов Артём Николаевич', '+79115678901', NULL, 28.0, '2026-01-18'),
('Морозов Игорь Викторович', '+79116789012', 'morozov@mail.ru', 36.0, '2026-12-10');

INSERT INTO coaches (full_name, specialization, hire_date, phone) VALUES
('Иванов Иван Иванович', 'Дальний удар и драйв', '2022-05-15', '+79001112233'),
('Петрова Анна Сергеевна', 'Короткая игра и паттинг', '2023-04-10', '+79002223344'),
('Сидоров Пётр Алексеевич', 'Тактика прохождения поля', '2024-06-01', '+79003334455'),
('Козлова Мария Игоревна', 'Подготовка новичков', '2026-11-01', NULL);

INSERT INTO courses (name, holes_count, par, difficulty, round_price) VALUES
('Сосновый бор', 18, 72, 'Сложное', 6500.00),
('Озёрная долина', 18, 70, 'Среднее', 5000.00),
('Солнечная поляна', 9, 36, 'Лёгкое', 2800.00),
('Академическое', 9, 27, 'Лёгкое', 1800.00);

INSERT INTO bookings (member_id, course_id, coach_id, play_date, players_count) VALUES
(1, 1, 1, '2026-12-25 10:00:00', 2),
(2, 1, 2, '2026-12-25 13:00:00', 3),
(1, 1, NULL, '2026-12-26 11:00:00', 1),
(3, 2, 1, '2026-12-27 09:30:00', 4),
(4, 2, 3, '2026-12-27 14:00:00', 2),
(5, 3, 2, '2026-12-28 10:00:00', 2),
(3, 3, NULL, '2026-12-29 12:00:00', 1);

INSERT INTO equipment (name, category, daily_price, total_qty) VALUES
('Золотой паттер «Midas Gold»', 'Клюшки', 4500.00, 1),
('Именной драйвер «De Santa Pro»', 'Клюшки', 2400.00, 2),
('Набор клюшек «Leaf Links Classic»', 'Клюшки', 1800.00, 6),
('Гольф-кар Caddy (LS-05-V)', 'Гольф-кар', 3500.00, 4),
('Гольф-кар Caddy (VC-86-VI)', 'Гольф-кар', 3800.00, 3),
('Гольф-кар Tour (SA-04-CJ)', 'Гольф-кар', 3200.00, 5),
('Гольф-кар VIP (LV-777-NV)', 'Гольф-кар', 5500.00, 2),
('Сумка-тележка Sun Mountain', 'Аксессуары', 600.00, 10),
('Лазерный дальномер Bushnell', 'Аксессуары', 900.00, 6);

INSERT INTO equipment_rentals (member_id, equipment_id, rental_date, planned_return_date, actual_return_date) VALUES
(1, 3, CURRENT_DATE - 15, CURRENT_DATE - 13, CURRENT_DATE - 13),
(2, 4, CURRENT_DATE - 10, CURRENT_DATE - 8, CURRENT_DATE - 8),
(4, 8, CURRENT_DATE - 7, CURRENT_DATE - 6, CURRENT_DATE - 5),
(1, 1, CURRENT_DATE - 1, CURRENT_DATE + 3, NULL),
(5, 7, CURRENT_DATE, CURRENT_DATE + 2, NULL),
(3, 2, CURRENT_DATE - 8, CURRENT_DATE - 3, NULL),
(2, 5, CURRENT_DATE - 5, CURRENT_DATE - 1, NULL);
