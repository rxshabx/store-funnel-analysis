-- Same user type, same weeks: does any platform and version convert worse?
SELECT s.platform, s.app_version, s.user_type,
       COUNT(DISTINCT CASE WHEN e.step = 'product_page' THEN s.session_id END) AS product_sessions,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN e.step = 'cart' THEN s.session_id END)
             / COUNT(DISTINCT CASE WHEN e.step = 'product_page' THEN s.session_id END), 1) AS product_to_cart_pct
FROM sessions s
JOIN events e ON e.session_id = s.session_id
WHERE s.period = 'after'
GROUP BY s.platform, s.app_version, s.user_type
ORDER BY s.user_type, s.platform, s.app_version;
