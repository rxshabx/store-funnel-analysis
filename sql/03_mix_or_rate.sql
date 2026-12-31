-- How much of the fall is a different mix of users, and how much is worse conversion?
-- Mix effect  = change in each group's share x its old conversion
-- Rate effect = change in each group's conversion x its new share
WITH g AS (
    SELECT s.period, s.user_type,
           COUNT(DISTINCT s.session_id) AS sessions,
           COUNT(DISTINCT CASE WHEN e.step = 'order' THEN s.session_id END) AS orders
    FROM sessions s
    JOIN events e ON e.session_id = s.session_id
    GROUP BY s.period, s.user_type
),
r AS (
    SELECT period, user_type,
           1.0 * orders / sessions AS conv,
           1.0 * sessions / SUM(sessions) OVER (PARTITION BY period) AS share
    FROM g
)
SELECT ROUND(100 * SUM(b.share * b.conv), 2)            AS before_pct,
       ROUND(100 * SUM(a.share * a.conv), 2)            AS after_pct,
       ROUND(100 * SUM((a.share - b.share) * b.conv), 2) AS mix_effect_pts,
       ROUND(100 * SUM((a.conv - b.conv) * a.share), 2)  AS rate_effect_pts
FROM r b
JOIN r a ON a.user_type = b.user_type
WHERE b.period = 'before' AND a.period = 'after';
