-- =====================================================================
-- Аналіз прибутковості: товари, бренди, магазини, країни (PostgreSQL)
-- Схема: нормалізована (див. er_diagram.md)
-- Одиниця аналізу базового подання: рядок продажу (order_number, line_item)
-- Усі суми в USD, бо unit_cost_usd / unit_price_usd у таблиці products.
-- =====================================================================

-- 0. БАЗОВЕ ПОДАННЯ ---------------------------------------------------
-- revenue      = price * qty              (виручка)
-- cogs         = cost * qty               (собівартість)
-- gross_profit = (price - cost) * qty     (валовий прибуток)
-- Маржу % рахуємо лише як SUM(profit)/SUM(revenue), а не середнє від рядків.
CREATE OR REPLACE VIEW v_sale_lines AS
SELECT
    s.order_number,
    s.line_item,
    s.order_date,
    s.store_key,
    s.product_key,
    s.customer_key,
    s.quantity,
    p.product_name,
    p.brand_id,
    b.brand,
    sc.subcategory,
    pc.category,
    p.unit_price_usd,
    p.unit_cost_usd,
    p.unit_price_usd * s.quantity                      AS revenue,
    p.unit_cost_usd  * s.quantity                      AS cogs,
    (p.unit_price_usd - p.unit_cost_usd) * s.quantity  AS gross_profit
FROM sales s
JOIN products p               ON p.product_key    = s.product_key
JOIN brands b                 ON b.brand_id       = p.brand_id
JOIN product_subcategories sc ON sc.subcategory_id = p.subcategory_id
JOIN product_categories pc    ON pc.category_id   = sc.category_id;


-- 1. ТОВАРИ -----------------------------------------------------------
-- markup_pct = (price-cost)/cost, margin_pct = (price-cost)/price
SELECT
    product_key,
    product_name,
    brand,
    category,
    SUM(quantity)                                           AS units_sold,
    ROUND(SUM(revenue), 2)                                  AS revenue,
    ROUND(SUM(gross_profit), 2)                             AS gross_profit,
    ROUND(100 * SUM(gross_profit) / NULLIF(SUM(revenue), 0), 1) AS margin_pct,
    ROUND(100 * (MAX(unit_price_usd) - MAX(unit_cost_usd))
              / NULLIF(MAX(unit_cost_usd), 0), 1)           AS markup_pct,
    ROUND(100 * SUM(gross_profit) / SUM(SUM(gross_profit)) OVER (), 2) AS profit_share_pct
FROM v_sale_lines
GROUP BY product_key, product_name, brand, category
ORDER BY gross_profit DESC;


-- 2. ПАРЕТО / ABC ПО ТОВАРАХ -----------------------------------------
-- A: до 80% накопиченого прибутку, B: 80-95%, C: решта
WITH prod AS (
    SELECT product_key, product_name, SUM(gross_profit) AS gross_profit
    FROM v_sale_lines
    GROUP BY product_key, product_name
),
ranked AS (
    SELECT *,
           SUM(gross_profit) OVER (ORDER BY gross_profit DESC
                                   ROWS UNBOUNDED PRECEDING)
           / SUM(gross_profit) OVER ()                        AS cum_share,
           ROW_NUMBER() OVER (ORDER BY gross_profit DESC)     AS rn,
           COUNT(*) OVER ()                                   AS n
    FROM prod
)
SELECT
    product_key, product_name,
    ROUND(gross_profit, 2)          AS gross_profit,
    ROUND(100 * cum_share, 1)       AS cum_share_pct,
    ROUND(100.0 * rn / n, 1)        AS cum_products_pct,
    CASE WHEN cum_share <= 0.80 THEN 'A'
         WHEN cum_share <= 0.95 THEN 'B'
         ELSE 'C' END               AS abc_class
FROM ranked
ORDER BY gross_profit DESC;


-- 3. БРЕНДИ -----------------------------------------------------------
SELECT
    brand,
    COUNT(DISTINCT product_key)                             AS products,
    SUM(quantity)                                           AS units_sold,
    ROUND(SUM(revenue), 2)                                  AS revenue,
    ROUND(SUM(gross_profit), 2)                             AS gross_profit,
    ROUND(100 * SUM(gross_profit) / NULLIF(SUM(revenue), 0), 1) AS margin_pct,
    ROUND(100 * SUM(gross_profit) / SUM(SUM(gross_profit)) OVER (), 2) AS profit_share_pct
