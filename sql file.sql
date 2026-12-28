-- creating table for customers

drop table if exists customers
create table customers(
customer_id	varchar(50) primary key ,
signup_date	date,
city varchar(50),
states varchar(50),
customer_segment varchar(50)

);
select * from customers

-- creating table of order items

drop table if exists order_items
create table order_items(
order_id varchar(50),
product_id varchar (50),
seller_id varchar (50),
quantity int,
unit_price decimal(10,2)
);
select * from order_items

-- creating table of orders


drop table if exists orders
create table orders(
order_id varchar(50),
customer_id varchar(50),
order_date date,
order_status varchar(50),
payment_method varchar(50),
total_amount decimal(10,2),
discount_amount decimal(10,2));

select * from orders

-- creating table of products

CREATE TABLE products (
    product_id VARCHAR(20) PRIMARY KEY,
    category VARCHAR(100),
    subcategory VARCHAR(100),
    brand VARCHAR(100),
    cost_price NUMERIC(12, 2),
    list_price NUMERIC(12, 2)
);

-- creating table of refunds

CREATE TABLE refunds (
    refund_id VARCHAR(20) PRIMARY KEY,
    return_id VARCHAR(20),
    refund_amount NUMERIC(12, 2),
    refund_date DATE,
    refund_method VARCHAR(50)
);
-- creating table of returns

CREATE TABLE returns (
    return_id VARCHAR(20) PRIMARY KEY,
    order_id VARCHAR(20),
    product_id VARCHAR(20),
    return_date DATE,
    return_reason VARCHAR(100),
    return_status VARCHAR(50)
);
-- creating table of sellers

CREATE TABLE sellers (
    seller_id VARCHAR(20) PRIMARY KEY,
    seller_city VARCHAR(100),
    seller_rating NUMERIC(3, 1),
    join_date DATE
);

 -- checking sample data 
 
select * from customers limit 10
select * from customers order by customer_id desc limit 10

select * from order_items limit 10
select * from order_items order by  order_id desc limit 10
select * from orders limit 10
select * from products limit 10
select * from refunds limit 10
select * from returns limit 10
select * from sellers limit 10

-- checking raw data 

select count(*) from customers
select count(*) from order_items
select count(*) from orders
select count(*) from products 
select count(*) from refunds
select count(*) from returns
select count(*) from sellers

-- handling with null value in customers table
select count(*) total_rows ,
count(customer_segment) as non_null_value,
count(*) - count(customer_segment) as null_values 
from customers 
-- there are 72 null values in customer_segment of table(customers)
-- grouping all plans 
select customer_segment ,count(*) as customer_count ,round(count(*)*100/sum(count(*)) over (),2) as percentage from customers
group by customer_segment

order by customer_count desc

-- checking if the null value is related to any other column
select* from customers
limit 20
select * from orders
limit 20

-- total and average spending of customers 

select c.customer_id,c.customer_segment,
count(o.order_id)as total_number_of_orders,
round(sum(o.total_amount),2) as total_order_amount,
round(avg(o.total_amount),2) as avg_order_amount from customers c 
left join
orders o
on c.customer_id=o.customer_id
where customer_segment is null 
group by c.customer_id,c.customer_segment
order by total_order_amount desc

-- customer_segment  , total_order,sum and avg of their orders 
select c.customer_segment, count (distinct c.customer_id) as customerss,
count(o.order_id)as total_number_of_orders,
round(sum(o.total_amount),2) as total_order_amount,
round(avg(o.total_amount),2) as avg_order_amount from customers c 
left join
orders o
on c.customer_id=o.customer_id

group by c.customer_segment
order by avg_order_amount desc

-- so basically after analysing above we simply cant determine by avg order value 
-- because all of three are very close to avg of null values 

-- so now trying to see frequency of premium customers rather than cost of each individual order

select c.customer_segment ,
count(o.order_id)as total_number_of_orders,
count(distinct (c.customer_id)) as customers,
round(count(o.order_id)::numeric /(count(distinct (c.customer_id))),2) as number_of_orders
--here ::numeric prevents SQL division turning results into 0 
from customers c
left join orders o
on c.customer_id = o.customer_id
group by c.customer_segment
order by total_number_of_orders desc 

-- not able to find any relation between null values and customer_segment so
-- replacing null values with unknown 
update customers
set customer_segment='unknown'
where customer_segment is null;

