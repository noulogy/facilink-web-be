-- ============================================================================
-- FaciLink Database Initialization Script for Supabase (PostgreSQL)
-- Generated from src/database/migrations/1730718000000-InitialFasilinkSchema.ts
-- and src/database/seeds/seed.ts
-- ============================================================================

-- 1. Users
CREATE TABLE IF NOT EXISTS users (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  full_name VARCHAR(150) NOT NULL,
  username VARCHAR(50) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role VARCHAR(20) NOT NULL DEFAULT 'USER' CHECK (role IN ('ADMIN', 'USER')),
  email VARCHAR(150),
  phone_number VARCHAR(30),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Academic Terms
CREATE TABLE IF NOT EXISTS academic_terms (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  term_name VARCHAR(100) NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. Rooms
CREATE TABLE IF NOT EXISTS rooms (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  room_code VARCHAR(50) NOT NULL UNIQUE,
  room_name VARCHAR(100) NOT NULL,
  building VARCHAR(100) NOT NULL,
  floor SMALLINT NOT NULL,
  capacity INTEGER NOT NULL CHECK (capacity > 0),
  description TEXT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Inventory Items
CREATE TABLE IF NOT EXISTS inventory_items (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  item_code VARCHAR(50) NOT NULL UNIQUE,
  item_name VARCHAR(150) NOT NULL,
  description TEXT,
  total_quantity INTEGER NOT NULL CHECK (total_quantity >= 0),
  condition_notes TEXT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. Courses
CREATE TABLE IF NOT EXISTS courses (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  course_code VARCHAR(20) NOT NULL UNIQUE,
  course_name VARCHAR(150) NOT NULL,
  sks INTEGER NOT NULL DEFAULT 3,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. Class Groups
CREATE TABLE IF NOT EXISTS class_groups (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  study_program VARCHAR(100) NOT NULL,
  cohort_year INTEGER NOT NULL,
  class_code VARCHAR(50) NOT NULL,
  student_count INTEGER,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_class_groups_composite UNIQUE (study_program, cohort_year, class_code)
);

-- 7. Lecturers
CREATE TABLE IF NOT EXISTS lecturers (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  lecturer_code VARCHAR(30) NOT NULL UNIQUE,
  full_name VARCHAR(150) NOT NULL,
  email VARCHAR(150),
  phone_number VARCHAR(30),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 8. Lecturer Availability
CREATE TABLE IF NOT EXISTS lecturer_availability (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  lecturer_id BIGINT NOT NULL REFERENCES lecturers(id) ON DELETE RESTRICT,
  term_id BIGINT NOT NULL REFERENCES academic_terms(id) ON DELETE RESTRICT,
  day_of_week SMALLINT NOT NULL CHECK (day_of_week BETWEEN 1 AND 7),
  start_time TIME WITHOUT TIME ZONE NOT NULL,
  end_time TIME WITHOUT TIME ZONE NOT NULL,
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 9. Schedules
CREATE TABLE IF NOT EXISTS schedules (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  term_id BIGINT NOT NULL REFERENCES academic_terms(id) ON DELETE RESTRICT,
  course_id BIGINT NOT NULL REFERENCES courses(id) ON DELETE RESTRICT,
  class_group_id BIGINT NOT NULL REFERENCES class_groups(id) ON DELETE RESTRICT,
  lecturer_id BIGINT NOT NULL REFERENCES lecturers(id) ON DELETE RESTRICT,
  room_id BIGINT NOT NULL REFERENCES rooms(id) ON DELETE RESTRICT,
  day_of_week SMALLINT NOT NULL CHECK (day_of_week BETWEEN 1 AND 7),
  start_time TIME WITHOUT TIME ZONE NOT NULL,
  end_time TIME WITHOUT TIME ZONE NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 10. Room Booking Requests
CREATE TABLE IF NOT EXISTS room_booking_requests (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  requester_user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  room_id BIGINT NOT NULL REFERENCES rooms(id) ON DELETE RESTRICT,
  booking_date DATE NOT NULL,
  start_time TIME WITHOUT TIME ZONE NOT NULL,
  end_time TIME WITHOUT TIME ZONE NOT NULL,
  expected_attendees INTEGER NOT NULL CHECK (expected_attendees > 0),
  purpose TEXT NOT NULL,
  status VARCHAR(30) NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'APPROVED', 'REJECTED', 'CANCELLED')),
  reviewed_by_user_id BIGINT REFERENCES users(id) ON DELETE SET NULL,
  reviewed_at TIMESTAMPTZ,
  rejection_reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 11. Inventory Loan Requests
CREATE TABLE IF NOT EXISTS inventory_loan_requests (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  requester_user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  item_id BIGINT NOT NULL REFERENCES inventory_items(id) ON DELETE RESTRICT,
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  loan_date DATE NOT NULL,
  expected_return_date DATE NOT NULL,
  purpose TEXT NOT NULL,
  status VARCHAR(30) NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'APPROVED', 'REJECTED', 'CANCELLED', 'HANDED_OVER', 'RETURNED')),
  reviewed_by_user_id BIGINT REFERENCES users(id) ON DELETE SET NULL,
  reviewed_at TIMESTAMPTZ,
  rejection_reason TEXT,
  handed_over_at TIMESTAMPTZ,
  returned_at TIMESTAMPTZ,
  return_condition_notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 12. Schedule Change Requests
CREATE TABLE IF NOT EXISTS schedule_change_requests (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  requester_user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  schedule_id BIGINT NOT NULL REFERENCES schedules(id) ON DELETE RESTRICT,
  proposed_day_of_week SMALLINT NOT NULL CHECK (proposed_day_of_week BETWEEN 1 AND 7),
  proposed_start_time TIME WITHOUT TIME ZONE NOT NULL,
  proposed_end_time TIME WITHOUT TIME ZONE NOT NULL,
  proposed_room_id BIGINT NOT NULL REFERENCES rooms(id) ON DELETE RESTRICT,
  reason TEXT NOT NULL,
  effective_date DATE,
  previous_schedule_snapshot JSONB,
  status VARCHAR(30) NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'APPROVED', 'REJECTED', 'CANCELLED')),
  reviewed_by_user_id BIGINT REFERENCES users(id) ON DELETE SET NULL,
  reviewed_at TIMESTAMPTZ,
  rejection_reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================================
-- Seed Data
-- ============================================================================

-- 1. Seed Users (admin / admin123, user / user123)
INSERT INTO users (full_name, username, password_hash, role, is_active)
VALUES
  ('Administrator Kampus', 'admin', '$2b$10$Y5F9/HiuW4QoNnxI1d7mq.SdjC0RFL6F/wkDf4Prk9LDq7QKVAD9.', 'ADMIN', TRUE),
  ('Mahasiswa Pengguna', 'user', '$2b$10$jS2yw/KmXOT8JP0yt63UpuY/v8o1XgjgUttd8mre1kSedOCf8Rh4i', 'USER', TRUE)
ON CONFLICT (username) DO NOTHING;

-- 2. Seed Academic Term
INSERT INTO academic_terms (term_name, start_date, end_date, is_active)
SELECT 'Semester Ganjil 2026/2027', '2026-09-01', '2027-01-31', TRUE
WHERE NOT EXISTS (
  SELECT 1 FROM academic_terms WHERE term_name = 'Semester Ganjil 2026/2027'
);

-- 3. Seed Rooms
INSERT INTO rooms (room_code, room_name, building, floor, capacity, description, is_active)
VALUES
  ('R101', 'Ruang Teori 101', 'Gedung Kuliah Bersama A', 1, 40, 'Dilengkapi AC, Proyektor, dan Whiteboard', TRUE),
  ('R102', 'Ruang Teori 102', 'Gedung Kuliah Bersama A', 1, 35, 'Dilengkapi AC dan Whiteboard', TRUE),
  ('LAB-KOM', 'Laboratorium Komputer Terpadu', 'Gedung Sains & Teknologi', 2, 45, '45 Unit PC Workstation + LAN Gigabit', TRUE),
  ('AULA-UTAMA', 'Auditorium Utama Kampus', 'Gedung Rektorat', 3, 250, 'Panggung representatif, Sound System, 2 Proyektor Besar', TRUE)
ON CONFLICT (room_code) DO NOTHING;

-- 4. Seed Inventory Items
INSERT INTO inventory_items (item_code, item_name, total_quantity, condition_notes, is_active)
VALUES
  ('PRJ-01', 'Proyektor Epson EB-X51', 5, 'Semua berfungsi baik dengan kabel lengkap', TRUE),
  ('HDMI-01', 'Kabel HDMI 10 Meter', 10, 'Kondisi baik di dalam tas aksesoris', TRUE),
  ('SPK-01', 'Sound System Portable Wireless', 3, 'Baterai sehat, siap pakai seminar/kegiatan', TRUE),
  ('PTR-01', 'Laser Pointer Wireless Presenter', 8, 'Normal, baterai baru terisi', TRUE)
ON CONFLICT (item_code) DO NOTHING;

-- 5. Seed Courses
INSERT INTO courses (course_code, course_name, sks, is_active)
VALUES
  ('IF2101', 'Pemrograman Berorientasi Objek', 3, TRUE),
  ('IF2102', 'Basis Data Terdistribusi', 3, TRUE)
ON CONFLICT (course_code) DO NOTHING;

-- 6. Seed Lecturers
INSERT INTO lecturers (lecturer_code, full_name, email, phone_number, is_active)
VALUES
  ('DOS-001', 'Dr. Hendra Wijaya, S.T., M.T.', 'hendra.wijaya@campus.ac.id', '081234567890', TRUE),
  ('DOS-002', 'Prof. Dr. Ir. Siti Aminah, M.Sc.', 'siti.aminah@campus.ac.id', '081298765432', TRUE)
ON CONFLICT (lecturer_code) DO NOTHING;

-- 7. Seed Lecturer Availability (Senin s.d. Jumat)
INSERT INTO lecturer_availability (lecturer_id, term_id, day_of_week, start_time, end_time, notes)
SELECT l.id, t.id, d.day_of_week, '07:30:00'::TIME, '17:00:00'::TIME, 'Jam kerja reguler'
FROM lecturers l
CROSS JOIN academic_terms t
CROSS JOIN (VALUES (1), (2), (3), (4), (5)) AS d(day_of_week)
WHERE l.lecturer_code = 'DOS-001'
  AND t.term_name = 'Semester Ganjil 2026/2027'
  AND NOT EXISTS (
    SELECT 1 FROM lecturer_availability la
    WHERE la.lecturer_id = l.id AND la.term_id = t.id AND la.day_of_week = d.day_of_week
  );

INSERT INTO lecturer_availability (lecturer_id, term_id, day_of_week, start_time, end_time, notes)
SELECT l.id, t.id, d.day_of_week, '08:00:00'::TIME, '16:00:00'::TIME, 'Tersedia mengajar'
FROM lecturers l
CROSS JOIN academic_terms t
CROSS JOIN (VALUES (1), (2), (3), (4), (5)) AS d(day_of_week)
WHERE l.lecturer_code = 'DOS-002'
  AND t.term_name = 'Semester Ganjil 2026/2027'
  AND NOT EXISTS (
    SELECT 1 FROM lecturer_availability la
    WHERE la.lecturer_id = l.id AND la.term_id = t.id AND la.day_of_week = d.day_of_week
  );

-- 8. Seed Class Groups
INSERT INTO class_groups (study_program, cohort_year, class_code, student_count, is_active)
VALUES
  ('Teknik Informatika', 2024, 'IF-3A', 35, TRUE),
  ('Teknik Informatika', 2024, 'IF-3B', 38, TRUE)
ON CONFLICT (study_program, cohort_year, class_code) DO NOTHING;

-- 9. Seed Schedules
INSERT INTO schedules (term_id, course_id, class_group_id, lecturer_id, room_id, day_of_week, start_time, end_time, is_active)
SELECT t.id, c.id, cg.id, l.id, r.id, 1, '08:00:00'::TIME, '10:30:00'::TIME, TRUE
FROM academic_terms t, courses c, class_groups cg, lecturers l, rooms r
WHERE t.term_name = 'Semester Ganjil 2026/2027'
  AND c.course_code = 'IF2101'
  AND cg.class_code = 'IF-3A'
  AND l.lecturer_code = 'DOS-001'
  AND r.room_code = 'R101'
  AND NOT EXISTS (
    SELECT 1 FROM schedules s
    WHERE s.term_id = t.id AND s.course_id = c.id AND s.class_group_id = cg.id AND s.day_of_week = 1
  );

INSERT INTO schedules (term_id, course_id, class_group_id, lecturer_id, room_id, day_of_week, start_time, end_time, is_active)
SELECT t.id, c.id, cg.id, l.id, r.id, 2, '10:00:00'::TIME, '12:30:00'::TIME, TRUE
FROM academic_terms t, courses c, class_groups cg, lecturers l, rooms r
WHERE t.term_name = 'Semester Ganjil 2026/2027'
  AND c.course_code = 'IF2102'
  AND cg.class_code = 'IF-3B'
  AND l.lecturer_code = 'DOS-002'
  AND r.room_code = 'LAB-KOM'
  AND NOT EXISTS (
    SELECT 1 FROM schedules s
    WHERE s.term_id = t.id AND s.course_id = c.id AND s.class_group_id = cg.id AND s.day_of_week = 2
  );
