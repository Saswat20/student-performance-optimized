-- Student Performance - Optimized schema (Postgres-first)
BEGIN;
CREATE TABLE IF NOT EXISTS students (
  student_id SERIAL PRIMARY KEY,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  enrolled_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);
CREATE TABLE IF NOT EXISTS courses (
  course_id SERIAL PRIMARY KEY,
  code VARCHAR(20) NOT NULL UNIQUE,
  name VARCHAR(255) NOT NULL,
  credits SMALLINT NOT NULL CHECK (credits > 0)
);
CREATE TABLE IF NOT EXISTS semesters (
  semester_id SERIAL PRIMARY KEY,
  code VARCHAR(20) NOT NULL UNIQUE
);
CREATE TABLE IF NOT EXISTS enrollments (
  enrollment_id BIGSERIAL PRIMARY KEY,
  student_id INTEGER NOT NULL REFERENCES students(student_id) ON DELETE CASCADE,
  course_id INTEGER NOT NULL REFERENCES courses(course_id) ON DELETE CASCADE,
  semester_id INTEGER NOT NULL REFERENCES semesters(semester_id),
  enrolled_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  UNIQUE(student_id, course_id, semester_id)
);
CREATE TABLE IF NOT EXISTS assessments (
  assessment_id BIGSERIAL PRIMARY KEY,
  enrollment_id BIGINT NOT NULL REFERENCES enrollments(enrollment_id) ON DELETE CASCADE,
  assessment_type VARCHAR(50) NOT NULL,
  score NUMERIC(5,2) NOT NULL CHECK (score >= 0 AND score <= 100),
  weight NUMERIC(4,2) NOT NULL DEFAULT 1.0,
  recorded_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_enrollments_student ON enrollments(student_id);
CREATE INDEX IF NOT EXISTS idx_enrollments_course ON enrollments(course_id);
CREATE INDEX IF NOT EXISTS idx_assessments_enrollment ON assessments(enrollment_id);
CREATE OR REPLACE VIEW student_gpa AS
SELECT s.student_id, s.first_name || ' ' || s.last_name AS student_name,
       COALESCE(ROUND(SUM(a.score * a.weight) / NULLIF(SUM(a.weight),0) / 25.0,2), 0) AS gpa_0_4
FROM students s
LEFT JOIN enrollments e ON e.student_id = s.student_id
LEFT JOIN assessments a ON a.enrollment_id = e.enrollment_id
GROUP BY s.student_id;
COMMIT;
