-- Name: Rahul_Kumar_Tiwari
-- Roll Number: RU-25-11083
-- Unit Number: 3
-- Question Number: 3.1
-- Practical Title: Academic Records: DDL, DML & Constraints
-- PostgreSQL 15+

DROP SCHEMA IF EXISTS academic CASCADE;
CREATE SCHEMA academic;
SET search_path TO academic;

CREATE TABLE Department (
    dept_id INTEGER PRIMARY KEY,
    dept_name VARCHAR(80) NOT NULL UNIQUE
);
CREATE TABLE Faculty (
    faculty_id INTEGER PRIMARY KEY,
    faculty_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) UNIQUE NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES Department(dept_id)
);
CREATE TABLE Student (
    student_id INTEGER PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) UNIQUE NOT NULL,
    age SMALLINT CHECK(age BETWEEN 16 AND 60),
    dept_id INTEGER NOT NULL REFERENCES Department(dept_id)
);
CREATE TABLE Course (
    course_id INTEGER PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    credits SMALLINT CHECK(credits BETWEEN 1 AND 6),
    dept_id INTEGER NOT NULL REFERENCES Department(dept_id),
    faculty_id INTEGER REFERENCES Faculty(faculty_id)
);
CREATE TABLE Enrollment (
    student_id INTEGER REFERENCES Student(student_id),
    course_id INTEGER REFERENCES Course(course_id),
    semester SMALLINT NOT NULL CHECK(semester BETWEEN 1 AND 8),
    grade VARCHAR(2) CHECK(grade IN ('A','B','C','D','F')),
    PRIMARY KEY(student_id,course_id,semester)
);

INSERT INTO Department VALUES
(1,'Computer Science'),(2,'Electronics'),(3,'Management');

INSERT INTO Faculty VALUES
(11,'Dr. Rao','rao@college.edu',1),
(12,'Dr. Sen','sen@college.edu',1),
(13,'Dr. Das','das@college.edu',2),
(14,'Dr. Roy','roy@college.edu',3);

INSERT INTO Student VALUES
(101,'Aarav','aarav@college.edu',19,1),
(102,'Diya','diya@college.edu',20,1),
(103,'Kabir','kabir@college.edu',19,2),
(104,'Meera','meera@college.edu',18,3),
(105,'Rohan','rohan@college.edu',21,1),
(106,'Anaya','anaya@college.edu',20,2),
(107,'Ishaan','ishaan@college.edu',19,3),
(108,'Tara','tara@college.edu',18,1);

INSERT INTO Course VALUES
(201,'DBMS',4,1,11),(202,'Data Structures',4,1,12),
(203,'Networks',3,2,13),(204,'Marketing',3,3,14),
(205,'Statistics',3,1,11),(206,'Electronics',4,2,13);

INSERT INTO Enrollment VALUES
(101,201,3,'A'),(102,201,3,'B'),(103,203,3,'A'),
(104,204,3,'B'),(105,202,3,'A'),(106,206,3,'C'),
(107,204,3,'A'),(108,205,3,'B'),(101,202,3,'B'),
(102,205,3,'A'),(103,206,3,'B'),(105,201,3,'A');

-- ALTER examples.
ALTER TABLE Student ADD COLUMN city VARCHAR(60);
ALTER TABLE Student ALTER COLUMN city SET DEFAULT 'Bhilai';
UPDATE Student SET city='Durg' WHERE student_id=103;
UPDATE Student SET age=age+1 WHERE student_id=101;

-- Safe deletion: delete a student only when no enrollment references exist.
INSERT INTO Student VALUES (999,'Temporary','temp@college.edu',20,3,'Bhilai');
DELETE FROM Student WHERE student_id=999
AND NOT EXISTS (SELECT 1 FROM Enrollment e WHERE e.student_id=999);

-- Constraint demonstrations (handled so remaining script executes).
DO $$ BEGIN
  INSERT INTO Student VALUES (110,'Bad Age','bad@college.edu',12,1,'Bhilai');
EXCEPTION WHEN check_violation THEN
  RAISE NOTICE 'Rejected: age CHECK constraint.';
END $$;

DO $$ BEGIN
  INSERT INTO Student VALUES (111,'Bad Department','bad2@college.edu',20,999,'Bhilai');
EXCEPTION WHEN foreign_key_violation THEN
  RAISE NOTICE 'Rejected: department foreign key.';
END $$;

SELECT COUNT(*) AS student_count FROM Student;
SELECT COUNT(*) AS enrollment_count FROM Enrollment;
SELECT * FROM Student ORDER BY student_id;
