
-- Healthcare SQL Analytics
-- Database schema with constraints and indexes

CREATE TABLE patients (
    patient_id INT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender VARCHAR(10),
    blood_type VARCHAR(5),
    insurance_type VARCHAR(20)
);

CREATE TABLE departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE,
    floor_number INT,
    bed_capacity INT CHECK (bed_capacity > 0)
);

CREATE TABLE doctors (
    doctor_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    specialization VARCHAR(100),
    department_id INT REFERENCES departments(department_id)
);

CREATE TABLE encounters (
    encounter_id INT PRIMARY KEY,
    patient_id INT NOT NULL REFERENCES patients(patient_id),
    doctor_id INT NOT NULL REFERENCES doctors(doctor_id),
    department_id INT NOT NULL REFERENCES departments(department_id),
    encounter_type VARCHAR(30) NOT NULL
        CHECK (encounter_type IN ('Emergency', 'Inpatient', 'Outpatient')),
    admission_timestamp TIMESTAMP NOT NULL,
    discharge_timestamp TIMESTAMP,
    triage_timestamp TIMESTAMP,
    discharge_disposition VARCHAR(30),
    diagnosis_code VARCHAR(10),
    total_charges NUMERIC(12,2) CHECK (total_charges >= 0),
    CHECK (
        discharge_timestamp IS NULL
        OR discharge_timestamp >= admission_timestamp
    ),
    CHECK (
        triage_timestamp IS NULL
        OR triage_timestamp <= admission_timestamp
    )
);

CREATE TABLE procedures (
    procedure_id INT PRIMARY KEY,
    encounter_id INT NOT NULL REFERENCES encounters(encounter_id),
    procedure_name VARCHAR(200),
    procedure_timestamp TIMESTAMP,
    cost NUMERIC(10,2) CHECK (cost >= 0)
);

CREATE TABLE medications (
    medication_id INT PRIMARY KEY,
    encounter_id INT NOT NULL REFERENCES encounters(encounter_id),
    medication_name VARCHAR(100),
    dosage VARCHAR(50),
    prescribed_date DATE,
    discontinued_date DATE,
    CHECK (
        discontinued_date IS NULL
        OR discontinued_date >= prescribed_date
    )
);

-- Indexes for frequently used joins and time-based analysis

CREATE INDEX idx_encounters_patient_time
ON encounters (patient_id, admission_timestamp);

CREATE INDEX idx_encounters_department
ON encounters (department_id);

CREATE INDEX idx_procedures_encounter
ON procedures (encounter_id);

CREATE INDEX idx_medications_encounter
ON medications (encounter_id);
