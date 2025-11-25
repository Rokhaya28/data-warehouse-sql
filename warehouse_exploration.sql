-- Analyze how a sales evolves over time
SELECT
year(order_date) as order_year,
SUM(sales_amount) as total_sales
FROM data_warehouse.`gold.fact_sales`
WHERE order_date
GROUP BY year(order_date)
ORDER BY year(order_date);
#total sales by year, lowest year of sales: 2010. highest year of sales: 2013
SELECT
month(order_date) as order_month,
SUM(sales_amount) as total_sales
FROM data_warehouse.`gold.fact_sales`
WHERE order_date
GROUP BY month(order_date)
ORDER BY month(order_date);
# total sales by month, lowest month of sales: February. highest month of sales: December


-- Analyze yearly performance of products by comparing their sales to both the average sales performance and the previous year's sales.
WITH yearly_products_sales AS (
    SELECT  
        YEAR(f.order_date) AS order_year,
        p.product_name,
        SUM(f.sales_amount) AS current_sales
    FROM `gold.fact_sales` f
    LEFT JOIN `gold.dim_products` p
        ON f.product_key = p.product_key
    WHERE f.order_date IS NOT NULL
    GROUP BY
        YEAR(f.order_date),
        p.product_name
)
SELECT 
    order_year,
    product_name, 
    current_sales,
    AVG(current_sales) OVER (PARTITION BY product_name) avg_sales,
    current_sales - AVG(current_sales) OVER (PARTITION BY product_name) diff_avg,
    CASE WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_name) >0 THEN 'Above Avg'
    WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_name) <0 THEN 'Below Avg'
    ELSE 'Avg'
    END avg_change,
    -- Year-over-year Analysis
    LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) py_sales,
    current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) diff_py,
   CASE WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) >0 THEN 'Increase'
    WHEN current_sales -LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) <0 THEN 'Decrease'
    ELSE 'No Change'
    END py_change
FROM yearly_products_sales
ORDER BY product_name, order_year;
# Used to analyze performance of business by comparing current measure to target measure. Can also do month-over-month analysis if we short term data is needed.


-- Segment products into cost ranges and count the number of products into each segment 
WITH product_segment AS (
    SELECT
        product_key,
        product_name,
        cost,
        CASE 
            WHEN cost < 100 THEN 'Below 100'
            WHEN cost BETWEEN 100 AND 500 THEN '100-500'
            WHEN cost BETWEEN 500 AND 1000 THEN '500-1000'
            ELSE 'Above 1000'
        END AS cost_category
    FROM `gold.dim_products`
)

SELECT 
    cost_category,
    COUNT(product_key) AS total_products
FROM product_segment
GROUP BY cost_category
ORDER BY total_products DESC;
# Analyze products by grouping them into cost categories and counting how many products fall into each segment.