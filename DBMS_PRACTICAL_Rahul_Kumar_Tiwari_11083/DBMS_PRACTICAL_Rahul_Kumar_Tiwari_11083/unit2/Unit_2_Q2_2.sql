-- Name: Rahul_Kumar_Tiwari
-- Roll Number: RU-25-11083
-- Unit Number: 2
-- Question Number: 2.2
-- Practical Title: Relational Model, Keys & Integrity Constraints
-- PostgreSQL 15+

CREATE SCHEMA IF NOT EXISTS online_exam;
SET search_path TO online_exam;

CREATE TABLE Student (
    student_id INTEGER PRIMARY KEY,
    email VARCHAR(120) NOT NULL UNIQUE,
    student_name VARCHAR(100) NOT NULL
);

CREATE TABLE Subject (
    subject_id INTEGER PRIMARY KEY,
    subject_code VARCHAR(12) NOT NULL UNIQUE,
    subject_name VARCHAR(100) NOT NULL
);

CREATE TABLE Exam (
    exam_id INTEGER PRIMARY KEY,
    subject_id INTEGER NOT NULL REFERENCES Subject(subject_id),
    exam_date DATE NOT NULL,
    total_marks NUMERIC(5,2) NOT NULL CHECK (total_marks > 0)
);

CREATE TABLE Question (
    question_id INTEGER PRIMARY KEY,
    exam_id INTEGER NOT NULL REFERENCES Exam(exam_id) ON DELETE CASCADE,
    question_text TEXT NOT NULL,
    marks NUMERIC(4,2) NOT NULL CHECK (marks > 0)
);

CREATE TABLE Student_Response (
    student_id INTEGER REFERENCES Student(student_id),
    question_id INTEGER REFERENCES Question(question_id),
    response_text TEXT,
    marks_awarded NUMERIC(4,2) DEFAULT 0 CHECK (marks_awarded >= 0),
    PRIMARY KEY(student_id, question_id)
);

-- Candidate keys: Student.student_id and Student.email.
-- Selected primary key: student_id. Superkeys include student_id plus any
-- additional attributes. Domain integrity: types and CHECK constraints.
-- Entity integrity: primary keys cannot be NULL or duplicated.
-- Referential integrity: foreign keys must reference existing parent rows.

INSERT INTO Student VALUES (1,'one@example.com','Nisha Das');
INSERT INTO Subject VALUES (10,'DBMS101','Database Systems');
INSERT INTO Exam VALUES (100,10,'2026-12-28',100);
INSERT INTO Question VALUES (1001,100,'Define a primary key.',5);
INSERT INTO Student_Response VALUES (1,1001,'A unique non-null identifier.',5);

-- Invalid case 1: duplicate email violates UNIQUE.
DO $$
BEGIN
  INSERT INTO Student VALUES (2,'one@example.com','Duplicate Email');
EXCEPTION WHEN unique_violation THEN
  RAISE NOTICE 'Rejected: duplicate candidate key (email).';
END $$;

-- Invalid case 2: response references a non-existing question.
DO $$
BEGIN
  INSERT INTO Student_Response(student_id,question_id,response_text)
  VALUES (1,9999,'Invalid reference');
EXCEPTION WHEN foreign_key_violation THEN
  RAISE NOTICE 'Rejected: question_id does not exist.';
END $$;

-- Invalid case 3: negative marks violate domain constraint.
DO $$
BEGIN
  INSERT INTO Exam VALUES (101,10,'2026-12-29',-10);
EXCEPTION WHEN check_violation THEN
  RAISE NOTICE 'Rejected: total_marks must be positive.';
END $$;

SELECT * FROM Student_Response;
