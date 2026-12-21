-- $1 — имя, $2 — телефон, $3 — госномер, $4 — модель.
-- Совпадение имени и телефона позволяет зарегистрировать ещё одну машину.
WITH new_client AS (
    INSERT INTO clients (full_name, phone)
    VALUES ($1, $2)
    ON CONFLICT (phone) DO NOTHING
    RETURNING id
), owner AS (
    SELECT id FROM new_client
    UNION ALL
    SELECT id FROM clients WHERE phone = $2 AND full_name = $1
)
INSERT INTO cars (client_id, plate, model)
SELECT id, $3, $4 FROM owner
RETURNING client_id AS "ID владельца", id AS "ID автомобиля",
          model AS "Модель", plate AS "Госномер";
