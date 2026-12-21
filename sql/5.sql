SELECT m.full_name AS "Механик", m.specialty AS "Профиль",
       COUNT(o.id) AS "Всего",
       COUNT(o.id) FILTER (WHERE o.closed_on IS NULL) AS "В работе"
FROM mechanics m
LEFT JOIN orders o ON o.mechanic_id = m.id
GROUP BY m.id
ORDER BY COUNT(o.id) DESC, m.id;
