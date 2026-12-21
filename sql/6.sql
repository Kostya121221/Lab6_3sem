SELECT c.full_name AS "Клиент", COUNT(*) AS "Закрыто заказов",
       MAX(o.closed_on) AS "Последний ремонт"
FROM clients c
JOIN cars a ON a.client_id = c.id
JOIN orders o ON o.car_id = a.id
WHERE o.closed_on IS NOT NULL
GROUP BY c.id
HAVING COUNT(*) >= 2
ORDER BY COUNT(*) DESC, c.id;
