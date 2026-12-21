SELECT o.id AS "Заказ", o.opened_on AS "Принят",
       COALESCE(to_char(o.closed_on, 'YYYY-MM-DD'), 'в работе') AS "Закрыт",
       m.full_name AS "Механик", SUM(s.quantity * s.unit_price) AS "Сумма, руб."
FROM cars a
JOIN orders o ON o.car_id = a.id
JOIN mechanics m ON m.id = o.mechanic_id
JOIN order_services s ON s.order_id = o.id
WHERE a.plate = $1
GROUP BY o.id, m.id
ORDER BY o.opened_on DESC, o.id DESC;
