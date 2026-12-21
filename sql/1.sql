SELECT c.full_name AS "Владелец", c.phone AS "Телефон",
       a.model AS "Автомобиль", a.plate AS "Госномер"
FROM clients c
INNER JOIN cars a ON a.client_id = c.id
ORDER BY c.id, a.id;
