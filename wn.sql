drop table walmart_sales;
CREATE TABLE walmart_sales (
    invoice_id VARCHAR(50) PRIMARY KEY,
    branch VARCHAR(10),
    city VARCHAR(50),
    category VARCHAR(50),
    unit_price DECIMAL(10, 2),
    quantity INTEGER,
    date DATE,
    time TIME,
    payment_method VARCHAR(50),
    rating DECIMAL(4, 2), 
    profit_margin DECIMAL(10, 4),
    total DECIMAL(10, 2)
);

select * from walmart_sales;

select count(*) from walmart_sales;

select payment_method,
count(*)
from walmart_sales
group by(payment_method);

select 
count( distinct Branch)
from walmart_sales;

-- Q1
-- Find different payment method and number of transactions, number of qty sold

select payment_method,
count(*) as number_of_transaction,
sum(quantity) as number_of_qty_sold
from walmart_sales
group by(payment_method);


select * from walmart_sales;

-- Q2
-- Identify the highest rated category in each branch displaying the branch, category avg rating

with rankings as 
(select 
category,
branch,
avg(rating) as average_rating,
rank() over(partition by branch order by avg(rating)desc)as rank
from walmart_sales
group by 1,2
)
select 
branch,
category,
average_rating
from rankings
where rank= 1;	

--or

select *
from
(select 
category,
branch,
avg(rating) as average_rating,
rank() over(partition by branch order by avg(rating)desc)as rank
from walmart_sales
group by 1,2
)
where rank= 1;

select * from walmart_sales;

-- Q3
-- Identify the bussiest day for each branch based on number of transactions
select * from
(select
branch,
to_char(date, 'Day') as day_name,
count(*) as no_of_transactions,
rank() over(partition by branch order by count(*)desc) as rank
from walmart_sales
group by 1,2)
where rank=1;

-- Q4
-- Calculate the total quantity of items sold per payment method. List payment_method and total_quantity.

select * from walmart_sales;

select payment_method,
sum(quantity) as number_of_qty_sold
from walmart_sales
group by(payment_method);

-- Q5
--  What are the average, minimum, and maximum ratings for each category in each city?

select * from walmart_sales;

select 
city,
category,
avg(rating),
min(rating),
max(rating)
from walmart_sales
group by 1,2;


-- Q6
-- Calculate Total Profit by Category by considering total_profit 
-- Question: What is the total profit for each category, ranked from highest to lowest?

select * from walmart_sales;

select
category,
sum(unit_price * quantity * profit_margin) as total_profit
from walmart_sales
group by 1
order by 2 desc;


-- Q7
-- Determine the most common payment method for each branch display branch and the preferred_payment_method

With cte
As
(
select
branch,
payment_method,
count(*) as total_trans,
rank() over(partition by branch order by count(*) desc) as rank
from walmart_sales
group by 1,2
)
select * 
from cte
where rank=1;

-- Q8
-- Categorize sale into 3 group Morning, afternoon, evening, find out which of the shift and number of invoices

select * from walmart_sales;

select
branch,
case 
when 
extract (hour from (time)) < 12 then 'Morning'
when 
extract (hour from (time)) between 12 and 17 then 'Afternoon'
Else
'Evening'
End day_time,
count(*)
from walmart_sales
group by 1,2
order by 1,3 desc;

-- Q9
--  Which branches experienced the largest decrease in revenue compared to the previous year?

WITH YearlyRevenue AS (
    SELECT 	
        branch,
        EXTRACT(YEAR FROM date) AS sale_year,
        SUM(total) AS revenue  -- This is the name defined here
    FROM walmart_sales
    WHERE EXTRACT(YEAR FROM date) IN (2022, 2023)
    GROUP BY 1, 2
),
RevenueComp AS (
    SELECT
        branch,
        -- Use 'revenue' instead of 'total_revenue'
        SUM(CASE WHEN sale_year = 2022 THEN revenue ELSE 0 END) AS rev_2022,
        SUM(CASE WHEN sale_year = 2023 THEN revenue ELSE 0 END) AS rev_2023
    FROM YearlyRevenue
    GROUP BY branch
)
SELECT 
    branch,
    rev_2022,
    rev_2023,
    (rev_2022 - rev_2023) AS revenue_decrease
FROM RevenueComp
WHERE rev_2023 < rev_2022
ORDER BY revenue_decrease DESC;








