/* =====================================================================
   ChurnAnalysis.sql
   Project : Turning Losses into Loyalty - Analyzing Churn Risk in
             Subscription-Based Services
   Dataset : CustomerSubscriptions.csv  (10,000 customers)
   Dialect : MySQL 8.x  (also works in MySQL Workbench)
   ===================================================================== */

-- ---------------------------------------------------------------------
-- STEP 0 : Create database + table and load the CSV
-- ---------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS churn_db;
USE churn_db;

DROP TABLE IF EXISTS CustomerSubscriptions;
CREATE TABLE CustomerSubscriptions (
    CustomerID       VARCHAR(10)  PRIMARY KEY,
    Name             VARCHAR(60),
    Age              INT,
    Gender           VARCHAR(10),
    SubscriptionType VARCHAR(10),            -- Monthly / Quarterly / Yearly
    SubscriptionDate DATE,
    LastLoginDate    DATE,
    TotalSessions    INT,
    FeedbackScore    INT,                    -- 1 to 10
    IsChurned        TINYINT                 -- 1 = Churned, 0 = Active
);

-- Option A: MySQL Workbench -> right-click table -> Table Data Import Wizard
-- Option B: command (change the path to where your CSV is saved)
-- LOAD DATA LOCAL INFILE 'C:/path/CustomerSubscriptions.csv'
-- INTO TABLE CustomerSubscriptions
-- FIELDS TERMINATED BY ',' ENCLOSED BY '"'
-- LINES TERMINATED BY '\n'
-- IGNORE 1 ROWS;

-- Reference date used for "days since" calculations.
-- The dataset was built as on 19-Dec-2026. Use CURDATE() for live data.
SET @as_of_date = '2026-12-19';

-- Quick sanity check
SELECT COUNT(*) AS TotalRows, MIN(SubscriptionDate) AS FirstSub, MAX(SubscriptionDate) AS LastSub
FROM CustomerSubscriptions;

-- =====================================================================
-- PART 1 - SQL ANALYSIS
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Total number of active vs churned customers (by SubscriptionType)
-- ---------------------------------------------------------------------
SELECT SubscriptionType,
       SUM(CASE WHEN IsChurned = 0 THEN 1 ELSE 0 END) AS ActiveCustomers,
       SUM(CASE WHEN IsChurned = 1 THEN 1 ELSE 0 END) AS ChurnedCustomers,
       COUNT(*)                                       AS TotalCustomers
FROM   CustomerSubscriptions
GROUP  BY SubscriptionType
ORDER  BY TotalCustomers DESC;

-- ---------------------------------------------------------------------
-- 2. Average FeedbackScore by SubscriptionType and Gender
-- ---------------------------------------------------------------------
SELECT SubscriptionType,
       Gender,
       ROUND(AVG(FeedbackScore), 2) AS AvgFeedbackScore,
       COUNT(*)                     AS Customers
FROM   CustomerSubscriptions
GROUP  BY SubscriptionType, Gender
ORDER  BY SubscriptionType, Gender;

-- ---------------------------------------------------------------------
-- 3. Customers with TotalSessions < 5 AND FeedbackScore < 5
-- ---------------------------------------------------------------------
SELECT CustomerID, Name, Age, Gender, SubscriptionType,
       TotalSessions, FeedbackScore, IsChurned
FROM   CustomerSubscriptions
WHERE  TotalSessions < 5
  AND  FeedbackScore < 5
ORDER  BY TotalSessions, FeedbackScore;

-- ---------------------------------------------------------------------
-- 4. Customers who have not logged in for the past 60 days
-- ---------------------------------------------------------------------
SELECT CustomerID, Name, SubscriptionType, LastLoginDate,
       DATEDIFF(@as_of_date, LastLoginDate) AS DaysSinceLastLogin,
       IsChurned
FROM   CustomerSubscriptions
WHERE  DATEDIFF(@as_of_date, LastLoginDate) > 60
ORDER  BY DaysSinceLastLogin DESC;