--checking if there is any dublicate value in customer_id
select customer_id from customers
group by customer_id
having count(*)>1 --no dublicate id was found 
--checking other tables 
--checked all the files on excel there is no other null or unknow values in tables 
--checking dublicates in order_id , customer_id etc
select order_id ,count(*) as dublicate_count from orders
group by order_id
having count(*) >1 --no dublicate in ordeer_id

--“Are there any orders associated with a customer that does not exist in the customers table?”
select distinct c.customer_id from orders o
left join customers c
on o.customer_id=c.customer_id 
where c.customer_id is null

--checking order and product relatioship
select distinct o.product_id from order_items o
left join products p
on o.product_id=p.product_id
where p.product_id is null --relationship clean hai

--checking order and order_items
select distinct o.order_id from orders o
left join order_items oi
on o.order_id=oi.order_id
where oi.order_id is null --relationship clean hai

-- Analysing 
-- how many orders ,customers, total order amount , avg order amount
 select count (distinct (order_id) ) as total_amount , --32000
count (distinct (customer_id) )as total_customers , --8110
sum (total_amount) as total_order_amount , --178762939
round (avg (total_amount ),2) as avg_order_amount from orders --5586

-- order status breakdown 
select order_status ,count(*) as total_orders,round(count(*)*100/sum(count(*)) over() ,2)as percentage 
-- cancelled 3.47 and delivered 96.53
from orders 
group by order_status

-- cancelled orders value 
select order_status, count(*) as total_orders,
round(sum(total_amount),2 )as total_order_value,
round(avg(total_amount),2) as avg_order_value
from orders 
group by order_status

-- returns and refund risk analysis  
select * from returns 
limit 10
-- return reason 
select return_reason,
count(*) as total_return,round(count(*)*100/sum(count(*)) over (),2) as percentage from returns
group by return_reason
order by total_return desc
-- so we can clearly see that two major reason of returns are size/fit and changed of mind
-- have to talk to product house for size related issue 
-- changed of mind can be because of price 

select * from refunds limit 10
select * from returns limit 10

-- Which product categories are responsible for Size/Fit returns?

select p.category, 
count(*) total_return,round(count(*)*100/sum(count(*)) over(),2) as percentage
from products p
join returns r
on p.product_id = r.product_id
where r.return_reason='Size/Fit issue'
group by p.category
order by total_return desc --56.40 is from fashion 

-- which category of Fashion category have more returns ?

select p.subcategory, 
count(*) total_return,round(count(*)*100/sum(count(*)) over(),2) as percentage
from products p
join returns r
on p.product_id = r.product_id
where p.category='Fashion' and r.return_reason='Size/Fit issue'
group by p.subcategory
order by total_return desc -- so 32.36 % - 24.04 % - 23.15 % are from footwear, men clothing respectively,women clothing.

-- return rate 
-- Footwear has the highest observed Size/Fit
--return rate among Fashion subcategories at 5.69%,
--with 144 Size/Fit return records across 2,531 units sold.

SELECT
p.subcategory,
SUM(oi.quantity) AS units_sold,
COUNT(r.return_id) AS size_fit_returns,
ROUND(COUNT(r.return_id) * 100.0 / SUM(oi.quantity),2) AS size_fit_return_rate
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
LEFT JOIN returns r
ON oi.order_id = r.order_id
AND oi.product_id = r.product_id
AND r.return_reason = 'Size/Fit issue'
WHERE p.category = 'Fashion'
GROUP BY p.subcategory
ORDER BY size_fit_return_rate DESC;

 -- which brand have more returns 
 
select p.brand ,count(*) as total_return ,
round(count(*)*100/sum(count(*))over(),2 ) as percentage
from products p
join returns r
on p.product_id=r.product_id
WHERE p.category = 'Fashion'
  AND p.subcategory = 'Footwear'
  AND r.return_reason = 'Size/Fit issue'
  group by p.brand
 order by total_return desc -- UrbanPeak is leading with 38 total returns with percentage of 26.39

-- brand return rate 
select p.brand ,SUM(oi.quantity) AS units_sold,
COUNT(r.return_id) AS size_fit_returns,
ROUND(COUNT(r.return_id) * 100.0 / SUM(oi.quantity),2) AS size_fit_return_rate
FROM order_items oi
JOIN products p
ON oi.product_id = p.product_id
LEFT JOIN returns r
ON oi.order_id = r.order_id
AND oi.product_id = r.product_id
AND r.return_reason = 'Size/Fit issue'
WHERE p.category = 'Fashion'  AND p.subcategory = 'Footwear'
GROUP BY p.brand
ORDER BY size_fit_return_rate DESC;

