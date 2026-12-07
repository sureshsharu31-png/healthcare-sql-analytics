-- Q1: List all patients with their age

SELECT 
    first_name || ' ' || last_name AS patient_name,
    date_of_birth,
    EXTRACT(YEAR FROM AGE(date_of_birth)) AS age
FROM patients;

-- Q2: Find all Emergency encounters

SELECT 
    encounter_id,
    patient_id,
    admission_timestamp,
    discharge_timestamp
FROM encounters
WHERE encounter_type = 'Emergency';

-- Q3: Count patients by gender

SELECT 
    gender,
    COUNT(*) AS patient_count
FROM patients
GROUP BY gender;

-- Q4: Calculate length of stay for each encounter (in days)

SELECT 
    encounter_id,
    admission_timestamp,
    discharge_timestamp,
    ROUND(EXTRACT(EPOCH FROM (discharge_timestamp - admission_timestamp)) / 86400.0, 2) AS los_days
FROM encounters
WHERE discharge_timestamp IS NOT NULL
ORDER BY los_days DESC;

-- Q5: Categorize length of stay into tiers

SELECT 
    encounter_id,
    ROUND(EXTRACT(EPOCH FROM (discharge_timestamp - admission_timestamp)) / 86400.0, 1) AS los_days,
    CASE 
        WHEN (discharge_timestamp - admission_timestamp) < INTERVAL '1 day' THEN 'Same Day'
        WHEN (discharge_timestamp - admission_timestamp) <= INTERVAL '3 days' THEN 'Short Stay'
        WHEN (discharge_timestamp - admission_timestamp) <= INTERVAL '7 days' THEN 'Medium Stay'
        ELSE 'Long Stay'
    END AS stay_category
FROM encounters
WHERE discharge_timestamp IS NOT NULL;

-- Q6: Calculate wait time from triage to admission (in minutes)

SELECT 
    encounter_id,
    ROUND(EXTRACT(EPOCH FROM (admission_timestamp - triage_timestamp)) / 60.0, 1) AS wait_minutes,
    CASE 
        WHEN (admission_timestamp - triage_timestamp) <= INTERVAL '30 minutes' THEN 'Fast'
        WHEN (admission_timestamp - triage_timestamp) <= INTERVAL '60 minutes' THEN 'Normal'
        WHEN (admission_timestamp - triage_timestamp) <= INTERVAL '120 minutes' THEN 'Slow'
        ELSE 'Critical Delay'
    END AS wait_status
FROM encounters
WHERE triage_timestamp IS NOT NULL
ORDER BY wait_minutes DESC;

-- Q7: Age group classification

SELECT 
    p.first_name || ' ' || p.last_name AS patient_name,
    EXTRACT(YEAR FROM AGE(p.date_of_birth)) AS age,
    CASE 
        WHEN EXTRACT(YEAR FROM AGE(p.date_of_birth)) < 18 THEN 'Pediatric'
        WHEN EXTRACT(YEAR FROM AGE(p.date_of_birth)) BETWEEN 18 AND 39 THEN 'Young Adult'
        WHEN EXTRACT(YEAR FROM AGE(p.date_of_birth)) BETWEEN 40 AND 64 THEN 'Middle-Aged'
        ELSE 'Senior'
    END AS age_group
FROM patients p;

-- Q8: Average LOS by department

SELECT 
    d.department_name,
    COUNT(e.encounter_id) AS total_encounters,
    ROUND(AVG(EXTRACT(EPOCH FROM (e.discharge_timestamp - e.admission_timestamp)) / 86400.0), 2) AS avg_los_days
FROM encounters e
JOIN departments d ON e.department_id = d.department_id
WHERE e.discharge_timestamp IS NOT NULL
GROUP BY d.department_name
ORDER BY avg_los_days DESC;

-- Q9: Revenue by encounter type

SELECT 
    encounter_type,
    COUNT(*) AS encounter_count,
    SUM(total_charges) AS total_revenue,
    ROUND(AVG(total_charges), 2) AS avg_charge
FROM encounters
GROUP BY encounter_type
ORDER BY total_revenue DESC;

-- Q10: Department performance summary

SELECT 
    d.department_name,
    COUNT(e.encounter_id) AS total_encounters,
    SUM(e.total_charges) AS total_revenue,
    SUM(CASE WHEN e.discharge_disposition = 'AMA' THEN 1 ELSE 0 END) AS ama_count,
    ROUND(
        SUM(CASE WHEN e.discharge_disposition = 'AMA' THEN 1 ELSE 0 END)::NUMERIC / 
        COUNT(e.encounter_id) * 100, 2
    ) AS ama_rate_pct