FROM v_sale_lines
GROUP BY brand
ORDER BY gross_profit DESC;


-- 4. КАТЕГОРІЇ --------------------------------------------------------
SELECT
    category,
    SUM(quantity)                                           AS units_sold,
    ROUND(SUM(revenue), 2)                                  AS revenue,
    ROUND(SUM(gross_profit), 2)                             AS gross_profit,
    ROUND(100 * SUM(gross_profit) / NULLIF(SUM(revenue), 0), 1) AS margin_pct
FROM v_sale_lines
GROUP BY category
ORDER BY gross_profit DESC;


-- 5. МАГАЗИНИ ---------------------------------------------------------
-- Прибуток на м2 має сенс лише для фізичних магазинів з square_meters.
-- Перевір, чи store_key = 0 (онлайн) є у твоїх даних; тут він виключений.
SELECT
    st.store_key,
    c.country,
    st.square_meters,
    st.open_date,
    COUNT(DISTINCT v.order_number)                          AS orders,
    SUM(v.quantity)                                         AS units_sold,
    ROUND(SUM(v.revenue), 2)                                AS revenue,
    ROUND(SUM(v.gross_profit), 2)                           AS gross_profit,
    ROUND(100 * SUM(v.gross_profit) / NULLIF(SUM(v.revenue), 0), 1) AS margin_pct,
    ROUND(SUM(v.gross_profit) / NULLIF(st.square_meters, 0), 2)     AS profit_per_sqm
FROM v_sale_lines v
JOIN stores st   ON st.store_key = v.store_key
JOIN countrys c  ON c.id = st.country_id
WHERE st.store_key <> 0
GROUP BY st.store_key, c.country, st.square_meters, st.open_date
ORDER BY gross_profit DESC;


-- 6. КРАЇНИ З ПОПРАВКОЮ НА КІЛЬКІСТЬ МАГАЗИНІВ ------------------------
-- store_share_pct: частка магазинів країни в мережі
-- profit_share_pct: частка країни в прибутку
-- profit_per_store: прибуток на один магазин (нормалізований показник)
-- weight_index = profit_share / store_share
--   >1 - країна приносить більше, ніж «належить» за кількістю магазинів
WITH store_counts AS (
    SELECT country_id,
           COUNT(*)            AS stores,
           SUM(square_meters)  AS total_sqm
    FROM stores
    WHERE store_key <> 0
    GROUP BY country_id
),
country_sales AS (
    SELECT st.country_id,
           SUM(v.quantity)     AS units_sold,
           SUM(v.revenue)      AS revenue,
           SUM(v.gross_profit) AS gross_profit
    FROM v_sale_lines v
    JOIN stores st ON st.store_key = v.store_key
    WHERE st.store_key <> 0
    GROUP BY st.country_id
)
SELECT
    c.country,
    sc.stores,
    ROUND(100.0 * sc.stores / SUM(sc.stores) OVER (), 1)          AS store_share_pct,
    ROUND(cs.gross_profit, 2)                                     AS gross_profit,
    ROUND(100 * cs.gross_profit / SUM(cs.gross_profit) OVER (), 1) AS profit_share_pct,
    ROUND(cs.gross_profit / sc.stores, 2)                         AS profit_per_store,
    ROUND(cs.units_sold::numeric / sc.stores, 1)                  AS units_per_store,
    ROUND(cs.gross_profit / NULLIF(sc.total_sqm, 0), 2)           AS profit_per_sqm,
    ROUND((cs.gross_profit / SUM(cs.gross_profit) OVER ())
          / (sc.stores::numeric / SUM(sc.stores) OVER ()), 2)     AS weight_index
FROM store_counts sc
JOIN country_sales cs ON cs.country_id = sc.country_id
JOIN countrys c       ON c.id = sc.country_id
ORDER BY profit_per_store DESC;


-- 7. ЧАСТКА МАГАЗИНІВ ПО КРАЇНАХ (для вагових коефіцієнтів) -----------
SELECT
    c.country,
    COUNT(*)                                          AS stores,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS store_share_pct
FROM stores st
JOIN countrys c ON c.id = st.country_id
WHERE st.store_key <> 0
GROUP BY c.country
ORDER BY stores DESC;
