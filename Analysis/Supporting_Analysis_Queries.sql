-- 2.	Analyze the Product Catalog:
-- a.	Identify the Top-3 selling categories (categories with the largest number of products sold).

SELECT category, total_units_sold from (
                         SELECT p.category, dense_rank() over (order by count(*) desc) rnk,
                                sum(oi.quantity) total_units_sold
                         FROM order_items oi
                                  join products p on oi.product_id = p.product_id
                         group by p.category ) ranked_category
where rnk <=3;
--------------------------------------------
-- b.	Identify the 3rd top selling subcategory. (With and without using window function)
-- i)	Using window function:

SELECT sub_category, 
       quantity total_unit_sold 
from (
               SELECT p.sub_category, 
                      dense_rank() over (order by count(*) desc) rnk, 
                      sum(oi.quantity) quantity
               FROM order_items oi
                        join products p on oi.product_id = p.product_id
               group by p.sub_category ) ranked_category
where rnk =3;
--------------------
-- ii)	without using window function

with SUB_CATEGORY_COUNT as (
    SELECT p.sub_category, count(*) rnk, sum(oi.quantity) total_unit_sold
    FROM order_items oi
             join products p on oi.product_id = p.product_id
    group by p.sub_category
    order by count(*) desc),
     THIRD_TOP as (
         SELECT min(rnk) min_rnk from (
                                          SELECT distinct rnk
                                          from sub_category_count
                                          order by rnk desc limit 3) a
     )
SELECT sub_category, total_unit_sold
from SUB_CATEGORY_COUNT
         join third_top on rnk = min_rnk;
--------------------------------------------
-- c.	Identify the Top-5 best selling brands ("best selling" refers to the brands with the largest number of products sold).

SELECT brand, total_unit_sold from (
           SELECT p.brand, 
                  dense_rank() over (order by count(*) desc) rnk, 
                  sum(quantity) total_unit_sold
           FROM order_items oi
                    join products p on oi.product_id = p.product_id
           group by p.brand ) ranked_category
where rnk <=5;
--------------------------------------------
-- d.	Identify products with low stock levels i.e. stock_quantity <10.

SELECT * from products
         where stock_quantity <10
--------------------------------------------
-- e.	Identify the mean pricing in various categories, subcategories, and brands respectively. For this part, you need to output three tables, one each for categories, subcategories, and brands.


SELECT category, avg(price) as mean from products group by category order by 2 desc
SELECT sub_category, avg(price) as mean from products group by sub_category order by 2 desc
SELECT brand, avg(price) as mean from products group by brand order by 2 desc
-------------------------------------------------------------------------------------------------

-- 3.	 Explore the Relation Quality scores and sales performance.
-- a.	Quality scores and sales performance.
-- i.	Identify the number of units sold for each quality score.

SELECT qr.quality_score, sum(oit.quantity) number_of_units_sold
from order_items oit
    join quality_ratings qr on oit.product_id = qr.product_id
group by qr.quality_score
------------------
-- ii.	For highest quality score, which is the highest-selling product category? 

SELECT
    pr.category,
    SUM(oi.quantity) AS number_of_units_sold
FROM quality_ratings qr
         JOIN products pr
              ON pr.product_id = qr.product_id
         JOIN order_items oi
              ON oi.product_id = pr.product_id
WHERE qr.quality_score = (
    SELECT MAX(quality_score)
    FROM quality_ratings
)
GROUP BY pr.category
ORDER BY number_of_units_sold DESC
LIMIT 1;
--------------------------------------------
-- b.	Quality scores and customer ratings.
-- i.	Find out the average ratings for different quality scores (you need to categorize products by their quality scores and calculate the average rating for each quality score category).

SELECT distinct pr.category,
                qr.quality_score,
                avg(r.rating) over (partition by pr.category, qr.quality_score) avg_rating_category
FROM quality_ratings qr
         JOIN products pr ON pr.product_id = qr.product_id
         JOIN reviews r ON pr.product_id = r.product_id
order by 1;
--------------------------------------------
-- c.	Find the orders where the product is rated above the average product quality score.

with product_quality_score_across_category as (SELECT pr.product_id, pr.category,
                                              avg(qr.quality_score) over (partition by pr.category) avg_quality_score
                                               FROM quality_ratings qr
                                               JOIN products pr ON pr.product_id = qr.product_id)
SELECT oit.order_id, pr.product_name, r.rating, qr.avg_quality_score
from order_items oit
         join reviews r on oit.product_id = r.product_id
         join products pr on oit.product_id = pr.product_id
         join product_quality_score_across_category qr on pr.product_id = qr.product_id
