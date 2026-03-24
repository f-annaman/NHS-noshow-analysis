-- ============================================================
-- NHS Appointment No-Show & Wait Time Analysis
-- PostgreSQL Queries
-- ============================================================


-- ============================================================
-- SECTION 1: DATABASE SETUP
-- Run this first to create the table and load data
-- (The Jupyter notebook also does this automatically)
-- ============================================================

CREATE TABLE IF NOT EXISTS appointments (
    appointment_id       INTEGER PRIMARY KEY,
    appointment_date     TIMESTAMP,
    patient_age          INTEGER,
    gender               VARCHAR(10),
    department           VARCHAR(50),
    appointment_type     VARCHAR(20),
    scheduled_hour       INTEGER,
    waiting_time_minutes INTEGER,
    reminder_sent        VARCHAR(5),
    previous_no_shows    INTEGER,
    appointment_status   VARCHAR(20)
);

-- Load CSV (update the path to match your machine)
-- COPY appointments FROM '/path/to/data/healthcare_appointment_no_show_wait_time.csv'
-- CSV HEADER DELIMITER ',';


-- ============================================================
-- SECTION 2: BASIC EXPLORATION
-- ============================================================

-- How many total appointments are there?
SELECT COUNT(*) AS total_appointments
FROM appointments;

-- What are the distinct appointment statuses and counts?
SELECT appointment_status, COUNT(*) AS count
FROM appointments
GROUP BY appointment_status
ORDER BY count DESC;

-- What departments exist?
SELECT DISTINCT department
FROM appointments
ORDER BY department;

-- What is the date range?
SELECT
    MIN(appointment_date) AS earliest_date,
    MAX(appointment_date) AS latest_date
FROM appointments;

-- Gender split
SELECT gender, COUNT(*) AS total
FROM appointments
GROUP BY gender;


-- ============================================================
-- SECTION 3: NO-SHOW ANALYSIS
-- ============================================================

-- Q1: What is the overall no-show rate?
SELECT
    COUNT(*)                                                            AS total_appointments,
    SUM(CASE WHEN appointment_status = 'No-Show' THEN 1 ELSE 0 END)   AS no_shows,
    ROUND(
        100.0 * SUM(CASE WHEN appointment_status = 'No-Show' THEN 1 ELSE 0 END) / COUNT(*),
        2
    )                                                                   AS no_show_rate_pct
FROM appointments;


-- Q2: No-show rate by department (ranked highest to lowest)
SELECT
    department,
    COUNT(*)                                                            AS total_appointments,
    SUM(CASE WHEN appointment_status = 'No-Show' THEN 1 ELSE 0 END)   AS no_shows,
    ROUND(
        100.0 * SUM(CASE WHEN appointment_status = 'No-Show' THEN 1 ELSE 0 END) / COUNT(*),
        2
    )                                                                   AS no_show_rate_pct
FROM appointments
GROUP BY department
ORDER BY no_show_rate_pct DESC;


-- Q3: Does sending a reminder reduce no-shows?
SELECT
    reminder_sent,
    COUNT(*)                                                            AS total_appointments,
    SUM(CASE WHEN appointment_status = 'No-Show' THEN 1 ELSE 0 END)   AS no_shows,
    ROUND(
        100.0 * SUM(CASE WHEN appointment_status = 'No-Show' THEN 1 ELSE 0 END) / COUNT(*),
        2
    )                                                                   AS no_show_rate_pct
FROM appointments
GROUP BY reminder_sent
ORDER BY reminder_sent;


-- Q4: Do patients with more previous no-shows keep missing appointments?
SELECT
    previous_no_shows,
    COUNT(*)                                                            AS total_appointments,
    SUM(CASE WHEN appointment_status = 'No-Show' THEN 1 ELSE 0 END)   AS no_shows,
    ROUND(
        100.0 * SUM(CASE WHEN appointment_status = 'No-Show' THEN 1 ELSE 0 END) / COUNT(*),
        2
    )                                                                   AS no_show_rate_pct
FROM appointments
GROUP BY previous_no_shows
ORDER BY previous_no_shows;


-- Q6: New vs follow-up — which type has higher no-show rate?
SELECT
    appointment_type,
    COUNT(*)                                                            AS total_appointments,
    SUM(CASE WHEN appointment_status = 'No-Show' THEN 1 ELSE 0 END)   AS no_shows,
    ROUND(
        100.0 * SUM(CASE WHEN appointment_status = 'No-Show' THEN 1 ELSE 0 END) / COUNT(*),
        2
    )                                                                   AS no_show_rate_pct
FROM appointments
GROUP BY appointment_type
ORDER BY no_show_rate_pct DESC;


