BEGIN;
INSERT INTO semesters (code) VALUES ('2025-Fall') ON CONFLICT DO NOTHING;
INSERT INTO students (first_name,last_name,email) VALUES
  ('Asha','Patel','asha.patel@example.com'),
  ('Rohit','Kumar','rohit.kumar@example.com'),
  ('Maya','Singh','maya.singh@example.com') ON CONFLICT DO NOTHING;
INSERT INTO courses (code,name,credits) VALUES
  ('MATH101','Calculus I',4),
  ('CS101','Intro to Programming',3),
  ('STAT200','Statistics',3) ON CONFLICT DO NOTHING;
-- simple enrollment mapping (for demo)
INSERT INTO enrollments (student_id,course_id,semester_id)
SELECT s.student_id, c.course_id, sem.semester_id
FROM students s JOIN semesters sem ON sem.code='2025-Fall' CROSS JOIN courses c
WHERE s.email IN ('asha.patel@example.com','rohit.kumar@example.com') AND c.code IN ('MATH101','CS101')
   OR s.email='maya.singh@example.com' AND c.code='STAT200';
INSERT INTO assessments (enrollment_id, assessment_type, score, weight) VALUES
  (1,'midterm',78,0.4),(1,'final',85,0.6),(2,'assignment',92,1.0),(3,'final',74,1.0);
COMMIT;
