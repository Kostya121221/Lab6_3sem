-- В каждой строке ID относится к справочнику из первого столбца.
SELECT section AS "Справочник", id AS "ID", name AS "Запись", info AS "Сведения"
FROM (
    SELECT 1 AS pos, 'Автомобили' AS section, a.id,
           a.model || ' ' || a.plate AS name,
           c.full_name || ' (№' || c.id || ')' AS info
    FROM cars a
    JOIN clients c ON c.id = a.client_id
    UNION ALL
    SELECT 2, 'Владельцы', id, full_name, phone FROM clients
    UNION ALL
    SELECT 3, 'Механики', id, full_name, specialty FROM mechanics
    UNION ALL
    SELECT 4, 'Услуги', id, title, price || ' руб.' FROM services
) AS directory
ORDER BY pos, id;
