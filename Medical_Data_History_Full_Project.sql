/*
MEDICAL DATA HISTORY PROJECT
Database: project_medical_data_history
MySQL: compatible with MySQL 5.7+

Before running:
1. Connect to the project database using your assigned credentials.
2. Run: USE project_medical_data_history;
3. Run each question separately and inspect the result.
4. Question 5 requires UPDATE permission. Your remote account currently returns
   Error 1142, so ask your trainer/admin to grant permission. Do not try to bypass it.
*/

USE project_medical_data_history;

-- Optional: inspect available tables
SHOW TABLES;

-- Q1. First name, last name and gender of male patients
SELECT first_name, last_name, gender
FROM patients
WHERE gender = 'M';

-- Q2. First and last names of patients with no allergy value (NULL)
SELECT first_name, last_name
FROM patients
WHERE allergies IS NULL;

-- Q3. First names beginning with C
SELECT first_name
FROM patients
WHERE first_name LIKE 'C%';

-- Q4. First and last names for weights from 100 through 120 inclusive
SELECT first_name, last_name
FROM patients
WHERE weight BETWEEN 100 AND 120;

-- Q5. Replace NULL allergies with NKA
-- This is the requested query, but your current remote account lacks UPDATE permission.
-- Run only after your trainer/database administrator grants UPDATE permission.
UPDATE patients
SET allergies = 'NKA'
WHERE allergies IS NULL;

-- Q6. Full name in one column
SELECT CONCAT(first_name, ' ', last_name) AS full_name
FROM patients;

-- Q7. Patient names and full province name
SELECT p.first_name, p.last_name, pr.province_name
FROM patients AS p
JOIN province_names AS pr
  ON p.province_id = pr.province_id;

-- Q8. Number of patients born in 2010
SELECT COUNT(*) AS patients_born_in_2010
FROM patients
WHERE YEAR(birth_date) = 2010;

-- Q9. Patient(s) with the greatest height
SELECT first_name, last_name, height
FROM patients
WHERE height = (SELECT MAX(height) FROM patients);

-- Q10. All columns for the specified patient IDs
SELECT *
FROM patients
WHERE patient_id IN (1, 45, 534, 879, 1000);

-- Q11. Total number of admissions
SELECT COUNT(*) AS total_admissions
FROM admissions;

-- Q12. Admissions where admission and discharge happened on the same date
SELECT *
FROM admissions
WHERE admission_date = discharge_date;

-- Q13. Total admissions for patient_id 579
SELECT COUNT(*) AS admissions_for_patient_579
FROM admissions
WHERE patient_id = 579;

-- Q14. Unique cities for patients in province NS
SELECT DISTINCT city
FROM patients
WHERE province_id = 'NS';

-- Q15. Patients taller than 160 and heavier than 70
SELECT first_name, last_name, birth_date
FROM patients
WHERE height > 160
  AND weight > 70;

-- Q16. Unique birth years, ascending
SELECT DISTINCT YEAR(birth_date) AS birth_year
FROM patients
WHERE birth_date IS NOT NULL
ORDER BY birth_year ASC;

-- Q17. First names that occur exactly once
SELECT first_name
FROM patients
GROUP BY first_name
HAVING COUNT(*) = 1;

-- Q18. Patient IDs and first names that start and end with s, at least 6 chars
SELECT patient_id, first_name
FROM patients
WHERE first_name LIKE 's____s%'
  AND CHAR_LENGTH(first_name) >= 6;

-- Q19. Patients with a Dementia diagnosis
SELECT DISTINCT p.patient_id, p.first_name, p.last_name
FROM patients AS p
JOIN admissions AS a
  ON p.patient_id = a.patient_id
WHERE a.diagnosis = 'Dementia';

-- Q20. Every first name, ordered by name length then alphabetically
SELECT first_name
FROM patients
ORDER BY CHAR_LENGTH(first_name) ASC, first_name ASC;

-- Q21. Male and female patient totals in one row
SELECT
    SUM(CASE WHEN gender = 'M' THEN 1 ELSE 0 END) AS male_patients,
    SUM(CASE WHEN gender = 'F' THEN 1 ELSE 0 END) AS female_patients
FROM patients;

-- Q22. Same task is repeated in the supplied project document; same query as Q21
SELECT
    SUM(CASE WHEN gender = 'M' THEN 1 ELSE 0 END) AS male_patients,
    SUM(CASE WHEN gender = 'F' THEN 1 ELSE 0 END) AS female_patients
