SELECT s.title AS "Услуга", s.price AS "Цена, руб."
FROM services s
WHERE NOT EXISTS (
    SELECT 1 FROM order_services os WHERE os.service_id = s.id
)
ORDER BY s.title;
