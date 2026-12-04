Create Database insurance_analytics;

USE insurance_analytics;

show tables;

select * from policydata;



## Q1. Total number of customers
SELECT COUNT(DISTINCT `Customer ID`) AS total_customers
FROM customerinfo;


## Q2.Total number of policies issued
SELECT COUNT(DISTINCT `Policy Id`) AS total_policies
FROM policydetails;

## Q3. Total claim amount
SELECT SUM(`Claim Amount`) AS total_claim_amount
FROM `claim data`;

## Q4. Average Coverage Amount per Policy
SELECT ROUND(AVG(`Coverage Amount`), 2) AS average_coverage
FROM policydetails;

## Q5. Average Premium Amount per Policy
SELECT ROUND(AVG(`Premium Amount`), 2) AS average_premium
FROM policydetails;

## Q6. Percentage of Policies Currently Active
SELECT
    ROUND(
        SUM(CASE WHEN Status = 'Active' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS active_percentage
FROM policydetails;

## Q7. Active, Lapsed and Terminated Policies
SELECT
    Status,
    COUNT(*) AS policy_count
FROM policydetails
GROUP BY Status;

## Q8. Which Policy Status Has the Highest Number of Policies
SELECT
    Status,
    COUNT(*) AS policy_count
FROM policydetails
GROUP BY Status
ORDER BY policy_count DESC
LIMIT 1;

## Q9. Ratio Between Active and Inactive Policies
## Active and Inactive count
SELECT
    SUM(CASE WHEN Status = 'Active' THEN 1 ELSE 0 END)
        AS active_policies,

    SUM(CASE WHEN Status <> 'Active' THEN 1 ELSE 0 END)
        AS inactive_policies

FROM policydetails;

## Ratio
SELECT
    ROUND(
        SUM(CASE WHEN Status = 'Active' THEN 1 ELSE 0 END)
        /
        SUM(CASE WHEN Status <> 'Active' THEN 1 ELSE 0 END),
        3
    ) AS active_inactive_ratio
FROM policydetails;

## Q10. Which Age Group Has the Highest Number of Policies
SELECT
    CASE
        WHEN c.Age BETWEEN 18 AND 29 THEN '18-29'
        WHEN c.Age BETWEEN 30 AND 39 THEN '30-39'
        WHEN c.Age BETWEEN 40 AND 49 THEN '40-49'
        WHEN c.Age BETWEEN 50 AND 59 THEN '50-59'
        ELSE '60+'
    END AS age_group,

    COUNT(*) AS policy_count

FROM customerinfo c

JOIN policydetails p
    ON c.`Customer ID` = p.`Customer ID`

GROUP BY age_group
ORDER BY policy_count DESC;

## Q11.Top Three Age Groups by Policy Count
SELECT
    CASE
        WHEN c.Age BETWEEN 18 AND 29 THEN '18-29'
        WHEN c.Age BETWEEN 30 AND 39 THEN '30-39'
        WHEN c.Age BETWEEN 40 AND 49 THEN '40-49'
        WHEN c.Age BETWEEN 50 AND 59 THEN '50-59'
        ELSE '60+'
    END AS age_group,

    COUNT(p.`Policy Id`) AS policy_count

FROM customerinfo c

JOIN policydetails p
    ON c.`Customer Id` = p.`Customer Id`

GROUP BY age_group

ORDER BY policy_count DESC

LIMIT 3;

## Q12. Which Gender Has the Highest Policy Participation
SELECT
    c.Gender,
    COUNT(p.`Policy Id`) AS policy_count

FROM customerinfo c

JOIN policydetails p
    ON c.`Customer Id` = p.`Customer Id`

GROUP BY c.Gender
ORDER BY policy_count DESC;

## Q13.Difference Between Male and Female Policy Counts
SELECT
    ABS(
        SUM(CASE WHEN c.Gender = 'Male' THEN 1 ELSE 0 END)
        -
        SUM(CASE WHEN c.Gender = 'Female' THEN 1 ELSE 0 END)
    ) AS gender_difference

FROM customerinfo c

JOIN policydetails p
    ON c.`Customer Id` = p.`Customer Id`;
    
## Q14. Policy Type With Maximum Number of Policies
SELECT
    `Policy Type`,
    COUNT(*) AS policy_count
FROM policydetails
GROUP BY `Policy Type`
ORDER BY policy_count DESC
LIMIT 1;

## Q15. Policy Type With Minimum Number of Policies
SELECT
    `Policy Type`,
    COUNT(*) AS policy_count
FROM policydetails
GROUP BY `Policy Type`
ORDER BY policy_count ASC
LIMIT 1;

## Q16.Compare Auto and Health Policies
	SELECT
    `Policy Type`,
    COUNT(*) AS policy_count
FROM policydetails
WHERE `Policy Type` IN ('Auto', 'Health')
GROUP BY `Policy Type`;

## Q17.Total Policies Across All Policy Types
SELECT
    `Policy Type`,
    COUNT(*) AS policy_count
FROM policydetails
GROUP BY `Policy Type` WITH ROLLUP;

## Q18. Yearly Premium Amount
SELECT
    YEAR(`Policy Start Date`) AS policy_year,
    SUM(`Premium Amount`) AS total_premium
FROM policydetails
GROUP BY YEAR(`Policy Start Date`)
ORDER BY policy_year;

## Q19. Average Premium Growth Rate Over All Years
WITH yearly AS (
    SELECT
        YEAR(`Policy Start Date`) AS policy_year,
        SUM(`Premium Amount`) AS total_premium
    FROM policydetails
    GROUP BY YEAR(`Policy Start Date`)
),
growth AS (
    SELECT
        total_premium,
        LAG(total_premium) OVER (ORDER BY policy_year)
        AS previous_premium
    FROM yearly
)
SELECT
    ROUND(
        AVG(
            (total_premium - previous_premium)
            / previous_premium * 100
        ), 2
    ) AS average_growth_rate
FROM growth
WHERE previous_premium IS NOT NULL;

## Q20. Premium Growth Trend Increasing or Decreasing
WITH yearly AS (
    SELECT
        YEAR(`Policy Start Date`) AS policy_year,
        SUM(`Premium Amount`) AS total_premium
    FROM policydetails
    GROUP BY YEAR(`Policy Start Date`)
),
growth AS (
    SELECT
        policy_year,
        total_premium,
        LAG(total_premium) OVER (ORDER BY policy_year)
        AS previous_premium
    FROM yearly
)
SELECT
    policy_year,
    ROUND(
        (total_premium - previous_premium)
        / previous_premium * 100, 2
    ) AS growth_rate,
    CASE
        WHEN total_premium > previous_premium THEN 'Increasing'
        WHEN total_premium < previous_premium THEN 'Decreasing'
        ELSE 'No Change'
    END AS growth_trend
FROM growth
WHERE previous_premium IS NOT NULL;

## Q21. Difference Between Highest and Lowest Premium Growth Rates
WITH yearly AS (
    SELECT
        YEAR(`Policy Start Date`) AS policy_year,
        SUM(`Premium Amount`) AS total_premium
    FROM policydetails
    GROUP BY YEAR(`Policy Start Date`)
),
growth AS (
    SELECT
        total_premium,
        LAG(total_premium) OVER (ORDER BY policy_year)
        AS previous_premium
    FROM yearly
),
rates AS (
    SELECT
        (total_premium - previous_premium)
        / previous_premium * 100 AS growth_rate
    FROM growth
    WHERE previous_premium IS NOT NULL
)
SELECT
    ROUND(MAX(growth_rate), 2) AS highest_growth,
    ROUND(MIN(growth_rate), 2) AS lowest_growth,
    ROUND(MAX(growth_rate) - MIN(growth_rate), 2)
    AS growth_difference
FROM rates;

## Q22.Yearly Trend of Policies Ending from 2016 to 2034
SELECT
    YEAR(`Policy End Date`) AS ending_year,
    COUNT(*) AS policies_ending
FROM policydetails
WHERE YEAR(`Policy End Date`) BETWEEN 2016 AND 2034
GROUP BY YEAR(`Policy End Date`)
ORDER BY ending_year;




