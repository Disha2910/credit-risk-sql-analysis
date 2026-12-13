/*
Project: Credit Risk Analysis (SQL)
Dataset: External_Cibil_Dataset (Kaggle), 51,336 credit bureau applicants
Database: MySQL, table credit_data
Goal: Find which customer groups have higher or lower credit scores and delinquency
Author: Disha Jadhav

Data preparation steps:
1. Imported the CSV into an existing table with text columns
2. Converted blank cells to NULL
3. Converted text columns to INT
4. Rebuilt Delinquent_Flag from num_times_delinquent
5. Built all bands with CASE WHEN (not using the Excel helper columns)

Results were checked against the Excel and Power BI dashboards.
*/
create table credit_data(PROSPECTID INT,
    num_times_delinquent VARCHAR(10),
    max_delinquency_level VARCHAR(10),
    num_deliq_6mts VARCHAR(10),
    num_deliq_12mts VARCHAR(10),
    num_times_30p_dpd VARCHAR(10),
    num_times_60p_dpd VARCHAR(10),
    tot_enq VARCHAR(10),
    CC_enq VARCHAR(10),
    PL_enq VARCHAR(10),
    enq_L12m VARCHAR(10),
    enq_L6m VARCHAR(10),
    MARITALSTATUS VARCHAR(20),
    EDUCATION VARCHAR(30),
    AGE INT,
    GENDER VARCHAR(5),
    NETMONTHLYINCOME VARCHAR(15),
    Time_With_Curr_Empr VARCHAR(10),
    CC_utilization VARCHAR(15),
    CC_Flag VARCHAR(5),
    PL_Flag VARCHAR(5),
    HL_Flag VARCHAR(5),
    GL_Flag VARCHAR(5),
    Credit_Score VARCHAR(10),
    Approved_Flag VARCHAR(5),
    Age_group VARCHAR(10),
    Delinquent_Flag VARCHAR(5),
    Score_Band VARCHAR(15),
    Income_Band VARCHAR(10),
    Utilization_Band VARCHAR(15)
);


select count(*) from credit_data;

UPDATE credit_data SET num_deliq_6mts = NULL WHERE TRIM(num_deliq_6mts) = '';
UPDATE credit_data SET num_deliq_12mts = NULL WHERE TRIM(num_deliq_12mts) = '';
UPDATE credit_data SET num_times_30p_dpd = NULL WHERE TRIM(num_times_30p_dpd) = '';
UPDATE credit_data SET num_times_60p_dpd = NULL WHERE TRIM(num_times_60p_dpd) = '';
UPDATE credit_data SET tot_enq = NULL WHERE TRIM(tot_enq) = '';
UPDATE credit_data SET CC_enq = NULL WHERE TRIM(CC_enq) = '';
UPDATE credit_data SET PL_enq = NULL WHERE TRIM(PL_enq) = '';
UPDATE credit_data SET enq_L12m = NULL WHERE TRIM(enq_L12m) = '';
UPDATE credit_data SET enq_L6m = NULL WHERE TRIM(enq_L6m) = '';
UPDATE credit_data SET CC_Flag = NULL WHERE TRIM(CC_Flag) = '';
UPDATE credit_data SET PL_Flag = NULL WHERE TRIM(PL_Flag) = '';
UPDATE credit_data SET HL_Flag = NULL WHERE TRIM(HL_Flag) = '';
UPDATE credit_data SET GL_Flag = NULL WHERE TRIM(GL_Flag) = '';
UPDATE credit_data SET Credit_Score = NULL WHERE TRIM(Credit_Score) = '';
UPDATE credit_data SET Delinquent_Flag = NULL WHERE TRIM(Delinquent_Flag) = '';