-- Earlier, UrbanPeak looked like the main issue because it generated 38 returns—26.39% of all Footwear Size/Fit returns.
-- But after controlling for units sold:
-- Orbito has the highest observed rate: 8.40%.
-- -- However, I wouldn't immediately call Orbito the “worst brand.” Its volume is only 119 units.
-- Nexa is even more important to treat cautiously: 4 returns out of only 49 units creates an 8.16% rate.
-- -- UrbanPeak is interesting for a different reason: 577 units sold + 38 Size/Fit returns + 6.59% rate.
-- It combines relatively high volume with a relatively high observed rate.


-- product-level drill-down within Footwear 
-- and use a minimum sales threshold so low-volume products don't distort the rates.

select p.brand ,p.product_id ,sum(oi.quantity) as quantity_sold ,
count(r.return_id) as total_returns,
round(count(r.return_id)*100.0 /sum(oi.quantity),2) as size_fit_return_rate
from products p
join order_items oi on p.product_id=oi.product_id
left join returns r
on oi.order_id=r.order_id
and oi.product_id=r.product_id
AND r.return_reason = 'Size/Fit issue'
where p.category ='Fashion'
and p.subcategory ='Footwear'
group by p.brand ,p.product_id
HAVING SUM(oi.quantity) >= 20
order by size_fit_return_rate DESC;

-- Product-level analysis identified several Footwear products with elevated Size/Fit return rates.
-- P01444 recorded the highest observed rate at 13.04% among products with at least 20 units sold.
-- Higher-volume products such as P01746 (11.27%, 71 units), P01332 (7.58%, 132 units), 
-- and P01030 (5.86%, 273 units) were also identified for further investigation.

-- Seller Analysi
select s.seller_id,count(r.return_id) as total_return ,sum(oi.quantity) total_quantity,
round(count(r.return_id)*100.0/sum(oi.quantity),2) as size_fit_return_rate
from order_items oi
join sellers s
on oi.seller_id=s.seller_id
JOIN products p
    ON oi.product_id = p.product_id
left join returns r
on oi.order_id=r.order_id
and oi.product_id=r.product_id
and r.return_reason = 'Size/Fit issue'
where p.category='Fashion'
and p.subcategory='Footwear'
group by s.seller_id 
having sum(oi.quantity)>=20
order by size_fit_return_rate DESC;

-- Seller-level analysis showed that the highest observed Size/Fit return rates were concentrated among several lower-volume sellers.
-- S0011 showed a comparatively high 11.27% rate across 71 units, 
-- while higher-volume sellers S0110 and S0022 recorded 7.58% and 5.86%,respectively. 
-- These results suggest that both return rate and
-- sales volume should be considered when identifying sellers for further investigation.


-- Refund Analysis 

-- “How much money is being refunded, and what is driving that financial impact?
select count(return_id) as total_return, 
sum(refund_amount) as total_amount_refund,
round(avg(refund_amount),2) as avg_return 
from refunds --total_return = 3200, total_amount = 13358662.15 , abg_return = 4174.58

-- refund status 
select return_status,count(*) as total_returns from returns
group by return_status
-- What happened to the 328 returns that don't have a refund? 
-- 227 are rejected so 227+101 = 328 Of 3,528 return requests, 
-- 3,200 (90.70%) were approved, 227 (6.43%) 
-- rejected, and 101 (2.86%) remained pending. The 3,200
-- approved returns align with the 3,200 refund records,
-- representing approximately ₹1.34 crore in total refunds with an average refund amount of ₹4,174.58.

-- how customers received their refunds
select count(refund_id) as number_of_refunds ,
refund_method,
sum(refund_amount) as total_amount,
round(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(),2) as percentage
from refunds 
group by refund_method
order by total_amount desc 
-- Original payment is the dominant refund method,
-- accounting for 2,311 of 3,200 refunds (72.22%)
-- and approximately ₹96.86 lakh in refunded value

select r.return_reason,
count(rf.refund_id)as number_of_refund,
sum(rf.refund_amount) as total_refund_amount,
round(avg(rf.refund_amount),2)as avg_refund_amount from returns r 
join refunds rf
on r.return_id=rf.return_id
group by r.return_reason
order by number_of_refund desc
-- Changed Mind generated the highest total refunded value at ₹25.84 lakh, 
-- while Size/Fit generated the largest number of approved refunds (722).
-- Wrong Item had the highest average refund value at ₹4,898.48, indicating that refund frequency and
-- financial severity differ across return reasons.

