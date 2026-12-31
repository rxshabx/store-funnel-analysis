-- Did conversion really fall, and in which week?
SELECT s.week,
       COUNT(DISTINCT s.session_id) AS sessions,
       COUNT(DISTINCT CASE WHEN e.step = 'order' THEN s.session_id END) AS orders,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN e.step = 'order' THEN s.session_id END)
             / COUNT(DISTINCT s.session_id), 2) AS conversion_pct
FROM sessions s
JOIN events e ON e.session_id = s.session_id
GROUP BY s.week
ORDER BY s.week;
