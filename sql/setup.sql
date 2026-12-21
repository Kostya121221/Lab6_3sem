-- Запускать в новой базе autoservice. Все демонстрационные данные вымышлены.
BEGIN;

CREATE TABLE clients (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name text NOT NULL,
    phone text NOT NULL UNIQUE
);

CREATE TABLE cars (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    client_id integer NOT NULL REFERENCES clients(id),
    plate text NOT NULL UNIQUE,
    model text NOT NULL
);

CREATE TABLE mechanics (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name text NOT NULL,
    specialty text NOT NULL
);

CREATE TABLE services (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title text NOT NULL UNIQUE,
    price numeric(10,2) NOT NULL CHECK (price > 0)
);

CREATE TABLE orders (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    car_id integer NOT NULL REFERENCES cars(id),
    mechanic_id integer NOT NULL REFERENCES mechanics(id),
    opened_on date NOT NULL,
    closed_on date CHECK (closed_on >= opened_on)
);

CREATE TABLE order_services (
    order_id integer REFERENCES orders(id),
    service_id integer REFERENCES services(id),
    quantity integer NOT NULL CHECK (quantity > 0),
    unit_price numeric(10,2) NOT NULL CHECK (unit_price > 0),
    PRIMARY KEY (order_id, service_id)
);

INSERT INTO clients (full_name, phone) VALUES
    ('Ирина Белова', '+7 000 000-01-01'),
    ('Алексей Волков', '+7 000 000-02-02'),
    ('Денис Серов', '+7 000 000-03-03'),
    ('Анна Лукина', '+7 000 000-04-04');

INSERT INTO cars (client_id, plate, model) VALUES
    (1, 'А123ВС54', 'Toyota Corolla'),
    (1, 'М456ОР54', 'Kia Rio'),
    (2, 'К777ТТ54', 'Lada Vesta'),
    (3, 'Р321АА54', 'Mazda 3'),
    (4, 'Н090ЕК54', 'Skoda Rapid');

INSERT INTO mechanics (full_name, specialty) VALUES
    ('Иван Орлов', 'Автослесарь'),
    ('Олег Зотов', 'Автоэлектрик'),
    ('Павел Ким', 'Шиномонтажник'),
    ('Егор Рудин', 'Моторист');

INSERT INTO services (title, price) VALUES
    ('Замена масла', 1500),
    ('Замена фильтра', 500),
    ('Диагностика электрики', 2000),
    ('Балансировка колеса', 450),
    ('Замена колодок', 2500),
    ('Ремонт стартера', 3800),
    ('Проверка компрессии', 1200);

INSERT INTO orders (car_id, mechanic_id, opened_on, closed_on) VALUES
    (1, 1, '2026-09-10', '2026-09-10'),
    (3, 2, '2026-09-18', '2026-09-19'),
    (2, 3, '2026-10-03', '2026-10-03'),
    (1, 1, '2026-10-09', '2026-10-10'),
    (4, 3, '2026-10-23', '2026-10-23'),
    (3, 1, '2026-11-02', '2026-11-02'),
    (1, 2, '2026-11-12', NULL),
    (5, 1, '2026-11-13', NULL);

-- В старых заказах цены могут отличаться от текущего прайса.
INSERT INTO order_services (order_id, service_id, quantity, unit_price) VALUES
    (1, 1, 1, 1300), (1, 2, 1, 500),
    (2, 3, 1, 2000), (2, 6, 1, 3600),
    (3, 4, 4, 450),
    (4, 5, 1, 2500),
    (5, 4, 2, 450),
    (6, 1, 1, 1500), (6, 2, 1, 500),
    (7, 3, 1, 2000), (7, 6, 1, 3800),
    (8, 5, 1, 2500);
COMMIT;
