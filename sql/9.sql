-- Блокировка строки заказа исключает одновременное закрытие и добавление.
WITH open_order AS (
    SELECT id FROM orders WHERE id = $1 AND closed_on IS NULL
    FOR UPDATE
)
INSERT INTO order_services AS os (order_id, service_id, quantity, unit_price)
SELECT o.id, s.id, $3::integer, s.price
FROM open_order o
JOIN services s ON s.id = $2
WHERE $3::integer > 0
ON CONFLICT (order_id, service_id) DO UPDATE
SET quantity = os.quantity + EXCLUDED.quantity
RETURNING order_id AS "Заказ", service_id AS "Услуга",
          quantity AS "Количество", unit_price AS "Цена, руб.",
          quantity * unit_price AS "За услугу, руб.";
