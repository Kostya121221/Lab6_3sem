SELECT o.id AS "Заказ", a.plate AS "Госномер", a.model AS "Автомобиль",
       m.full_name AS "Механик", o.opened_on AS "Принят"
FROM orders o
JOIN cars a ON a.id = o.car_id
JOIN mechanics m ON m.id = o.mechanic_id
WHERE o.closed_on IS NULL
ORDER BY o.opened_on, o.id;
