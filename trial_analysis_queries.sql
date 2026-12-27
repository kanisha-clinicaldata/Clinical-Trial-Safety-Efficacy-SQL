Project: Phase-III Cardiovascular Drug Trial Data Analysis
By: Kanisha Batra (3rd Year Pharm.D Student)

 Creating tables for patients, lab visits, and side effects
CREATE TABLE trial_subjects (
    subject_id INT,
    site_city VARCHAR(30),
    age INT,
    gender VARCHAR(10),
    treatment_arm VARCHAR(20),
    enrollment_date DATE
);

CREATE TABLE lab_visits (
    subject_id INT,
    visit_date DATE,
    baseline_sbp INT,
    week12_sbp INT,
    alt_u_l INT,
    total_bilirubin_mg_dl DECIMAL(3,1)
);

CREATE TABLE adverse_events (
    subject_id INT,
    ae_term VARCHAR(40),
    severity VARCHAR(20),
    onset_date DATE
);

 Adding patient trial data into the tables
INSERT INTO trial_subjects VALUES
(301, 'Mumbai', 56, 'Female', 'CardioPlus', '2026-01-10'),
(302, 'Delhi', 68, 'Male', 'Placebo', '2026-01-12'),
(303, 'Bengaluru', 49, 'Female', 'CardioPlus', '2026-01-15'),
(304, 'Mumbai', 73, 'Male', 'CardioPlus', '2026-01-18'),
(305, 'Delhi', 61, 'Female', 'Placebo', '2026-01-20'),
(306, 'Bengaluru', 52, 'Male', 'CardioPlus', '2026-01-22'),
(307, 'Mumbai', 65, 'Female', 'CardioPlus', '2026-01-25'),
(308, 'Delhi', 58, 'Male', 'Placebo', '2026-01-28'),
(309, 'Bengaluru', 70, 'Male', 'CardioPlus', '2026-02-01'),
(310, 'Mumbai', 47, 'Female', 'Placebo', '2026-02-03');

INSERT INTO lab_visits VALUES
(301, '2026-04-04', 160, 128, 34, 0.8),
(302, '2026-04-06', 166, 162, 29, 0.9),
(303, '2026-04-09', 154, 124, 148, 2.6),
(304, '2026-04-12', 172, 134, 42, 1.0),
(305, '2026-04-14', 152, 150, 26, 0.7),
(306, '2026-04-16', 158, 126, 38, 0.8),
(307, '2026-04-19', 168, 132, 165, 2.8),
(308, '2026-04-22', 156, 154, 31, 0.9),
(309, '2026-04-25', 170, 130, 52, 1.1);

INSERT INTO adverse_events VALUES
(302, 'Headache', 'Mild', '2026-01-20'),
(303, 'Hepatotoxicity', 'Severe', '2026-02-14'),
(304, 'Dizziness', 'Mild', '2026-02-02'),
(307, 'Hepatotoxicity', 'Severe', '2026-02-24'),
(308, 'Nausea', 'Moderate', '2026-02-05'),
(309, 'Fatigue', 'Mild', '2026-02-15');
 
 Q1: Finding patients who missed their Week 12 lab visit (Dropout check)
SELECT t.subject_id, t.site_city, t.treatment_arm
FROM trial_subjects AS t
LEFT JOIN lab_visits AS l
    ON t.subject_id = l.subject_id
WHERE l.visit_date IS NULL;

 Q2: Comparing average BP drop between CardioPlus and Placebo
SELECT 
    t.treatment_arm,
    AVG(l.baseline_sbp - l.week12_sbp) AS avg_sbp_reduction
FROM trial_subjects AS t
INNER JOIN lab_visits AS l
    ON t.subject_id = l.subject_id
GROUP BY t.treatment_arm;

 Q3: Checking liver toxicity risk using Hy's Law (ALT > 120 and Bilirubin > 2.4)
     (including NULL lab check)
SELECT 
    t.subject_id,
    t.treatment_arm,
    l.alt_u_l,
    l.total_bilirubin_mg_dl,
    CASE 
        WHEN l.alt_u_l IS NULL OR l.total_bilirubin_mg_dl IS NULL THEN 'Missing_Lab'
        WHEN l.alt_u_l > 120 AND l.total_bilirubin_mg_dl > 2.4 THEN 'Hy_Law_Alert'
        ELSE 'Normal_Safe'
    END AS liver_safety_status
FROM trial_subjects AS t
LEFT JOIN lab_visits AS l
    ON t.subject_id = l.subject_id;


 Q4: Calculating how many days after starting the drug each side effect happened
SELECT 
    t.subject_id,
    t.treatment_arm,
    a.ae_term,
    a.severity,
    DATEDIFF(a.onset_date, t.enrollment_date) AS days_to_onset
FROM trial_subjects AS t
INNER JOIN adverse_events AS a
    ON t.subject_id = a.subject_id
ORDER BY days_to_onset ASC;

 Q5: Counting total enrolled patients vs total side effects in each group
SELECT 
    t.treatment_arm,
    COUNT(DISTINCT t.subject_id) AS total_enrolled_patients,
    COUNT(a.ae_term) AS total_adverse_events
FROM trial_subjects AS t
LEFT JOIN adverse_events AS a
    ON t.subject_id = a.subject_id
GROUP BY t.treatment_arm;

