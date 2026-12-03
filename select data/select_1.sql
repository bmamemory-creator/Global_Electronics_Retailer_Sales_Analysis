select 
    sal.order_date,
    extract(year from sal.order_date) as order_year,
    sal.quantity,
    prod.product_name,
    prod.unit_cost_usd,
    prod.unit_price_usd,
    brands.brand,
    prod.unit_cost_usd * sal.quantity as "cost times quantity",
    prod.unit_price_usd * sal.quantity as "price times quantity",
    ((prod.unit_price_usd - prod.unit_cost_usd) * sal.quantity) as "store revenue"
from sales    as sal
join products as prod on sal.product_key = prod.product_key
join brands           on brands.brand_id = prod.brand_id
--group by order_year
;

-- чистий неоподаткований дохід мережі з продажів по рокам
select 
    extract(year from sal.order_date) as order_year,
	brands.brand,
	sum((prod.unit_price_usd - prod.unit_cost_usd) * sal.quantity) as "store revenue",
	sum(sal.quantity) as quantity
from sales    as sal
join products as prod on sal.product_key = prod.product_key
join brands           on brands.brand_id = prod.brand_id
group by brand, order_year
order by order_year;


-- сумарні продажі і доходи країн по рокам
SELECT order_year, sum_quantity, sum_cost, sum_price, "country revenue", country
FROM (
    -- 1. Основні дані
    SELECT
        1 AS sort_group,
        EXTRACT(YEAR FROM sal.order_date) AS order_year,
        SUM(sal.quantity) AS sum_quantity,
        SUM(prod.unit_cost_usd * sal.quantity) AS sum_cost,
        SUM(prod.unit_price_usd * sal.quantity) AS sum_price,
        SUM((prod.unit_price_usd - prod.unit_cost_usd) * sal.quantity) AS "country revenue",
        countrys.country AS country
    FROM sales AS sal
    JOIN products AS prod ON sal.product_key = prod.product_key
    JOIN stores ON sal.store_key = stores.store_key
    JOIN countrys ON countrys.id = stores.country_id
    GROUP BY countrys.country, EXTRACT(YEAR FROM sal.order_date)

    UNION ALL

    -- 2. Рядок-роздільник (6 колонок; у числових — NULL, у текстовій — '---')
    SELECT 2, NULL, NULL, NULL, NULL, NULL, '---'

    UNION ALL

    -- 3. Загальний підсумок
    SELECT
        3 AS sort_group,
        MAX(EXTRACT(YEAR FROM sal.order_date)) - MIN(EXTRACT(YEAR FROM sal.order_date)),
        SUM(sal.quantity),
        SUM(prod.unit_cost_usd * sal.quantity),
        SUM(prod.unit_price_usd * sal.quantity),
        SUM((prod.unit_price_usd - prod.unit_cost_usd) * sal.quantity),
        'Всього країн: ' || COUNT(DISTINCT countrys.country)
    FROM sales AS sal
    JOIN products AS prod ON sal.product_key = prod.product_key
    JOIN stores ON sal.store_key = stores.store_key
    JOIN countrys ON countrys.id = stores.country_id
) AS combined
ORDER BY sort_group, order_year, country;
