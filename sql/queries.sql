-- name: ViewMembers
SELECT id, full_name, phone, email, handicap, reg_date
FROM members
ORDER BY id;

-- name: ViewCoaches
SELECT id, full_name, specialization, hire_date, phone
FROM coaches
ORDER BY id;

-- name: ViewCourses
SELECT id, name, holes_count, par, difficulty, round_price
FROM courses
ORDER BY id;

-- name: ViewBookings
SELECT b.id, m.full_name AS member, c.name AS course,
       COALESCE(co.full_name, 'Без тренера') AS coach,
       b.play_date, b.players_count
FROM bookings b
JOIN members m ON m.id = b.member_id
JOIN courses c ON c.id = b.course_id
LEFT JOIN coaches co ON co.id = b.coach_id
ORDER BY b.id;

-- name: ViewEquipment
SELECT id, name, category, daily_price, total_qty
FROM equipment
ORDER BY id;

-- name: ViewRentals
SELECT r.id, m.full_name AS member, e.name AS equipment,
       r.rental_date, r.planned_return_date, r.actual_return_date
FROM equipment_rentals r
JOIN members m ON m.id = r.member_id
JOIN equipment e ON e.id = r.equipment_id
ORDER BY r.id;

-- name: BookingsSchedule
-- расписание игр на выбранную дату
SELECT c.name AS course, b.play_date, m.full_name AS member,
       COALESCE(co.full_name, 'Самостоятельно') AS coach, b.players_count
FROM bookings b
JOIN members m ON m.id = b.member_id
JOIN courses c ON c.id = b.course_id
LEFT JOIN coaches co ON co.id = b.coach_id
WHERE b.play_date::date = $1
ORDER BY b.play_date;

-- name: ActiveAndOverdueRentals
-- текущие аренды инвентаря и статус возврата
SELECT r.id, m.full_name AS member, e.name AS equipment,
       r.rental_date, r.planned_return_date,
       CASE
           WHEN r.planned_return_date < CURRENT_DATE THEN 'Просрочено'
           ELSE 'В срок'
       END AS status
FROM equipment_rentals r
JOIN members m ON m.id = r.member_id
JOIN equipment e ON e.id = r.equipment_id
WHERE r.actual_return_date IS NULL
ORDER BY r.planned_return_date;

-- name: CourseLoadAndRevenue
-- загруженность и выручка по гольф-полям
SELECT c.name AS course, c.holes_count,
       COUNT(b.id) AS bookings_count,
       COALESCE(SUM(c.round_price * b.players_count), 0) AS revenue,
       CASE
           WHEN COUNT(b.id) >= 3 THEN 'Высокий спрос'
           WHEN COUNT(b.id) >= 1 THEN 'Средний спрос'
           ELSE 'Нет броней'
       END AS demand
FROM courses c
LEFT JOIN bookings b ON b.course_id = c.id
GROUP BY c.id, c.name, c.holes_count
ORDER BY revenue DESC;

-- name: TopCoaches
-- топ-3 тренера по числу тренировок
SELECT co.full_name, COUNT(b.id) AS sessions
FROM coaches co
JOIN bookings b ON b.coach_id = co.id
GROUP BY co.id, co.full_name
HAVING COUNT(b.id) >= 1
ORDER BY sessions DESC, co.full_name
LIMIT 3;

-- name: ExpensiveEquipment
-- инвентарь дороже средней цены аренды
SELECT name, category, daily_price
FROM equipment
WHERE daily_price > (SELECT AVG(daily_price) FROM equipment)
ORDER BY daily_price DESC;

-- name: MembersWithoutBookings
-- игроки, ни разу не бронировавшие поле
SELECT m.full_name, m.phone, m.handicap
FROM members m
WHERE NOT EXISTS (
    SELECT 1 FROM bookings b WHERE b.member_id = m.id
)
ORDER BY m.full_name;

-- name: CoachesBookingsMismatch
-- тренеры без тренировок и игры без тренера
SELECT co.full_name AS coach, c.name AS course, b.play_date
FROM coaches co
FULL OUTER JOIN bookings b ON b.coach_id = co.id
LEFT JOIN courses c ON c.id = b.course_id
WHERE co.id IS NULL OR b.coach_id IS NULL
ORDER BY co.full_name NULLS LAST, b.play_date;

-- name: UnifiedClubContacts
-- единый список контактов клуба
SELECT full_name, phone, 'Игрок' AS role
FROM members
UNION
SELECT full_name, phone, 'Тренер' AS role
FROM coaches
ORDER BY full_name;

-- name: EquipmentPopularity
-- статистика проката по каждой позиции инвентаря
SELECT e.name, e.category,
       COUNT(r.id) AS rentals_count,
       COUNT(r.id) FILTER (WHERE r.actual_return_date IS NULL) AS active_now
FROM equipment e
LEFT JOIN equipment_rentals r ON r.equipment_id = e.id
GROUP BY e.id, e.name, e.category
ORDER BY rentals_count DESC, e.name;

-- name: TopPlayersPerCourse
-- топ-2 самых активных игрока на каждом поле
WITH course_activity AS (
    SELECT b.course_id, b.member_id,
           COUNT(b.id) AS games_count,
           SUM(b.players_count) AS total_players
    FROM bookings b
    GROUP BY b.course_id, b.member_id
)
SELECT c.name AS course, m.full_name AS member,
       ca.games_count, ca.total_players
FROM (
    SELECT course_id, member_id, games_count, total_players,
           ROW_NUMBER() OVER (
               PARTITION BY course_id
               ORDER BY games_count DESC, total_players DESC
           ) AS rn
    FROM course_activity
) ca
JOIN courses c ON c.id = ca.course_id
JOIN members m ON m.id = ca.member_id
WHERE ca.rn <= 2
ORDER BY c.name, ca.rn;

-- name: AddMember
INSERT INTO members (full_name, phone, email, handicap)
VALUES ($1, $2, NULLIF($3, ''), $4)
RETURNING id, full_name;

-- name: UpdateMemberHandicap
UPDATE members
SET handicap = $1
WHERE id = $2
RETURNING id, full_name, handicap;

-- name: DeleteMember
DELETE FROM members
WHERE id = $1
RETURNING id, full_name;

-- name: AddBooking
INSERT INTO bookings (member_id, course_id, coach_id, play_date, players_count)
VALUES ($1, $2, NULLIF($3, '')::int, $4, $5)
RETURNING id;

-- name: CancelBooking
DELETE FROM bookings
WHERE id = $1
RETURNING id;

-- name: AddRental
INSERT INTO equipment_rentals (member_id, equipment_id, rental_date, planned_return_date)
VALUES ($1, $2, $3, $4)
RETURNING id;

-- name: ReturnEquipment
UPDATE equipment_rentals
SET actual_return_date = $1
WHERE id = $2
RETURNING id, actual_return_date;
