DROP TABLE IF EXISTS equipment_rentals, bookings, equipment, courses, instructors, members CASCADE;

CREATE TABLE members (
    id SERIAL PRIMARY KEY,
    full_name TEXT NOT NULL CHECK (length(trim(full_name)) > 0),
    phone_hash TEXT NOT NULL,
    email TEXT UNIQUE,
    handicap NUMERIC(4,1) NOT NULL DEFAULT 36.0 CHECK (handicap >= 0 AND handicap <= 54),
    reg_date DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE instructors (
    id SERIAL PRIMARY KEY,
    full_name TEXT NOT NULL CHECK (length(trim(full_name)) > 0),
    specialization TEXT NOT NULL,
    hire_date DATE NOT NULL,
    phone_hash TEXT
);

CREATE TABLE courses (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE CHECK (length(trim(name)) > 0),
    holes_count INT NOT NULL CHECK (holes_count IN (9, 18)),
    par INT NOT NULL CHECK (par > 0),
    difficulty TEXT NOT NULL CHECK (difficulty IN ('Лёгкое', 'Среднее', 'Сложное')),
    round_price NUMERIC(10,2) NOT NULL CHECK (round_price > 0)
);

CREATE TABLE bookings (
    id SERIAL PRIMARY KEY,
    member_id INT NOT NULL REFERENCES members(id) ON DELETE CASCADE,
    course_id INT NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
    instructor_id INT REFERENCES instructors(id) ON DELETE SET NULL,
    play_date TIMESTAMP NOT NULL,
    players_count INT NOT NULL DEFAULT 1 CHECK (players_count BETWEEN 1 AND 4),
    UNIQUE (member_id, course_id, play_date)
);

CREATE TABLE equipment (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE CHECK (length(trim(name)) > 0),
    category TEXT NOT NULL CHECK (category IN ('Клюшки', 'Гольф-кар', 'Аксессуары')),
    daily_price NUMERIC(10,2) NOT NULL CHECK (daily_price > 0),
    total_qty INT NOT NULL CHECK (total_qty >= 0)
);

CREATE TABLE equipment_rentals (
    id SERIAL PRIMARY KEY,
    member_id INT NOT NULL REFERENCES members(id) ON DELETE CASCADE,
    equipment_id INT NOT NULL REFERENCES equipment(id) ON DELETE CASCADE,
    rental_date DATE NOT NULL DEFAULT CURRENT_DATE,
    planned_return_date DATE NOT NULL,
    actual_return_date DATE,
    CHECK (planned_return_date >= rental_date),
    CHECK (actual_return_date IS NULL OR actual_return_date >= rental_date)
);
