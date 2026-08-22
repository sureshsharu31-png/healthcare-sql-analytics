--schema 
CREATE TABLE patients (
    patient_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    date_of_birth DATE,
    gender VARCHAR(10),
    blood_type VARCHAR(5),
    insurance_type VARCHAR(20)
);

CREATE TABLE departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(100),
    floor_number INT,
    bed_capacity INT
);

CREATE TABLE doctors (
    doctor_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    specialty VARCHAR(100),
    department_id INT REFERENCES departments(department_id)
);

CREATE TABLE encounters (
    encounter_id INT PRIMARY KEY,
    patient_id INT REFERENCES patients(patient_id),
    doctor_id INT REFERENCES doctors(doctor_id),
    department_id INT REFERENCES departments(department_id),
    encounter_type VARCHAR(30),
    admission_timestamp TIMESTAMP,
    discharge_timestamp TIMESTAMP,
    triage_timestamp TIMESTAMP,
    discharge_disposition VARCHAR(30),
    diagnosis_code VARCHAR(10),
    total_charges NUMERIC(12,2)
);

CREATE TABLE procedures (
    procedure_id INT PRIMARY KEY,
    encounter_id INT REFERENCES encounters(encounter_id),
    procedure_name VARCHAR(200),
    procedure_timestamp TIMESTAMP,
    cost NUMERIC(10,2)
);

CREATE TABLE medications (
    medication_id INT PRIMARY KEY,
    encounter_id INT REFERENCES encounters(encounter_id),
    medication_name VARCHAR(100),
    dosage VARCHAR(50),
    prescribed_date DATE,
    discontinued_date DATE
);
