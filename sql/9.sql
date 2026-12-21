WITH totals AS (
    SELECT o.id, SUM(os.quantity * os.unit_price) AS amount
    FROM orders o
    JOIN order_services os ON os.order_id = o.id
    WHERE o.closed_on IS NOT NULL
    GROUP BY o.id
)
SELECT id AS "Заказ", amount AS "Сумма, руб.",
       ROUND(avg_amount, 2) AS "Средний чек, руб."
FROM totals
CROSS JOIN (SELECT AVG(amount) AS avg_amount FROM totals) a
WHERE amount > avg_amount
ORDER BY amount DESC, id;
