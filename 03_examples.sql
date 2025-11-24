-- Examples: run on Postgres
SELECT * FROM student_gpa ORDER BY gpa_0_4 DESC;
-- window function example
SELECT student_id, student_name, gpa_0_4, RANK() OVER (ORDER BY gpa_0_4 DESC) AS rank FROM student_gpa;
-- explain note: use EXPLAIN (ANALYZE, BUFFERS) for expensive queries
