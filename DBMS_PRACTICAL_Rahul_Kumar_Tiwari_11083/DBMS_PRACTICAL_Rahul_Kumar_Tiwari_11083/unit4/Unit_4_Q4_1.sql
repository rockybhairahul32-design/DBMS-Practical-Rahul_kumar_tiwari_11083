-- Name: Rahul_Kumar_Tiwari
-- Roll Number: RU-25-11083
-- Unit Number: 4
-- Question Number: 4.1
-- Practical Title: Functional Dependency & Candidate-Key Analyzer
-- PostgreSQL 15+

-- Relation:
-- UNIVERSITY_RECORD(Student_ID, Student_Name, Dept_ID, Dept_Name,
-- Course_ID, Course_Name, Faculty_ID, Faculty_Name, Grade)
--
-- Assumed realistic FDs:
-- Student_ID -> Student_Name, Dept_ID
-- Dept_ID -> Dept_Name
-- Course_ID -> Course_Name, Faculty_ID
-- Faculty_ID -> Faculty_Name
-- (Student_ID, Course_ID) -> Grade
--
-- Candidate key: (Student_ID, Course_ID).
-- Partial dependencies: Student_ID -> Student_Name, Dept_ID;
-- Course_ID -> Course_Name, Faculty_ID.
-- Transitive dependencies: Student_ID -> Dept_ID -> Dept_Name;
-- Course_ID -> Faculty_ID -> Faculty_Name.
-- Primary key: selected candidate key (Student_ID, Course_ID).
-- Superkey: candidate key plus any extra attributes.

CREATE SCHEMA IF NOT EXISTS fd_lab;
SET search_path TO fd_lab;

CREATE TABLE University_Record (
    student_id INTEGER NOT NULL,
    student_name VARCHAR(100) NOT NULL,
    dept_id INTEGER NOT NULL,
    dept_name VARCHAR(80) NOT NULL,
    course_id INTEGER NOT NULL,
    course_name VARCHAR(100) NOT NULL,
    faculty_id INTEGER NOT NULL,
    faculty_name VARCHAR(100) NOT NULL,
    grade VARCHAR(2),
    PRIMARY KEY(student_id,course_id)
);

INSERT INTO University_Record VALUES
(1,'Aarav',10,'Computer Science',501,'DBMS',71,'Dr. Rao','A'),
(1,'Aarav',10,'Computer Science',502,'Networks',72,'Dr. Sen','B'),
(2,'Diya',10,'Computer Science',501,'DBMS',71,'Dr. Rao','A'),
(3,'Kabir',20,'Electronics',503,'Circuits',73,'Dr. Das','B');

-- Closure of {Student_ID, Course_ID}: all attributes are determined.
-- The following query displays the relation and confirms candidate key uniqueness.
SELECT student_id,course_id,COUNT(*)
FROM University_Record GROUP BY student_id,course_id HAVING COUNT(*) > 1;

-- Demonstrate key closure using staged FD expansion:
-- Start {Student_ID, Course_ID}
-- Student_ID adds Student_Name, Dept_ID; Dept_ID adds Dept_Name.
-- Course_ID adds Course_Name, Faculty_ID; Faculty_ID adds Faculty_Name.
-- The key pair also determines Grade.
SELECT * FROM University_Record ORDER BY student_id,course_id;

-- A single-attribute closure example: Student_ID+ does not determine Grade
-- because one student may take multiple courses.
SELECT student_id,COUNT(DISTINCT course_id) AS courses_taken
FROM University_Record GROUP BY student_id;
