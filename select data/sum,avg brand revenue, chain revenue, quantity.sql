SELECT 
    CASE 
        WHEN GROUPING(brands.brand) = 1 
            THEN MAX(EXTRACT(YEAR FROM sal.order_date)) - MIN(EXTRACT(YEAR FROM sal.order_date))
        ELSE EXTRACT(YEAR FROM sal.order_date) 
    END AS order_year,
    CASE 
        WHEN GROUPING(brands.brand) = 1 
            THEN 'Всього брендів: ' || COUNT(DISTINCT brands.brand)
        ELSE brands.brand 
    END AS brand,
    SUM((prod.unit_price_usd - prod.unit_cost_usd) * sal.quantity) AS "store revenue",
	round(avg((prod.unit_price_usd - prod.unit_cost_usd) * sal.quantity), 3) AS "store revenue_avg",
    SUM(sal.quantity) AS quantity,
    round(avg(sal.quantity), 3) AS quantity_avg,
	SUM(prod.unit_cost_usd * sal.quantity) AS brand_revenue,
    round(avg(prod.unit_cost_usd * sal.quantity), 3) AS brand_revenue_avg
FROM sales AS sal
JOIN products AS prod ON sal.product_key = prod.product_key
JOIN brands ON brands.brand_id = prod.brand_id
GROUP BY GROUPING SETS (
    (EXTRACT(YEAR FROM sal.order_date), brands.brand),
    ()
)
ORDER BY 
    GROUPING(brands.brand),
    order_year, 
    brand;
