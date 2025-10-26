SELECT *
FROM encounters
LIMIT 10;

SELECT *
FROM patients
LIMIT 10;

SELECT *
FROM payers
LIMIT 10;

SELECT *
FROM procedures
LIMIT 10;

USE hospital_db;

-- OBJECTIVE 1: ENCOUNTERS OVERVIEW

-- a. How many total encounters occurred each year?
SELECT 
    YEAR(start) AS Year, COUNT(Id) AS total_encounters
FROM
    encounters
GROUP BY 1
ORDER BY 1;

-- b. For each year, what percentage of all encounters belonged to each encounter class
-- (ambulatory, outpatient, wellness, urgent care, emergency, and inpatient)?
SELECT 
    YEAR(start) AS Year,
    
    ROUND(SUM(CASE WHEN encounterclass = 'ambulatory' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS pct_ambulatory,
    ROUND(SUM(CASE WHEN encounterclass = 'outpatient' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS pct_outpatient,
    ROUND(SUM(CASE WHEN encounterclass = 'wellness' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS pct_wellness,
    ROUND(SUM(CASE WHEN encounterclass = 'urgentcare' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS pct_urgentcare,
    ROUND(SUM(CASE WHEN encounterclass = 'emergency' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS pct_emergency,
    ROUND(SUM(CASE WHEN encounterclass = 'inpatient' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS pct_inpatient

FROM encounters
GROUP BY 1
ORDER BY 1;

-- c. What percentage of encounters were over 24 hours versus under 24 hours?

SELECT
	ROUND(SUM(CASE WHEN timestampdiff(HOUR,start,stop) >= 24 THEN 1 ELSE 0 END)*100.0/COUNT(*),1) AS over_24_hours,
    ROUND(SUM(CASE WHEN timestampdiff(HOUR,start,stop) < 24 THEN 1 ELSE 0 END)*100.0/COUNT(*),1) AS under_24_hours
FROM encounters;

-- OBJECTIVE 2: COST & COVERAGE INSIGHTS

-- a. How many encounters had zero payer coverage, and what percentage of total encounters does this represent?
SELECT COUNT(Payer_coverage)
FROM encounters
WHERE PAYER_COVERAGE = 0.00;

SELECT COUNT(Payer_coverage)
FROM encounters;

SELECT
	ROUND(SUM(CASE WHEN PAYER_COVERAGE = 0.00 THEN 1 ELSE 0 END)*100.0/COUNT(*),1) AS zero_payer_coverage
FROM encounters;

-- b. What are the top 10 most frequent procedures performed and the average base cost for each?
SELECT 
	CODE,
    DESCRIPTION, 
    COUNT(*) AS num_procedures,
    ROUND(AVG(base_cost),2) avg_base_cost
FROM
    procedures
GROUP BY 1,2
ORDER BY 3 DESC
LIMIT 10;

-- c. What are the top 10 procedures with the highest average base cost and the number of times they were performed?
SELECT 
	CODE,
    DESCRIPTION, 
    ROUND(AVG(base_cost),2) avg_base_cost,
    COUNT(*) AS num_procedures
FROM
    procedures
GROUP BY 1,2
ORDER BY 4 DESC
LIMIT 10;

-- d. What is the average total claim cost for encounters, broken down by payer?
SELECT
	p.name,ROUND(AVG(total_claim_cost),2) AS avg_total_claim_cost
FROM payers p
LEFT JOIN encounters e
	ON p.id = e.payer
GROUP BY 1
ORDER BY 2 DESC;

-- OBJECTIVE 3: PATIENT BEHAVIOR ANALYSIS

-- a. How many unique patients were admitted each quarter over time?
SELECT 
    YEAR(START) AS yr,
    QUARTER(START) AS qrtr,
    COUNT(DISTINCT PATIENT) AS num_unique_patients
FROM
    encounters
GROUP BY 1 , 2
ORDER BY 1 , 2;

-- b. How many patients were readmitted within 30 days of a previous encounter?
SELECT patient, start, stop
FROM encounters;

SELECT patient, start, stop,
	LEAD(start) OVER (PARTITION BY patient ORDER BY start) AS next_start_date
FROM encounters
ORDER BY 1,2;

WITH cte AS (SELECT patient, start, stop,
	LEAD(start) OVER (PARTITION BY patient ORDER BY start) AS next_start_date
	FROM encounters)
    
/*SELECT COUNT(DISTINCT patient) num_patient
FROM cte
WHERE DATEDIFF(next_start_date,stop) < 30;*/

-- c. Which patients had the most readmissions?
-- Slightly modify the previous query
SELECT patient, COUNT(*) as num_readmissions
FROM cte
WHERE DATEDIFF(next_start_date,stop) < 30
GROUP BY 1
ORDER BY 2 DESC;
