-- Departments
INSERT INTO departments VALUES
(1, 'Emergency', 1, 30),
(2, 'Cardiology', 3, 20),
(3, 'Orthopedics', 4, 15),
(4, 'Pediatrics', 2, 25),
(5, 'Neurology', 5, 12);

-- Doctors
INSERT INTO doctors VALUES
(101, 'Sarah', 'Chen', 'Emergency Medicine', 1),
(102, 'James', 'Wilson', 'Cardiology', 2),
(103, 'Maria', 'Garcia', 'Orthopedics', 3),
(104, 'David', 'Kim', 'Pediatrics', 4),
(105, 'Emily', 'Brown', 'Neurology', 5);

-- Patients
INSERT INTO patients VALUES
(1, 'John', 'Smith', '1985-03-15', 'Male', 'O+', 'Private'),
(2, 'Jane', 'Doe', '1990-07-22', 'Female', 'A+', 'Medicare'),
(3, 'Robert', 'Johnson', '1978-11-03', 'Male', 'B-', 'Medicaid'),
(4, 'Emily', 'Williams', '2015-06-10', 'Female', 'AB+', 'Private'),
(5, 'Michael', 'Brown', '1965-01-28', 'Male', 'O-', 'Medicare');

-- Encounters (various scenarios)
INSERT INTO encounters VALUES
(1001, 1, 101, 1, 'Emergency', '2024-01-15 08:30:00', '2024-01-16 14:00:00', '2024-01-15 08:00:00', 'Home', 'J18.9', 4500.00),
(1002, 2, 102, 2, 'Inpatient', '2024-01-16 10:00:00', '2024-01-20 11:00:00', '2024-01-16 09:45:00', 'Home', 'I21.0', 28500.00),
(1003, 3, 103, 3, 'Inpatient', '2024-01-18 14:00:00', '2024-01-22 09:00:00', '2024-01-18 13:30:00', 'Transferred', 'S72.001A', 15200.00),
(1004, 4, 104, 4, 'Emergency', '2024-01-20 16:45:00', '2024-01-20 22:30:00', '2024-01-20 16:00:00', 'Home', 'J06.9', 1800.00),
(1005, 5, 105, 5, 'Inpatient', '2024-01-22 07:00:00', '2024-02-05 10:00:00', '2024-01-22 06:30:00', 'Home', 'G40.909', 52000.00),
(1006, 1, 101, 1, 'Emergency', '2024-02-10 03:15:00', '2024-02-10 07:00:00', '2024-02-10 02:50:00', 'Home', 'R51.9', 950.00),
(1007, 2, 102, 2, 'Outpatient', '2024-03-01 09:00:00', '2024-03-01 10:30:00', NULL, 'Home', 'I10', 450.00),
(1008, 5, 101, 1, 'Emergency', '2024-03-05 22:00:00', '2024-03-06 04:00:00', '2024-03-05 21:45:00', 'AMA', 'J44.1', 3200.00);

-- Procedures
INSERT INTO procedures VALUES
(201, 1001, 'Chest X-Ray', '2024-01-15 09:00:00', 350.00),
(202, 1001, 'Blood Panel', '2024-01-15 09:15:00', 280.00),
(203, 1002, 'Cardiac Catheterization', '2024-01-17 08:00:00', 12000.00),
(204, 1003, 'Hip Replacement', '2024-01-19 07:00:00', 8500.00),
(205, 1005, 'EEG Monitoring', '2024-01-23 10:00:00', 1500.00);

-- Medications
INSERT INTO medications VALUES
(301, 1001, 'Acetaminophen', '500mg', '2024-01-15', '2024-01-16'),
(302, 1002, 'Aspirin', '81mg', '2024-01-16', '2024-01-20'),
(303, 1002, 'Metoprolol', '50mg', '2024-01-16', '2024-01-20'),
(304, 1003, 'Morphine', '10mg', '2024-01-19', '2024-01-21'),
(305, 1005, 'Levetiracetam', '500mg', '2024-01-22', '2024-02-05');
