UPDATE orders
SET closed_on = CURRENT_DATE
WHERE id = $1 AND closed_on IS NULL AND opened_on <= CURRENT_DATE
RETURNING id AS "Заказ", closed_on AS "Дата закрытия";
