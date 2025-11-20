-- INSERT Statement Examples
-- This file demonstrates various ways to insert data into PostgreSQL tables

-- Clean up
DROP TABLE IF EXISTS students CASCADE;
DROP TABLE IF EXISTS courses CASCADE;
DROP TABLE IF EXISTS enrollments CASCADE;

-- Setup: Create sample tables
CREATE TABLE students (
    student_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    enrollment_date DATE DEFAULT CURRENT_DATE,
    gpa DECIMAL(3, 2) CHECK (gpa >= 0 AND gpa <= 4.0)
);

CREATE TABLE courses (
    course_id SERIAL PRIMARY KEY,
    course_code VARCHAR(10) UNIQUE NOT NULL,
    course_name VARCHAR(100) NOT NULL,
    credits INTEGER DEFAULT 3,
    instructor VARCHAR(100)
);

CREATE TABLE enrollments (
    enrollment_id SERIAL PRIMARY KEY,
    student_id INTEGER REFERENCES students(student_id),
    course_id INTEGER REFERENCES courses(course_id),
    enrollment_date DATE DEFAULT CURRENT_DATE,
    grade VARCHAR(2)
);

-- Example 1: Basic INSERT with all columns
INSERT INTO students (first_name, last_name, email, enrollment_date, gpa)
VALUES ('Alice', 'Johnson', 'alice.johnson@university.edu', '2024-01-15', 3.75);

-- Example 2: INSERT with some columns (using defaults)
INSERT INTO students (first_name, last_name, email)
VALUES ('Bob', 'Smith', 'bob.smith@university.edu');

-- Example 3: INSERT multiple rows in one statement
INSERT INTO students (first_name, last_name, email, gpa) VALUES
    ('Charlie', 'Brown', 'charlie.brown@university.edu', 3.50),
    ('Diana', 'Prince', 'diana.prince@university.edu', 3.90),
    ('Edward', 'Norton', 'edward.norton@university.edu', 3.20);

-- Example 4: INSERT with DEFAULT keyword
INSERT INTO students (first_name, last_name, email, enrollment_date, gpa)
VALUES ('Frank', 'Miller', 'frank.miller@university.edu', DEFAULT, 3.60);

-- Example 5: INSERT using expressions and functions
INSERT INTO students (first_name, last_name, email, enrollment_date)
VALUES 
    ('Grace', 'Lee', 'grace.lee@university.edu', CURRENT_DATE),
    ('Henry', 'Ford', 'henry.ford@university.edu', CURRENT_DATE - INTERVAL '30 days');

-- Example 6: INSERT with subquery
INSERT INTO students (first_name, last_name, email)
SELECT 
    'Ivy' || id::TEXT as first_name,
    'Williams' as last_name,
    'ivy.williams' || id::TEXT || '@university.edu' as email
FROM generate_series(1, 3) as id;

-- Example 7: INSERT with RETURNING clause (PostgreSQL specific)
INSERT INTO students (first_name, last_name, email, gpa)
VALUES ('Jack', 'Sparrow', 'jack.sparrow@university.edu', 3.40)
RETURNING student_id, first_name, last_name;

-- Example 8: INSERT with ON CONFLICT (upsert)
INSERT INTO students (first_name, last_name, email, gpa)
VALUES ('Alice', 'Johnson', 'alice.johnson@university.edu', 3.80)
ON CONFLICT (email) 
DO UPDATE SET 
    gpa = EXCLUDED.gpa,
    first_name = EXCLUDED.first_name;

-- Example 9: INSERT from another table
CREATE TABLE students_backup AS SELECT * FROM students WHERE 1=0;  -- Copy structure
INSERT INTO students_backup SELECT * FROM students WHERE gpa > 3.5;

-- Insert courses
INSERT INTO courses (course_code, course_name, credits, instructor) VALUES
    ('CS101', 'Introduction to Computer Science', 3, 'Dr. Smith'),
    ('MATH201', 'Calculus I', 4, 'Dr. Johnson'),
    ('ENG101', 'English Composition', 3, 'Dr. Williams'),
    ('PHYS101', 'Physics I', 4, 'Dr. Brown');

-- Example 10: INSERT with foreign keys
INSERT INTO enrollments (student_id, course_id, grade) VALUES
    (1, 1, 'A'),
    (1, 2, 'B+'),
    (2, 1, 'A-'),
    (2, 3, 'B'),
    (3, 2, 'C+'),
    (3, 4, 'B-');

-- Example 11: INSERT with array (if table had array column)
CREATE TABLE student_hobbies (
    student_id INTEGER REFERENCES students(student_id),
    hobbies TEXT[]
);

INSERT INTO student_hobbies (student_id, hobbies) VALUES
    (1, ARRAY['Reading', 'Swimming', 'Coding']),
    (2, ARRAY['Music', 'Gaming']),
    (3, ARRAY['Sports', 'Travel', 'Photography', 'Cooking']);

-- Query examples
SELECT * FROM students ORDER BY student_id;
SELECT * FROM courses;
SELECT * FROM enrollments;

-- Example: Verify inserted data
SELECT 
    s.first_name || ' ' || s.last_name as student_name,
    c.course_name,
    e.grade
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN courses c ON e.course_id = c.course_id
ORDER BY s.last_name, c.course_name;

-- Clean up
-- DROP TABLE IF EXISTS student_hobbies CASCADE;
-- DROP TABLE IF EXISTS enrollments CASCADE;
-- DROP TABLE IF EXISTS courses CASCADE;
-- DROP TABLE IF EXISTS students CASCADE;
-- DROP TABLE IF EXISTS students_backup CASCADE;

