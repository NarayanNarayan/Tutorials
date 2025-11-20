-- Primary Key Constraint Examples
-- This file demonstrates primary key constraints in PostgreSQL

-- Clean up
DROP TABLE IF EXISTS students CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS order_items CASCADE;

-- Example 1: Primary key on a single column (SERIAL)
CREATE TABLE students (
    student_id SERIAL PRIMARY KEY,  -- SERIAL auto-increments and creates primary key
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE
);

-- Example 2: Primary key defined separately
CREATE TABLE courses (
    course_id INTEGER,
    course_code VARCHAR(10),
    course_name VARCHAR(100),
    PRIMARY KEY (course_id)  -- Primary key defined at table level
);

-- Example 3: Composite primary key (multiple columns)
CREATE TABLE enrollments (
    student_id INTEGER,
    course_id INTEGER,
    enrollment_date DATE,
    grade VARCHAR(2),
    PRIMARY KEY (student_id, course_id)  -- Composite primary key
);

-- Example 4: Primary key with custom name
CREATE TABLE employees (
    emp_id INTEGER,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    CONSTRAINT pk_employees PRIMARY KEY (emp_id)
);

-- Example 5: Adding primary key to existing table
CREATE TABLE products (
    product_id INTEGER,
    product_name VARCHAR(100),
    price DECIMAL(10, 2)
);

-- Add primary key constraint
ALTER TABLE products
ADD PRIMARY KEY (product_id);

-- Example 6: Primary key with BIGSERIAL
CREATE TABLE large_table (
    id BIGSERIAL PRIMARY KEY,  -- For very large tables
    data TEXT
);

-- Example 7: Primary key with UUID (useful for distributed systems)
CREATE TABLE users (
    user_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL
);

-- Insert sample data
INSERT INTO students (first_name, last_name, email) VALUES
    ('Alice', 'Johnson', 'alice@example.com'),
    ('Bob', 'Smith', 'bob@example.com'),
    ('Charlie', 'Brown', 'charlie@example.com');

INSERT INTO courses (course_id, course_code, course_name) VALUES
    (1, 'CS101', 'Introduction to Computer Science'),
    (2, 'MATH201', 'Calculus I'),
    (3, 'ENG101', 'English Composition');

INSERT INTO enrollments (student_id, course_id, enrollment_date, grade) VALUES
    (1, 1, '2024-01-15', 'A'),
    (1, 2, '2024-01-15', 'B+'),
    (2, 1, '2024-01-16', 'A-'),
    (2, 3, '2024-01-16', 'B');

INSERT INTO products (product_id, product_name, price) VALUES
    (1, 'Laptop', 999.99),
    (2, 'Mouse', 29.99),
    (3, 'Keyboard', 79.99);

INSERT INTO users (username, email) VALUES
    ('alice_user', 'alice.user@example.com'),
    ('bob_user', 'bob.user@example.com');

-- Example 8: Try to insert duplicate primary key (will fail)
-- INSERT INTO students (student_id, first_name, last_name, email)
-- VALUES (1, 'Duplicate', 'ID', 'duplicate@example.com');
-- ERROR: duplicate key value violates unique constraint "students_pkey"

-- Example 9: Try to insert NULL primary key (will fail)
-- INSERT INTO students (student_id, first_name, last_name, email)
-- VALUES (NULL, 'Null', 'ID', 'null@example.com');
-- ERROR: null value in column "student_id" violates not-null constraint

-- Example 10: Query to see primary key information
SELECT
    tc.table_name,
    kcu.column_name,
    tc.constraint_name
FROM information_schema.table_constraints AS tc
JOIN information_schema.key_column_usage AS kcu
    ON tc.constraint_name = kcu.constraint_name
WHERE tc.constraint_type = 'PRIMARY KEY'
    AND tc.table_schema = 'public'
ORDER BY tc.table_name, kcu.ordinal_position;

-- Example 11: Dropping primary key
-- ALTER TABLE products DROP CONSTRAINT products_pkey;

-- Example 12: Recreating primary key
-- ALTER TABLE products ADD PRIMARY KEY (product_id);

-- Query examples
SELECT * FROM students;
SELECT * FROM courses;
SELECT * FROM enrollments;
SELECT * FROM products;
SELECT * FROM users;

-- Example 13: Using primary key in joins
SELECT 
    s.first_name || ' ' || s.last_name AS student_name,
    c.course_name,
    e.grade
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN courses c ON e.course_id = c.course_id;

-- Clean up
-- DROP TABLE IF EXISTS students CASCADE;
-- DROP TABLE IF EXISTS courses CASCADE;
-- DROP TABLE IF EXISTS enrollments CASCADE;
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS products CASCADE;
-- DROP TABLE IF EXISTS large_table CASCADE;
-- DROP TABLE IF EXISTS users CASCADE;

