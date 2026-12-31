-- How many orders did the Android 5.2 problem cost over the 4 weeks?
-- Compares Android 5.2 with Android 5.1 for the same user type and weeks.
WITH g AS (
    SELECT s.user_type, s.app_version,
           COUNT(DISTINCT s.session_id) AS sessions,
           COUNT(DISTINCT CASE WHEN e.step = 'order' THEN s.session_id END) AS orders
    FROM sessions s
    JOIN events e ON e.session_id = s.session_id
    WHERE s.period = 'after' AND s.platform = 'Android'
    GROUP BY s.user_type, s.app_version
)
SELECT n.user_type,
       n.orders AS actual_orders,
       ROUND(n.sessions * 1.0 * o.orders / o.sessions) AS expected_orders,
       ROUND(n.sessions * 1.0 * o.orders / o.sessions) - n.orders AS orders_lost
FROM g n
JOIN g o ON o.user_type = n.user_type AND o.app_version = '5.1'
WHERE n.app_version = '5.2';