select p.category,
count(rf.refund_id)as number_of_refund,
sum(rf.refund_amount) as total_refund_amount,
round(avg(rf.refund_amount),2)as avg_refund_amount from returns r 
join refunds rf
on r.return_id=rf.return_id
join products p
on r.product_id=p.product_id 
group by p.category
order by number_of_refund desc
-- Fashion generated the highest number of refunds (844), while Electronics created the greatest financial impact,
-- accounting for approximately ₹69.6 lakh—or 52% of total refunded value—because of its substantially higher average refund amount


-- Which Electronics subcategories are driving the ₹69.6 lakh refund amount?

select p.subcategory,
count(rf.refund_id)as number_of_refund,
sum(rf.refund_amount) as total_refund_amount,
round(avg(rf.refund_amount),2)as avg_refund_amount from returns r 
join refunds rf
on r.return_id=rf.return_id
join products p
on r.product_id=p.product_id
where p.category='Electronics'
group by p.subcategory
order by number_of_refund desc
-- Electronics accounted for approximately 52% of total refunded value.
-- Within Electronics, Mobiles generated the highest refund amount at ₹21.49 lakh,
-- while Smart Devices had the highest average refund value at ₹14,129.45.
-- Together, these two subcategories represented approximately 60% of Electronics refund value.
SELECT
(SELECT ROUND(SUM(total_amount), 2)
FROM orders
WHERE order_status = 'Delivered') AS total_delivered_amount,
(SELECT ROUND(SUM(refund_amount), 2)
FROM refunds) AS total_refund_amount,
(SELECT ROUND(SUM(total_amount), 2)
FROM orders
WHERE order_status = 'Delivered')-(SELECT ROUND(SUM(refund_amount), 2)
FROM refunds) AS net_value_after_refund,
ROUND((SELECT SUM(refund_amount) FROM refunds) * 100.0 /(SELECT SUM(total_amount)
FROM orders
WHERE order_status = 'Delivered'),2) AS refund_impact_percentage;
-- Refunds accounted for 7.47% of delivered order value, reducing ₹17.88 crore in delivered order value to ₹16.54 crore after refunds.
-- Electronics was the largest contributor to refund value,
-- while Fashion generated the highest refund volume.


-- seller analysis 
-- : Which sellers generate the most returns?
select s.seller_id , count(distinct r.return_id) as total_returns 
from returns r
join order_items oi
on r.order_id=oi.order_id 
join sellers s
on s.seller_id=oi.seller_id
and oi.product_id=r.product_id
group by s.seller_id
order by total_returns  desc 
-- Seller Return Rate = Returns ÷ Units Sold × 100
select oi.seller_id,
count(distinct r.return_id) as total_return ,
sum (oi.quantity) as total_quantity_sold,
round(count(r.return_id)*100/sum(oi.quantity),2) as seller_return_rate
from order_items oi 
left join returns r
on oi.order_id=r.order_id
AND oi.product_id = r.product_id
GROUP BY oi.seller_id

HAVING SUM(oi.quantity) >= 100

ORDER BY seller_return_rate DESC;
-- SELECT
--     oi.seller_id,
--     SUM(oi.quantity) AS units_sold,
--     COUNT(DISTINCT r.return_id) AS total_returns,
--     ROUND(
--         COUNT(DISTINCT r.return_id) * 100.0 / SUM(oi.quantity),
--         2
--     ) AS return_rate
-- FROM order_items oi
-- LEFT JOIN returns r
--     ON oi.order_id = r.order_id
--     AND oi.product_id = r.product_id
-- GROUP BY oi.seller_id
-- HAVING SUM(oi.quantity) >= 100
-- ORDER BY return_rate DESC;

-- SELECT seller_id, COUNT(*)
-- FROM sellers
-- GROUP BY seller_id
-- HAVING COUNT(*) > 1;

-- SELECT
--     COUNT(*) AS matched_rows,
--     COUNT(DISTINCT r.return_id) AS unique_returns
-- FROM order_items oi
-- JOIN returns r
--     ON oi.order_id = r.order_id
--     AND oi.product_id = r.product_id
-- WHERE oi.seller_id = 'S0036';


-- which sellers create the highest refund financial impact.
select oi.seller_id,count(distinct r.return_id) as total_returns,
sum(rf.refund_amount) as total_refund_amount,
ROUND(AVG(rf.refund_amount), 2) AS avg_refund_amount
from order_items oi
join returns r 
on oi.order_id=r.order_id
AND oi.product_id = r.product_id
join refunds rf
on r.return_id=rf.return_id

