SELECT COALESCE(s.title, 'ИТОГО') AS "Работа",
       SUM(os.quantity) AS "Кол-во", os.unit_price AS "Цена, руб.",
       SUM(os.quantity * os.unit_price) AS "Сумма, руб."
FROM order_services os
JOIN services s ON s.id = os.service_id
WHERE os.order_id = $1
GROUP BY GROUPING SETS ((s.title, os.unit_price), ())
HAVING COUNT(*) > 0
ORDER BY GROUPING(s.title), s.title;
