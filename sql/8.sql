-- $1 — автомобиль, $2 — механик, $3 — услуга, $4 — количество.
WITH new_order AS (
    INSERT INTO orders (car_id, mechanic_id, opened_on)
    SELECT c.id, m.id, CURRENT_DATE
    FROM cars c
    CROSS JOIN mechanics m
    CROSS JOIN services s
    WHERE c.id = $1 AND m.id = $2 AND s.id = $3 AND $4::integer > 0
    RETURNING id
)
INSERT INTO order_services (order_id, service_id, quantity, unit_price)
SELECT n.id, s.id, $4::integer, s.price
FROM new_order n
JOIN services s ON s.id = $3
RETURNING order_id AS "Заказ", service_id AS "Услуга",
          quantity AS "Количество", unit_price AS "Цена, руб.",
          quantity * unit_price AS "Сумма, руб.";