FROM patients;

-- Q23. Patient and diagnosis combinations with more than one admission
SELECT patient_id, diagnosis
FROM admissions
GROUP BY patient_id, diagnosis
HAVING COUNT(*) > 1;

-- Q24. Patient count by city, highest count first, then city name
SELECT city, COUNT(*) AS total_patients
FROM patients
GROUP BY city
ORDER BY total_patients DESC, city ASC;

-- Q25. List people as either Patient or Doctor
SELECT first_name, last_name, 'Patient' AS role
FROM patients
UNION ALL
SELECT first_name, last_name, 'Doctor' AS role
FROM doctors;

-- Q26. Allergies by popularity; exclude NULL
SELECT allergies, COUNT(*) AS patient_count
FROM patients
WHERE allergies IS NOT NULL
GROUP BY allergies
ORDER BY patient_count DESC, allergies ASC;

-- Q27. Patients born in the 1970s, earliest birth date first
SELECT first_name, last_name, birth_date
FROM patients
WHERE birth_date >= '1970-01-01'
  AND birth_date < '1980-01-01'
ORDER BY birth_date ASC;

-- Q28. LAST,FIRST format; last name uppercase, first name lowercase;
-- sort by first name descending
SELECT CONCAT(UPPER(last_name), ',', LOWER(first_name)) AS formatted_name
FROM patients
ORDER BY first_name DESC;

-- Q29. Province IDs whose patients' combined height is at least 7000
SELECT province_id, SUM(height) AS total_height
FROM patients
GROUP BY province_id
HAVING SUM(height) >= 7000;

-- Q30. Difference between maximum and minimum weight for last name Maroni
SELECT MAX(weight) - MIN(weight) AS weight_difference
FROM patients
WHERE last_name = 'Maroni';

-- Q31. Every day number 1-31 and admissions on that day, including zero days
SELECT day_list.day_of_month,
       COUNT(a.admission_date) AS admission_count
FROM (
    SELECT 1 AS day_of_month UNION ALL SELECT 2 UNION ALL
    SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL
    SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL
    SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL
    SELECT 12 UNION ALL SELECT 13 UNION ALL SELECT 14 UNION ALL
    SELECT 15 UNION ALL SELECT 16 UNION ALL SELECT 17 UNION ALL
    SELECT 18 UNION ALL SELECT 19 UNION ALL SELECT 20 UNION ALL
    SELECT 21 UNION ALL SELECT 22 UNION ALL SELECT 23 UNION ALL
    SELECT 24 UNION ALL SELECT 25 UNION ALL SELECT 26 UNION ALL
    SELECT 27 UNION ALL SELECT 28 UNION ALL SELECT 29 UNION ALL
    SELECT 30 UNION ALL SELECT 31
) AS day_list
LEFT JOIN admissions AS a
  ON DAY(a.admission_date) = day_list.day_of_month
GROUP BY day_list.day_of_month
ORDER BY admission_count DESC, day_list.day_of_month ASC;

-- Q32. Count patients in weight bands (100-109 => 100, 110-119 => 110, etc.)
SELECT FLOOR(weight / 10) * 10 AS weight_group,
       COUNT(*) AS patient_count
FROM patients
WHERE weight IS NOT NULL
GROUP BY FLOOR(weight / 10) * 10
ORDER BY weight_group DESC;

-- Q33. BMI obesity flag: 1 if BMI >= 30, otherwise 0
-- Height is stored in cm; convert to metres before calculating BMI.
SELECT patient_id,
       weight,
       height,
       CASE
           WHEN height IS NOT NULL AND height > 0
                AND weight / POW(height / 100.0, 2) >= 30 THEN 1
           ELSE 0
       END AS isObese
FROM patients;

-- Q34. Epilepsy patients whose attending doctor's first name is Lisa;
-- include the doctor's specialty.
SELECT DISTINCT
       p.patient_id,
       p.first_name,
       p.last_name,
       d.speciality
FROM patients AS p
JOIN admissions AS a
  ON p.patient_id = a.patient_id
JOIN doctors AS d
  ON a.attending_doctor_id = d.doctor_id
WHERE a.diagnosis = 'Epilepsy'
  AND d.first_name = 'Lisa';