where r.rating > qr.avg_quality_score;
--------------------------------------------
-- d.	Quality scores and supplier performance
-- i.	Explore how the supplier lead time affects the product quality scores and the product stock quantity.

SELECT lead_time,
       ROUND(AVG(avg_quality_score), 2) AS avg_quality,
       ROUND(AVG(avg_stock_quantity), 2) AS avg_stock
from (SELECT s.lead_time,
             avg(qr.quality_score) over (partition by s.lead_time)  avg_quality_score,
             avg(pr.stock_quantity) over (partition by s.lead_time) avg_stock_quantity
      from products pr
               join suppliers s on pr.supplier_id = s.supplier_id
               join quality_ratings qr on pr.product_id = qr.product_id
      order by s.lead_time)
GROUP BY lead_time
ORDER BY lead_time;
----------------------
WITH supplier_performance AS (SELECT  s.lead_time,
                                      avg(qr.quality_score) over (partition by s.lead_time)  avg_quality_score,
                                      avg(pr.stock_quantity) over (partition by s.lead_time) avg_stock_quantity
                               from products pr
                                        join suppliers s on pr.supplier_id = s.supplier_id
                                        join quality_ratings qr on pr.product_id = qr.product_id
                               order by s.lead_time)
SELECT
    CASE
        WHEN lead_time < 10 THEN 'Short Lead Time'
        WHEN lead_time BETWEEN 10 AND 13 THEN 'Medium Lead Time'
        ELSE 'Long Lead Time'
        END AS lead_time_category,
    ROUND(AVG(avg_quality_score), 2) AS avg_quality,
    ROUND(AVG(avg_stock_quantity), 2) AS avg_stock
FROM supplier_performance
GROUP BY lead_time_category
order by 1 desc;
-------------------------------------------------------------------------------------------------------------
-- 4.	Identify Geographic Regions with High Sales and Potential for Expansion: 
-- a. & b.	What is the sales volume by state?

select c.state, 
       ROUND(SUM(order_total), 2) order_volume, 
       COUNT(c.customer_id) customer_count
from orders o
         join customers c on o.customer_id = c.customer_id
group by 1
order by 2
-------------------------------------------------------------------------------------------------------------
-- 5.	Discover Trends & Patterns in Purchases:
-- a.	Peak sales periods: Months with the highest sales.
select TO_CHAR(order_date, 'Month'),
       count(*) total_orders,
       sum(order_total) sale_volume
from orders
group by 1
order by 3 desc;
--------------------------------------------
-- b.	Popular product combinations: 

SELECT
    p.product_name AS product_1,
    p2.product_name AS product_2,
    COUNT(*) AS times_ordered_together
FROM order_items oi1
         JOIN order_items oi2
              ON oi1.order_id = oi2.order_id
                  AND oi1.product_id < oi2.product_id
    join products p on oi1.product_id = p.product_id
    join products p2 on oi2.product_id = p2.product_id
GROUP BY
    p.product_id,
    p2.product_id
ORDER BY
    times_ordered_together DESC;
--------------------------------------------
-- c.	Customer purchasing patterns:

SELECT
    customer_id,
    COUNT(*) AS number_of_orders,
    MIN(order_total) AS min_value,
    MAX(order_total) AS max_value,
    ROUND(AVG(order_total),2) AS average_order_value,
    SUM(order_total) AS total_order
FROM orders
GROUP BY customer_id
ORDER BY total_order DESC;
-------------------
SELECT
    shipping_method,
    COUNT(*) AS total_orders,
    ROUND(AVG(order_total), 2) AS avg_order_value,
    ROUND(AVG(shipping_cost), 2) AS avg_shipping_cost
FROM orders
GROUP BY shipping_method;
-----------------------------------------------------------------------------------------------------------
-- 6.	(Bonus Question - Ungraded) 
-- Write a query to find the most commonly used words in the review table for a particular product.
SELECT
    word,
    COUNT(*) AS word_frequency
FROM (
         SELECT
             LOWER(TRIM(regexp_replace(word, '[^a-zA-Z]', '', 'g'))) AS word
         FROM reviews r,
              LATERAL unnest(string_to_array(r.review_text, ' ')) AS word
         WHERE r.product_id = :product_id
     ) t
WHERE word NOT IN (
                   'a','be','the','and','is','it','to','of','for','in','on','with','this','that','was','are','as'
    )
GROUP BY word
ORDER BY word_frequency DESC
LIMIT 20;
-----------------------------------------------------------------------------------------------------------