-- ---------------------------------------------------------------------
-- 5. Churn rate by SubscriptionType
-- ---------------------------------------------------------------------
SELECT SubscriptionType,
       COUNT(*)                                   AS TotalCustomers,
       SUM(IsChurned)                             AS ChurnedCustomers,
       ROUND(100.0 * SUM(IsChurned) / COUNT(*), 2) AS ChurnRatePct
FROM   CustomerSubscriptions
GROUP  BY SubscriptionType
ORDER  BY ChurnRatePct DESC;

-- ---------------------------------------------------------------------
-- 6. Top 10 customers with the longest subscriptions (oldest SubscriptionDate)
-- ---------------------------------------------------------------------
SELECT CustomerID, Name, SubscriptionType, SubscriptionDate,
       DATEDIFF(@as_of_date, SubscriptionDate) AS SubscriptionDays,
       IsChurned
FROM   CustomerSubscriptions
ORDER  BY SubscriptionDate ASC, CustomerID ASC
LIMIT  10;

-- ---------------------------------------------------------------------
-- 7. Age group-wise churn analysis
-- ---------------------------------------------------------------------
SELECT CASE WHEN Age BETWEEN 18 AND 25 THEN '18-25'
            WHEN Age BETWEEN 26 AND 35 THEN '26-35'
            WHEN Age BETWEEN 36 AND 45 THEN '36-45'
            WHEN Age BETWEEN 46 AND 55 THEN '46-55'
            ELSE '56+' END                          AS AgeGroup,
       COUNT(*)                                     AS TotalCustomers,
       SUM(IsChurned)                               AS ChurnedCustomers,
       ROUND(100.0 * SUM(IsChurned) / COUNT(*), 2)  AS ChurnRatePct
FROM   CustomerSubscriptions
GROUP  BY AgeGroup
ORDER  BY AgeGroup;

-- ---------------------------------------------------------------------
-- BONUS (for Line Chart). Monthly churn trend based on SubscriptionDate
-- ---------------------------------------------------------------------
SELECT DATE_FORMAT(SubscriptionDate, '%Y-%m') AS SubscriptionMonth,
       COUNT(*)                                     AS TotalCustomers,
       SUM(IsChurned)                               AS ChurnedCustomers,
       ROUND(100.0 * SUM(IsChurned) / COUNT(*), 2)  AS ChurnRatePct
FROM   CustomerSubscriptions
GROUP  BY DATE_FORMAT(SubscriptionDate, '%Y-%m')
ORDER  BY SubscriptionMonth;

-- ---------------------------------------------------------------------
-- BONUS (for KPIs). Dashboard KPI summary
-- ---------------------------------------------------------------------
SELECT COUNT(*)                                    AS TotalCustomers,
       ROUND(100.0 * SUM(IsChurned) / COUNT(*), 2) AS PctChurned,
       ROUND(AVG(FeedbackScore), 2)                AS AvgFeedbackScore,
       ROUND(AVG(DATEDIFF(@as_of_date, LastLoginDate)), 1)                       AS AvgDaysSinceLastLogin
FROM   CustomerSubscriptions;

-- ---------------------------------------------------------------------
-- EXPORT RESULTS FOR EXCEL / POWER BI
-- ---------------------------------------------------------------------
-- Method 1: In MySQL Workbench run a query, then click "Export" in the
--           result grid and save as CSV.
-- Method 2: Save results in temporary tables (example below).
CREATE TEMPORARY TABLE tmp_churn_by_subscription AS
SELECT SubscriptionType, COUNT(*) AS TotalCustomers, SUM(IsChurned) AS ChurnedCustomers,
       ROUND(100.0 * SUM(IsChurned) / COUNT(*), 2) AS ChurnRatePct
FROM CustomerSubscriptions GROUP BY SubscriptionType;

SELECT * FROM tmp_churn_by_subscription;
