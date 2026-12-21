SELECT to_char(o.closed_on, 'YYYY-MM') AS "Месяц",
       COUNT(DISTINCT o.id) AS "Закрыто заказов",
       SUM(os.quantity * os.unit_price) AS "Выручка, руб."
FROM orders o
JOIN order_services os ON os.order_id = o.id
WHERE o.closed_on IS NOT NULL
GROUP BY to_char(o.closed_on, 'YYYY-MM')
ORDER BY 1;
