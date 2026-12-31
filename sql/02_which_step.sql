-- Which step of the funnel got worse?
WITH f AS (
    SELECT s.period,
           COUNT(DISTINCT CASE WHEN e.step = 'store_page'   THEN s.session_id END) AS store,
           COUNT(DISTINCT CASE WHEN e.step = 'product_page' THEN s.session_id END) AS product,
           COUNT(DISTINCT CASE WHEN e.step = 'cart'         THEN s.session_id END) AS cart,
           COUNT(DISTINCT CASE WHEN e.step = 'order'        THEN s.session_id END) AS orders
    FROM sessions s
    JOIN events e ON e.session_id = s.session_id
    GROUP BY s.period
)
SELECT period,
       ROUND(100.0 * product / store, 1)  AS store_to_product_pct,
       ROUND(100.0 * cart / product, 1)   AS product_to_cart_pct,
       ROUND(100.0 * orders / cart, 1)    AS cart_to_order_pct
FROM f
ORDER BY period DESC;
