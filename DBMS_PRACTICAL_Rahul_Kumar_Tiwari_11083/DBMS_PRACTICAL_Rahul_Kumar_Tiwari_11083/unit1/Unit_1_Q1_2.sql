-- Name: Rahul_Kumar_Tiwari
-- Roll Number: RU-25-11083
-- Unit Number: 1
-- Question Number: 1.2
-- Practical Title: Relational Database Design for a Clinic
-- PostgreSQL 15+

CREATE SCHEMA IF NOT EXISTS clinic;
SET search_path TO clinic;

CREATE TABLE Patient (
    patient_id INTEGER PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    date_of_birth DATE NOT NULL,
    phone VARCHAR(15) UNIQUE,
    address TEXT
);

CREATE TABLE Doctor (
    doctor_id INTEGER PRIMARY KEY,
    doctor_name VARCHAR(100) NOT NULL,
    specialization VARCHAR(80) NOT NULL,
    phone VARCHAR(15) UNIQUE
);

CREATE TABLE Appointment (
    appointment_id INTEGER PRIMARY KEY,
    patient_id INTEGER NOT NULL REFERENCES Patient(patient_id),
    doctor_id INTEGER NOT NULL REFERENCES Doctor(doctor_id),
    appointment_at TIMESTAMP NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Scheduled'
        CHECK (status IN ('Scheduled','Completed','Cancelled'))
);

CREATE TABLE Prescription (
    prescription_id INTEGER PRIMARY KEY,
    appointment_id INTEGER NOT NULL REFERENCES Appointment(appointment_id),
    medicine_name VARCHAR(100) NOT NULL,
    dosage VARCHAR(60) NOT NULL,
    days SMALLINT CHECK (days > 0)
);

CREATE TABLE Billing (
    bill_id INTEGER PRIMARY KEY,
    appointment_id INTEGER NOT NULL UNIQUE REFERENCES Appointment(appointment_id),
    amount NUMERIC(10,2) NOT NULL CHECK (amount >= 0),
    paid BOOLEAN NOT NULL DEFAULT FALSE,
    bill_date DATE NOT NULL DEFAULT CURRENT_DATE
);

INSERT INTO Patient VALUES
(1,'Riya Verma','2004-05-10','9000000001','Bhilai'),
(2,'Kabir Singh','2003-11-20','9000000002','Durg');

INSERT INTO Doctor VALUES
(11,'Dr. Mehta','General Medicine','9111111111'),
(12,'Dr. Rao','Dermatology','9222222222');

INSERT INTO Appointment VALUES
(101,1,11,'2026-12-22 10:00','Scheduled'),
(102,2,12,'2026-12-22 11:00','Completed');

INSERT INTO Prescription VALUES
(201,102,'Cetirizine','Once daily',5);

INSERT INTO Billing(bill_id,appointment_id,amount,paid)
VALUES (301,101,500.00,FALSE),(302,102,850.00,TRUE);

-- Data dictionary (column definitions are also visible via information_schema).
SELECT table_name, column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_schema = 'clinic'
ORDER BY table_name, ordinal_position;

-- Schema = design/definition; instance = records stored at a particular time.
SELECT * FROM Patient;
SELECT * FROM Appointment;

-- A DBMS reduces duplicate patient/doctor data through keys and normalization,
-- enforces consistency using constraints, supports concurrent transactions,
-- and provides backup/recovery facilities unlike isolated files.