FROM encounters e
JOIN departments d ON e.department_id = d.department_id
GROUP BY d.department_name
ORDER BY ama_rate_pct DESC;

-- Q11: Running total of charges by department

WITH monthly_charges AS (
    SELECT 
        d.department_name,
        DATE_TRUNC('month', e.admission_timestamp) AS month,
        SUM(e.total_charges) AS monthly_total
    FROM encounters e
    JOIN departments d ON e.department_id = d.department_id
    GROUP BY d.department_name, DATE_TRUNC('month', e.admission_timestamp)
)
SELECT 
    department_name,
    TO_CHAR(month, 'YYYY-MM') AS month,
    monthly_total,
    SUM(monthly_total) OVER (
        PARTITION BY department_name 
        ORDER BY month
    ) AS running_total
FROM monthly_charges
ORDER BY department_name, month;

-- Q12: Rank doctors by total charges

SELECT 
    d.first_name || ' ' || d.last_name AS doctor_name,
    d.specialty,
    COUNT(e.encounter_id) AS total_patients,
    SUM(e.total_charges) AS total_charges,
    RANK() OVER (ORDER BY SUM(e.total_charges) DESC) AS revenue_rank
FROM doctors d
JOIN encounters e ON d.doctor_id = e.doctor_id
GROUP BY d.doctor_id, d.first_name, d.last_name, d.specialty;

-- Q13: 30-day readmission detection

WITH patient_encounters AS (
    SELECT 
        e.patient_id,
        p.first_name || ' ' || p.last_name AS patient_name,
        e.encounter_id,
        e.admission_timestamp,
        e.discharge_timestamp,
        LAG(e.discharge_timestamp) OVER (
            PARTITION BY e.patient_id 
            ORDER BY e.admission_timestamp
        ) AS prev_discharge
    FROM encounters e
    JOIN patients p ON e.patient_id = p.patient_id
)
SELECT 
    patient_name,
    encounter_id,
    admission_timestamp,
    discharge_timestamp,
    prev_discharge,
    CASE 
        WHEN prev_discharge IS NULL THEN 'First Visit'
        WHEN (admission_timestamp - prev_discharge) <= INTERVAL '30 days' THEN '30-Day Readmission'
        ELSE 'Routine'
    END AS readmission_flag,
    CASE 
        WHEN prev_discharge IS NOT NULL 
        THEN ROUND(EXTRACT(EPOCH FROM (admission_timestamp - prev_discharge)) / 86400.0, 1)
        ELSE NULL
    END AS days_since_discharge
FROM patient_encounters
ORDER BY patient_id, admission_timestamp;

-- Q14: Procedure cost ranking per department

WITH procedure_costs AS (
    SELECT 
        d.department_name,
        pr.procedure_name,
        pr.cost,
        RANK() OVER (PARTITION BY d.department_name ORDER BY pr.cost DESC) AS cost_rank
    FROM procedures pr
    JOIN encounters e ON pr.encounter_id = e.encounter_id
    JOIN departments d ON e.department_id = d.department_id
)
SELECT 
    department_name,
    procedure_name,
    cost,
    cost_rank
FROM procedure_costs
WHERE cost_rank <= 3
ORDER BY department_name, cost_rank;

-- Q15: Patient visit frequency with LAG for gap analysis

WITH patient_visits AS (
    SELECT 
        p.first_name || ' ' || p.last_name AS patient_name,
        e.encounter_id,
        e.admission_timestamp,
        LAG(e.admission_timestamp) OVER (
            PARTITION BY e.patient_id 
            ORDER BY e.admission_timestamp
        ) AS previous_visit
    FROM encounters e
    JOIN patients p ON e.patient_id = p.patient_id
)
SELECT 
    patient_name,
    encounter_id,
    admission_timestamp,
    previous_visit,
    CASE 
        WHEN previous_visit IS NULL THEN 'First Visit'
        ELSE ROUND(EXTRACT(EPOCH FROM (admission_timestamp - previous_visit)) / 86400.0, 0)::TEXT || ' days'
    END AS gap_from_previous
FROM patient_visits
ORDER BY patient_name, admission_timestamp;

-- Q16: Medication duration analysis

SELECT 
    m.medication_name,
    m.dosage,
    p.first_name || ' ' || p.last_name AS patient_name,
    m.prescribed_date,
    m.discontinued_date,
    (m.discontinued_date - m.prescribed_date) AS days_on_medication
FROM medications m
JOIN encounters e ON m.encounter_id = e.encounter_id
JOIN patients p ON e.patient_id = p.patient_id
ORDER BY (m.discontinued_date - m.prescribed_date) DESC;

