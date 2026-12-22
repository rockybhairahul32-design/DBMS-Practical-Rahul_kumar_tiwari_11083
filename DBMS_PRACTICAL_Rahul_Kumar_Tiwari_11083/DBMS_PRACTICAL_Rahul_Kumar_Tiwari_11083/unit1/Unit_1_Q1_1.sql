-- Name: Rahul_Kumar_Tiwari
-- Roll Number: RU-25-11083
-- Unit Number: 1
-- Question Number: 1.1
-- Practical Title: University Database Blueprint
-- PostgreSQL 15+

-- Three-schema architecture (conceptual notes):
-- External: separate views for Student, Faculty and Examination Cell.
-- Conceptual: Student, Department, Course and Enrollment relations below.
-- Internal: PostgreSQL tables, indexes, pages and storage files.
-- Logical data independence: add Student.email without changing user views.
-- Physical data independence: add an index without changing the logical schema.

CREATE SCHEMA IF NOT EXISTS university;
SET search_path TO university;

CREATE TABLE Department (
    dept_id INTEGER PRIMARY KEY,
    dept_name VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE Student (
    student_id INTEGER PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) UNIQUE,
    dept_id INTEGER NOT NULL REFERENCES Department(dept_id)
);

CREATE TABLE Course (
    course_id INTEGER PRIMARY KEY,
    course_title VARCHAR(100) NOT NULL,
    credits SMALLINT NOT NULL CHECK (credits BETWEEN 1 AND 6),
    dept_id INTEGER NOT NULL REFERENCES Department(dept_id)
);

CREATE TABLE Enrollment (
    student_id INTEGER REFERENCES Student(student_id),
    course_id INTEGER REFERENCES Course(course_id),
    semester VARCHAR(12) NOT NULL,
    grade VARCHAR(2),
    PRIMARY KEY (student_id, course_id, semester)
);

INSERT INTO Department VALUES
(10,'Computer Science'), (20,'Business'), (30,'Mathematics');

INSERT INTO Student VALUES
(101,'Aarav Sharma','aarav@example.com',10),
(102,'Diya Patel','diya@example.com',20);

INSERT INTO Course VALUES
(501,'Database Systems',4,10),
(502,'Business Analytics',3,20);

INSERT INTO Enrollment VALUES
(101,501,'Semester 3','A'),
(102,502,'Semester 3','B');

-- Example external views for different database users.
CREATE OR REPLACE VIEW student_portal AS
SELECT s.student_id, s.student_name, c.course_title, e.semester, e.grade
FROM Student s
JOIN Enrollment e ON e.student_id = s.student_id
JOIN Course c ON c.course_id = e.course_id;

CREATE OR REPLACE VIEW examination_cell_view AS
SELECT s.student_id, s.student_name, e.course_id, e.semester, e.grade
FROM Student s JOIN Enrollment e USING (student_id);

SELECT * FROM student_portal;
SELECT * FROM examination_cell_view;

-- Responsibilities:
-- DBA: security, backup, recovery, roles and performance.
-- Faculty: maintain course/marks information for assigned courses.
-- Student: view own profile, enrolments and grades.
-- Examination cell: verify enrolments and maintain examination results.