ALTER TABLE credit_data
  MODIFY num_times_delinquent INT,
  MODIFY max_delinquency_level INT,
  MODIFY num_deliq_6mts INT,
  MODIFY num_deliq_12mts INT,
  MODIFY num_times_30p_dpd INT,
  MODIFY num_times_60p_dpd INT,
  MODIFY tot_enq INT,
  MODIFY CC_enq INT,
  MODIFY PL_enq INT,
  MODIFY enq_L12m INT,
  MODIFY enq_L6m INT,
  MODIFY NETMONTHLYINCOME INT,
  MODIFY Time_With_Curr_Empr INT,
  MODIFY CC_Flag INT,
  MODIFY PL_Flag INT,
  MODIFY HL_Flag INT,
  MODIFY GL_Flag INT,
  MODIFY Credit_Score INT,
  MODIFY Delinquent_Flag INT;
  

-- Q1: Total applicants, average score, score range and delinquency % (data check)

SELECT COUNT(*) AS total_applicants,
       ROUND(AVG(Credit_Score)) AS avg_score,
       MIN(Credit_Score) AS min_score,
       MAX(Credit_Score) AS max_score,
       ROUND(AVG(Delinquent_Flag)*100,1) AS delinquency_pct
FROM credit_data;

SELECT Age_group, Income_Band, Score_Band, Utilization_Band FROM credit_data LIMIT 5;

-- Q2: Average credit score by age group

SELECT CASE WHEN AGE <= 25 THEN '18-25'
            WHEN AGE <= 35 THEN '26-35'
            WHEN AGE <= 45 THEN '36-45'
            ELSE '46+' END AS age_bucket,
       COUNT(*) AS customers, ROUND(AVG(Credit_Score)) AS avg_score
FROM credit_data GROUP BY age_bucket ORDER BY age_bucket;

-- Q3: Average credit score by income band

SELECT CASE WHEN NETMONTHLYINCOME IS NULL THEN 'Unknown'
            WHEN NETMONTHLYINCOME < 18000 THEN 'Low'
            WHEN NETMONTHLYINCOME < 30000 THEN 'Middle'
            ELSE 'High' END AS income_bucket,
       COUNT(*) AS customers, ROUND(AVG(Credit_Score)) AS avg_score
FROM credit_data GROUP BY income_bucket;

-- Q4: Customers by score band

SELECT CASE WHEN Credit_Score >= 700 THEN 'Excellent'
            WHEN Credit_Score >= 680 THEN 'Good'
            WHEN Credit_Score >= 650 THEN 'Fair'
            ELSE 'Poor' END AS score_bucket,
       COUNT(*) AS customers
FROM credit_data GROUP BY score_bucket;

-- Q5: Average credit score by marital status

SELECT MARITALSTATUS, COUNT(*) AS customers, ROUND(AVG(Credit_Score)) AS avg_score
FROM credit_data GROUP BY MARITALSTATUS;

-- Q6: Customers, average score and delinquency % by approved flag (P1 to P4)

SELECT Approved_Flag, COUNT(*) AS customers,
       ROUND(AVG(Credit_Score)) AS avg_score,
       ROUND(AVG(Delinquent_Flag)*100,1) AS delinquency_pct
FROM credit_data GROUP BY Approved_Flag ORDER BY Approved_Flag;

-- Q7: Missed payment vs no missed payment

SELECT CASE WHEN Delinquent_Flag = 1 THEN 'Missed Payment' ELSE 'No Missed Payment' END AS payment_status,
       COUNT(*) AS customers, ROUND(AVG(Credit_Score)) AS avg_score
FROM credit_data GROUP BY payment_status;

-- Q8: Average score by credit card utilization band (card holders only)

SELECT CASE WHEN CAST(REPLACE(CC_utilization,'%','') AS DECIMAL(6,2)) < 30 THEN 'Low'
            WHEN CAST(REPLACE(CC_utilization,'%','') AS DECIMAL(6,2)) < 70 THEN 'Medium'
            ELSE 'High' END AS util_bucket,
       COUNT(*) AS customers, ROUND(AVG(Credit_Score)) AS avg_score
FROM credit_data WHERE CC_utilization IS NOT NULL GROUP BY util_bucket;