-- Q17: Monthly encounter trends with month-over-month change

WITH monthly_stats AS (
    SELECT 
        DATE_TRUNC('month', admission_timestamp) AS month,
        COUNT(*) AS encounter_count,
        SUM(total_charges) AS revenue
    FROM encounters
    GROUP BY 1
)
SELECT 
    TO_CHAR(month, 'YYYY-MM') AS month,
    encounter_count,
    revenue,
    LAG(encounter_count) OVER (ORDER BY month) AS prev_month_encounters,
    ROUND(
        (encounter_count - LAG(encounter_count) OVER (ORDER BY month))::NUMERIC / 
        NULLIF(LAG(encounter_count) OVER (ORDER BY month), 0) * 100, 
        2
    ) AS encounter_growth_pct
FROM monthly_stats
ORDER BY month;

-- Q18: Diagnosis frequency with CASE for severity grouping

SELECT 
    diagnosis_code,
    COUNT(*) AS frequency,
    SUM(total_charges) AS total_cost,
    CASE 
        WHEN COUNT(*) >= 3 THEN 'High Volume'
        WHEN COUNT(*) >= 2 THEN 'Moderate'
        ELSE 'Low Volume'
    END AS volume_category
FROM encounters
GROUP BY diagnosis_code
ORDER BY frequency DESC;

-- Q19: Comprehensive patient summary (capstone query)

WITH patient_encounters AS (
    SELECT 
        patient_id,
        COUNT(*) AS total_visits,
        SUM(total_charges) AS total_spent,
        MIN(admission_timestamp) AS first_visit,
        MAX(admission_timestamp) AS last_visit,
        SUM(CASE WHEN encounter_type = 'Emergency' THEN 1 ELSE 0 END) AS er_visits,
        SUM(CASE WHEN discharge_disposition = 'AMA' THEN 1 ELSE 0 END) AS ama_count
    FROM encounters
    GROUP BY patient_id
)
SELECT 
    p.first_name || ' ' || p.last_name AS patient_name,
    EXTRACT(YEAR FROM AGE(p.date_of_birth)) AS age,
    p.insurance_type,
    pe.total_visits,
    pe.total_spent,
    pe.er_visits,
    pe.ama_count,
    TO_CHAR(pe.first_visit, 'YYYY-MM-DD') AS first_visit_date,
    TO_CHAR(pe.last_visit, 'YYYY-MM-DD') AS last_visit_date
FROM patient_encounters pe
JOIN patients p ON pe.patient_id = p.patient_id
ORDER BY pe.total_spent DESC;

-- Q20: Final boss — Department efficiency dashboard

WITH dept_metrics AS (
    SELECT 
        d.department_name,
        COUNT(e.encounter_id) AS total_encounters,
        ROUND(AVG(EXTRACT(EPOCH FROM (e.discharge_timestamp - e.admission_timestamp)) / 86400.0), 2) AS avg_los,
        SUM(e.total_charges) AS total_revenue,
        SUM(CASE WHEN e.discharge_disposition = 'Home' THEN 1 ELSE 0 END) AS discharged_home,
        SUM(CASE WHEN e.encounter_type = 'Emergency' THEN 1 ELSE 0 END) AS emergency_count
    FROM encounters e
    JOIN departments d ON e.department_id = d.department_id
    WHERE e.discharge_timestamp IS NOT NULL
    GROUP BY d.department_name
)
SELECT 
    department_name,
    total_encounters,
    avg_los,
    total_revenue,
    ROUND((discharged_home::NUMERIC / total_encounters) * 100, 1) AS discharge_home_pct,
    emergency_count,
    RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank,
    RANK() OVER (ORDER BY avg_los) AS efficiency_rank
FROM dept_metrics
ORDER BY revenue_rank;

-- Q21: 30-day readmissions using a self-join
-- Cross-check for Q13

SELECT
    first_visit.patient_id,
    first_visit.encounter_id AS index_encounter,
    return_visit.encounter_id AS readmission_encounter,
    ROUND(
        EXTRACT(EPOCH FROM (
            return_visit.admission_timestamp -
            first_visit.discharge_timestamp
        )) / 86400.0, 1
    ) AS days_between
FROM encounters AS first_visit
JOIN encounters AS return_visit
    ON return_visit.patient_id = first_visit.patient_id
    AND return_visit.admission_timestamp > first_visit.discharge_timestamp
    AND return_visit.admission_timestamp <=
        first_visit.discharge_timestamp + INTERVAL '30 days'
ORDER BY first_visit.patient_id;