-- Q7: No-show rate by age group
SELECT
    CASE
        WHEN patient_age < 18 THEN 'Under 18'
        WHEN patient_age < 35 THEN '18-34'
        WHEN patient_age < 50 THEN '35-49'
        WHEN patient_age < 65 THEN '50-64'
        ELSE '65+'
    END                                                                 AS age_group,
    COUNT(*)                                                            AS total_appointments,
    SUM(CASE WHEN appointment_status = 'No-Show' THEN 1 ELSE 0 END)   AS no_shows,
    ROUND(
        100.0 * SUM(CASE WHEN appointment_status = 'No-Show' THEN 1 ELSE 0 END) / COUNT(*),
        2
    )                                                                   AS no_show_rate_pct
FROM appointments
GROUP BY age_group
ORDER BY no_show_rate_pct DESC;


-- No-show rate by gender
SELECT
    gender,
    COUNT(*)                                                            AS total_appointments,
    SUM(CASE WHEN appointment_status = 'No-Show' THEN 1 ELSE 0 END)   AS no_shows,
    ROUND(
        100.0 * SUM(CASE WHEN appointment_status = 'No-Show' THEN 1 ELSE 0 END) / COUNT(*),
        2
    )                                                                   AS no_show_rate_pct
FROM appointments
GROUP BY gender;


-- ============================================================
-- SECTION 4: WAIT TIME ANALYSIS
-- ============================================================

-- Q5: Average wait time by hour of day (completed appointments only)
SELECT
    scheduled_hour,
    ROUND(AVG(waiting_time_minutes), 1)  AS avg_wait_minutes,
    COUNT(*)                             AS completed_appointments
FROM appointments
WHERE appointment_status = 'Completed'
GROUP BY scheduled_hour
ORDER BY scheduled_hour;


-- Q8: Wait time summary by department
SELECT
    department,
    ROUND(AVG(waiting_time_minutes), 1)  AS avg_wait_minutes,
    MIN(waiting_time_minutes)            AS min_wait,
    MAX(waiting_time_minutes)            AS max_wait,
    ROUND(STDDEV(waiting_time_minutes), 1) AS stddev_wait,
    COUNT(*)                             AS completed_appointments
FROM appointments
WHERE appointment_status = 'Completed'
GROUP BY department
ORDER BY avg_wait_minutes DESC;


-- Average wait time by appointment type
SELECT
    appointment_type,
    ROUND(AVG(waiting_time_minutes), 1)  AS avg_wait_minutes,
    COUNT(*)                             AS total
FROM appointments
WHERE appointment_status = 'Completed'
GROUP BY appointment_type;


-- Wait time compared across all statuses
SELECT
    appointment_status,
    ROUND(AVG(waiting_time_minutes), 1)  AS avg_wait_minutes,
    COUNT(*)                             AS total
FROM appointments
GROUP BY appointment_status
ORDER BY avg_wait_minutes DESC;


-- ============================================================
-- SECTION 5: COMBINED / ADVANCED INSIGHTS
-- ============================================================

-- Reminder effect broken down by department
SELECT
    department,
    reminder_sent,
    ROUND(
        100.0 * SUM(CASE WHEN appointment_status = 'No-Show' THEN 1 ELSE 0 END) / COUNT(*),
        2
    )                                    AS no_show_rate_pct,
    COUNT(*)                             AS total
FROM appointments
GROUP BY department, reminder_sent
ORDER BY department, reminder_sent;


-- Busiest hours of the day (volume of appointments)
SELECT
    scheduled_hour,
    COUNT(*)                             AS total_appointments
FROM appointments
GROUP BY scheduled_hour
ORDER BY total_appointments DESC;


-- Monthly trend in no-show rate
SELECT
    TO_CHAR(appointment_date, 'YYYY-MM')                               AS month,
    COUNT(*)                                                            AS total_appointments,
    SUM(CASE WHEN appointment_status = 'No-Show' THEN 1 ELSE 0 END)   AS no_shows,
    ROUND(
        100.0 * SUM(CASE WHEN appointment_status = 'No-Show' THEN 1 ELSE 0 END) / COUNT(*),
        2
    )                                                                   AS no_show_rate_pct
FROM appointments
GROUP BY month
ORDER BY month;


-- High-risk patients: 4+ previous no-shows — which departments are they in?
SELECT
    department,
    COUNT(*)                             AS high_risk_patients,
    ROUND(
        100.0 * SUM(CASE WHEN appointment_status = 'No-Show' THEN 1 ELSE 0 END) / COUNT(*),
        2
    )                                    AS actual_no_show_rate_pct
FROM appointments
WHERE previous_no_shows = 4
GROUP BY department
ORDER BY actual_no_show_rate_pct DESC;
