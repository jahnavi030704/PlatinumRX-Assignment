-- Section A: Hotel Management System Queries

-- 1. For every user, get the user_id and last booked room_no
SELECT user_id, room_no
FROM bookings
WHERE (user_id, booking_date) IN (
    SELECT user_id, MAX(booking_date)
    FROM bookings
    GROUP BY user_id
);

-- 2. Get booking_id and total billing amount of every booking created in November, 2021
SELECT bc.booking_id, SUM(bc.item_quantity * i.item_rate) AS total_billing_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE bc.bill_date BETWEEN '2021-11-01' AND '2021-11-30'
GROUP BY bc.booking_id;

-- 3. Get bill_id and bill amount of all the bills raised in October, 2021 having bill amount > 1000
SELECT bill_id, SUM(item_quantity * item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE bc.bill_date BETWEEN '2021-10-01' AND '2021-10-31'
GROUP BY bill_id
HAVING SUM(item_quantity * item_rate) > 1000;

-- 4. Determine the most ordered and least ordered item of each month of year 2021
WITH MonthlyItemCounts AS (
    SELECT 
        EXTRACT(MONTH FROM bill_date) AS month_val,
        item_id,
        SUM(item_quantity) AS total_qty
    FROM booking_commercials
    WHERE EXTRACT(YEAR FROM bill_date) = 2021
    GROUP BY 1, 2
),
RankedItems AS (
    SELECT 
        month_val,
        item_id,
        RANK() OVER(PARTITION BY month_val ORDER BY total_qty DESC) as rank_desc,
        RANK() OVER(PARTITION BY month_val ORDER BY total_qty ASC) as rank_asc
    FROM MonthlyItemCounts
)
SELECT month_val, item_id, 
       CASE WHEN rank_desc = 1 THEN 'Most Ordered' ELSE 'Least Ordered' END AS status
FROM RankedItems
WHERE rank_desc = 1 OR rank_asc = 1;

-- 5. Find the customers with the second highest bill value of each month of year 2021
WITH MonthlyBills AS (
    SELECT 
        EXTRACT(MONTH FROM bc.bill_date) AS month_val,
        b.user_id,
        SUM(bc.item_quantity * i.item_rate) AS total_bill
    FROM booking_commercials bc
    JOIN bookings b ON bc.booking_id = b.booking_id
    JOIN items i ON bc.item_id = i.item_id
    WHERE EXTRACT(YEAR FROM bc.bill_date) = 2021
    GROUP BY 1, 2
),
RankedBills AS (
    SELECT *,
           DENSE_RANK() OVER(PARTITION BY month_val ORDER BY total_bill DESC) as rnk
    FROM MonthlyBills
)
SELECT month_val, user_id, total_bill
FROM RankedBills
WHERE rnk = 2;