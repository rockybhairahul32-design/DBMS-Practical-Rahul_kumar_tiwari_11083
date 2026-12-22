-- Name: Rahul_Kumar_Tiwari
-- Roll Number: RU-25-11083
-- Unit Number: 2
-- Question Number: 2.1
-- Practical Title: ER Model for a Campus Placement System
-- PostgreSQL 15+

-- ER design summary:
-- Department 1:M Student; Department 1:M Job (through Company).
-- Student M:N Job is resolved by Application.
-- Application 1:M Interview.
-- Company 1:M Job.
-- Student attributes: Student_ID (key), Name (composite: first/last),
-- Phone (multivalued in conceptual ER), DOB; Age is derived from DOB.

CREATE SCHEMA IF NOT EXISTS placement;
SET search_path TO placement;

CREATE TABLE Department (
    department_id INTEGER PRIMARY KEY,
    department_name VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE Student (
    student_id INTEGER PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE,
    email VARCHAR(120) NOT NULL UNIQUE,
    department_id INTEGER NOT NULL REFERENCES Department(department_id)
);

-- Separate table models a multivalued phone attribute.
CREATE TABLE Student_Phone (
    student_id INTEGER REFERENCES Student(student_id) ON DELETE CASCADE,
    phone VARCHAR(15) NOT NULL,
    PRIMARY KEY(student_id, phone)
);

CREATE TABLE Company (
    company_id INTEGER PRIMARY KEY,
    company_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Job (
    job_id INTEGER PRIMARY KEY,
    company_id INTEGER NOT NULL REFERENCES Company(company_id),
    job_title VARCHAR(100) NOT NULL,
    package_lpa NUMERIC(6,2) CHECK (package_lpa > 0)
);

-- Associative entity resolves Student M:N Job.
CREATE TABLE Application (
    application_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES Student(student_id),
    job_id INTEGER NOT NULL REFERENCES Job(job_id),
    applied_on DATE NOT NULL DEFAULT CURRENT_DATE,
    application_status VARCHAR(20) DEFAULT 'Applied',
    UNIQUE(student_id, job_id)
);

CREATE TABLE Interview (
    interview_id INTEGER PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES Application(application_id),
    interview_round SMALLINT NOT NULL CHECK (interview_round > 0),
    interview_at TIMESTAMP NOT NULL,
    result VARCHAR(20)
);

INSERT INTO Department VALUES (1,'Computer Science'),(2,'Electronics');
INSERT INTO Student VALUES
(101,'Aman','Jain','2005-02-10','aman@example.com',1),
(102,'Sara','Khan','2004-07-12','sara@example.com',1);
INSERT INTO Student_Phone VALUES (101,'9000000011'),(101,'9000000012');
INSERT INTO Company VALUES (10,'TechNova'),(20,'DataWorks');
INSERT INTO Job VALUES (501,10,'Software Trainee',5.50),(502,20,'Data Analyst',6.00);
INSERT INTO Application VALUES (1001,101,501,CURRENT_DATE,'Applied'),
(1002,102,502,CURRENT_DATE,'Shortlisted');
INSERT INTO Interview VALUES (9001,1002,1,CURRENT_TIMESTAMP + INTERVAL '2 days','Pending');

SELECT a.application_id, s.first_name, s.last_name, j.job_title, c.company_name
FROM Application a JOIN Student s USING(student_id)
JOIN Job j USING(job_id) JOIN Company c USING(company_id);

-- Participation: Student and Job must participate in an Application only
-- when they apply; Application has total participation in Student and Job.
