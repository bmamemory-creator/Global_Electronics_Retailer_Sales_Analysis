-- середнє по міс. і рокам (фон)
SELECT 
    EXTRACT(YEAR FROM sal.order_date) AS order_year,
    EXTRACT(MONTH FROM sal.order_date) AS order_month,
    round(AVG((sal.quantity)), 3) AS avg_quantity,
    --round(AVG(prod.unit_price_usd), 3) AS avg_price,
    round(AVG((prod.unit_price_usd - prod.unit_cost_usd) * sal.quantity), 3) AS "average store revenue"
FROM sales AS sal
JOIN products AS prod 
    ON sal.product_key = prod.product_key
WHERE EXTRACT(MONTH FROM sal.order_date) IN (3, 8)
GROUP BY 
    EXTRACT(YEAR FROM sal.order_date), 
    EXTRACT(MONTH FROM sal.order_date)
ORDER BY 
    order_year, 
    order_month;


-- середнє по міс. (фон)
SELECT 
    --EXTRACT(YEAR FROM sal.order_date) AS order_year,
    EXTRACT(MONTH FROM sal.order_date) AS order_month,
    round(AVG((sal.quantity)), 3) AS avg_quantity,
    --round(AVG(prod.unit_price_usd), 3) AS avg_price,
    round(AVG((prod.unit_price_usd - prod.unit_cost_usd) * sal.quantity), 3) AS "average store revenue"
FROM sales    AS sal
JOIN products AS prod ON sal.product_key = prod.product_key
WHERE EXTRACT(MONTH FROM sal.order_date) IN (3, 8)
GROUP BY 
    --EXTRACT(YEAR FROM sal.order_date), 
    EXTRACT(MONTH FROM sal.order_date)
ORDER BY 
    --order_year, 
    order_month;

---------------------------------------


SELECT 
    EXTRACT(YEAR FROM sal.order_date) AS order_year,
    EXTRACT(MONTH FROM sal.order_date) AS order_month,
    round(AVG((sal.quantity)), 3) AS avg_quantity,
    round(AVG((prod.unit_price_usd - prod.unit_cost_usd) * sal.quantity), 3) AS "average store revenue"
FROM sales AS sal
JOIN products AS prod 
    ON sal.product_key = prod.product_key
GROUP BY 
    EXTRACT(YEAR FROM sal.order_date), 
    EXTRACT(MONTH FROM sal.order_date)
ORDER BY 
    order_year, 
    order_month;