# Credit Risk SQL Analysis

SQL analysis of credit bureau data for 51,336 loan applicants, using MySQL.

## Results
![SQL Results 1](sql-results.png)
![Approved Flag Results](sql-approved-flag.png)
## Objective
Find which customer groups have higher or lower credit scores and delinquency.

## Data
Kaggle: External_Cibil_Dataset (credit bureau data, India).

## What I Did
- Loaded the CSV into MySQL and converted blank cells to NULL
- Converted text columns to numbers and rebuilt Delinquent_Flag
- Built age, income and score bands with CASE WHEN
- Used GROUP BY with COUNT and AVG for segment analysis
- Checked results against my Excel and Power BI dashboards

## Key Findings
- Married customers score higher than Single (682 vs 674)
- Score rises with age: 673 (18-25) to 690 (46+)
- Missed payments lower the score: 674 vs 682
- About 30% of customers have missed at least one payment

## Tools
MySQL, SQL

## Related
- Excel version: https://github.com/Disha2910/credit-risk-mis-dashboard
- Power BI version: https://github.com/Disha2910/credit-risk-powerbi-dashboard
