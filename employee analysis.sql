-- 1. Rank employees inside each department
select employeenumber ,department,monthlyincome,
rank() over(
             partition by department
             order by monthlyincome desc
             ) as incomerank
 from office.employees;
 
 -- 2.Compare each employee to department average
SELECT
    Department,
    EmployeeNumber,
    JobRole,
    MonthlyIncome,
    AVG(MonthlyIncome) OVER (PARTITION BY Department) AS dept_avg_income,
    MonthlyIncome - AVG(MonthlyIncome) OVER (PARTITION BY Department) AS income_vs_dept_avg
FROM office.employees;

-- 3. Find top 10% earners company-wide

SELECT *
FROM office.employees
WHERE MonthlyIncome IN (
    SELECT income
    FROM (
        SELECT DISTINCT MonthlyIncome AS income
        FROM office.employees
        ORDER BY MonthlyIncome DESC
        LIMIT 10
    ) AS top_salaries
);

-- 4. Attrition rate by job role and department

select department , 
JobRole,
count(*) as total_emp,
sum(case when attrition = 'yes' then 1 else 0 end) as attrition_count,
round(
     100.0*sum(case when attrition = 'yes' then 1 else 0 end)/count(*)
     , 2
     ) as attrition_rate
FROM office.employees
GROUP BY Department, JobRole
ORDER BY attrition_rate DESC;     
     
-- 5. Stuck in same role more than 5 years without promotion
SELECT
    EmployeeNumber,
    Department,
    JobRole,
    YearsInCurrentRole,
    YearsSinceLastPromotion,
    CASE
        WHEN YearsInCurrentRole > 5 AND YearsSinceLastPromotion > 5 THEN 'Needs review'
        ELSE 'Okay'
    END AS promotion_flag
FROM office.employees;   


-- 6. Stretch goal with salary quartiles
WITH salary_bands AS (
    SELECT
        Department,
        EmployeeNumber,
        JobRole,
        MonthlyIncome,
        NTILE(4) OVER (
            PARTITION BY Department
            ORDER BY MonthlyIncome
        ) AS salary_quartile
    FROM office.employees
)
SELECT
    Department,
    EmployeeNumber,
    JobRole,
    MonthlyIncome,
    salary_quartile,
    CASE
        WHEN salary_quartile = 1 THEN 'Bottom 25%'
        WHEN salary_quartile = 2 THEN 'Lower Mid'
        WHEN salary_quartile = 3 THEN 'Upper Mid'
        ELSE 'Top 25%'
    END AS salary_band
FROM salary_bands;  