group by oi.seller_id 
order by total_refund_amount desc--Seller risk has two dimensions: frequency and financial severity.
--S0257 generates a high volume of refunds but relatively low average refund value, while sellers such as 
--S0028 generate fewer refunds but much greater financial impact per case.
--S0386 presents substantial overall financial exposure, with ₹4.23 lakh in total refunds across 56 cases.


--Next: Customer Behaviour Analysis
--Which customers place the most orders and spend the most?'
select c.customer_id ,
count(c.customer_id) as total_orders ,
sum(o.total_amount) as total_amount,
round(avg(o.total_amount),2) as avg_amount
from customers c 
join orders o 
on c.customer_id=o.customer_id
where o.order_status='Delivered'
group by c.customer_id
order by total_amount desc --C05893 was the highest-value customer,
--generating ₹2.14 lakh from 29 delivered orders. Customer frequency did not always translate into higher spend; 
--for example, C00810 placed 32 orders but generated ₹1.50 lakh,
--while C03405 generated ₹1.79 lakh from only 19 orders due to a higher average order value.

--Which customer segments generate the most order value?
select c.customer_segment,
count(c.customer_id) as total_orders ,
sum(o.total_amount) as total_amount,
round(avg(o.total_amount),2) as avg_amount
from customers c 
join orders o 
on c.customer_id=o.customer_id
where o.order_status='Delivered'
group by c.customer_segment
order by total_amount desc--Consumer customers generated the highest total order value (₹10.18 crore),
--driven primarily by their larger order volume. Average order values were relatively similar across segments,
--suggesting that the Consumer segment's dominance comes more from volume than substantially higher spending per order.

--Business Question
-- How many customers are repeat customers, and how frequently do they purchase?
with customer_count as (select c.customer_id,
count(o.order_id) as total_orders 
from customers c 
join orders o 
on c.customer_id=o.customer_id
group by c.customer_id)

select customer_id,total_orders,CASE
    WHEN total_orders = 1 THEN 'One-time'
    ELSE 'Repeat'
END as customer_type
from customer_count
order by total_orders desc 

-- how many customers are repeated or one time 

WITH customer_count AS (
SELECT
c.customer_id,
COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.customer_id
)
SELECT
CASE
WHEN total_orders = 1 THEN 'One-time'
ELSE 'Repeat'
END AS customer_type,
COUNT(*) AS total_customers
FROM customer_count
GROUP BY
CASE
WHEN total_orders = 1 THEN 'One-time'
ELSE 'Repeat'
END
ORDER BY total_customers DESC;--86.76% of customers with delivered orders were repeat customers,
--while only 13.24% purchased once,
--indicating a high level of repeat purchasing in the dataset.

-- Business Question
-- How do delivered orders and order value change month by month?
select
 date_trunc('month',order_date) as month ,
count(order_id)as number_of_orders,
round(sum(total_amount),2) as total_value 
from orders
WHERE order_status = 'Delivered'
group by date_trunc('month',order_date)
order by month --Delivered order activity increased substantially during Oct–Dec 2025, peaking in December at 3,360 orders and 
--₹2.01 crore in order value. This was followed by a sharp decline in Jan–Feb 2026, 
--with February recording the lowest activity at 1,992 orders and ₹1.17 crore.
--Order activity subsequently showed signs of recovery in March 2026.

--How many returns occurred each month?
SELECT
    DATE_TRUNC('month', return_date) AS month,
    COUNT(return_id) AS total_returns
FROM returns
GROUP BY DATE_TRUNC('month', return_date)
ORDER BY month;

-- How much refund amount was issued each month
SELECT
    DATE_TRUNC('month', refund_date) AS month,
    COUNT(refund_id) AS total_returns,round(sum(refund_amount),2) as total_value
FROM refunds
GROUP BY DATE_TRUNC('month', refund_date)
ORDER BY month;--Refund activity increased during late 2025. November recorded the highest refund volume with 363 refunds, 
--while December generated the highest financial impact at ₹15.12 lakh. 
--This demonstrates that refund frequency and refund value do not necessarily move together.


select * from sellers 
limit 10
select * from customers limit 10
select * from customers order by customer_id desc limit 10

select * from order_items limit 10
select * from order_items order by  order_id desc limit 10
select * from orders limit 10
select * from products limit 10
select * from refunds limit 10
select * from returns limit 10
select * from sellers limit 10







