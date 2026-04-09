-- Section B: Clinic Management System Queries

-- 1. Find the revenue we got from each sales channel in a given year (e.g., 2021)
SELECT sales_channel, SUM(amount) AS total_revenue
FROM clinic_sales
WHERE EXTRACT(YEAR FROM datetime) = 2021
GROUP BY sales_channel;

-- 2. Find top 10 the most valuable customers for a given year (e.g., 2021)
SELECT uid, SUM(amount) AS total_spent
FROM clinic_sales
WHERE EXTRACT(YEAR FROM datetime) = 2021
GROUP BY uid
ORDER BY total_spent DESC
LIMIT 10;

-- 3. Find month wise revenue, expense, profit, status (profitable / not-profitable) for a given year
SELECT 
    COALESCE(s.mth, e.mth) AS month_val,
    COALESCE(s.rev, 0) AS revenue,
    COALESCE(e.exp, 0) AS expense,
    (COALESCE(s.rev, 0) - COALESCE(e.exp, 0)) AS profit,
    CASE WHEN (COALESCE(s.rev, 0) - COALESCE(e.exp, 0)) > 0 THEN 'Profitable' ELSE 'Not-Profitable' END AS status
FROM 
    (SELECT EXTRACT(MONTH FROM datetime) AS mth, SUM(amount) AS rev FROM clinic_sales WHERE EXTRACT(YEAR FROM datetime) = 2021 GROUP BY 1) s
FULL OUTER JOIN 
    (SELECT EXTRACT(MONTH FROM datetime) AS mth, SUM(amount) AS exp FROM expenses WHERE EXTRACT(YEAR FROM datetime) = 2021 GROUP BY 1) e
ON s.mth = e.mth;