-- Run in a disposable learning database. No existing schema is deleted.
BEGIN;
CREATE SCHEMA learn_sql;
SET LOCAL search_path TO learn_sql, public;
SET LOCAL TIME ZONE 'UTC';

CREATE TABLE customers (
    customer_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text NOT NULL,
    email text NOT NULL UNIQUE,
    city text,
    joined_on date NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE products (
    product_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text NOT NULL,
    category text NOT NULL,
    price numeric(10,2) NOT NULL CHECK (price >= 0),
    stock integer NOT NULL DEFAULT 0 CHECK (stock >= 0),
    metadata jsonb NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE orders (
    order_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id integer NOT NULL REFERENCES customers(customer_id),
    status text NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'completed', 'cancelled')),
    ordered_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE order_items (
    order_id integer NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id integer NOT NULL REFERENCES products(product_id),
    quantity integer NOT NULL CHECK (quantity > 0),
    unit_price numeric(10,2) NOT NULL CHECK (unit_price >= 0),
    PRIMARY KEY (order_id, product_id)
);

CREATE TABLE employees (
    employee_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text NOT NULL,
    manager_id integer REFERENCES employees(employee_id),
    salary numeric(12,2) NOT NULL CHECK (salary >= 0)
);

INSERT INTO customers (name, email, city, joined_on) VALUES
('Asha', 'asha@example.com', 'Delhi', '2026-01-01'),
('Ravi', 'ravi@example.com', 'Mumbai', '2026-01-03'),
('Meera', 'meera@example.com', 'Delhi', '2026-01-05'),
('Kabir', 'kabir@example.com', NULL, '2026-01-08'),
('Zoya', 'zoya@example.com', 'Pune', '2026-02-01'),
('Dev', 'dev@example.com', 'Bengaluru', '2026-02-10');

INSERT INTO products (name, category, price, stock, metadata) VALUES
('Notebook', 'Stationery', 100, 50, '{"color":"blue","tags":["paper","study"]}'),
('Pen', 'Stationery', 20, 100, '{"color":"black"}'),
('Keyboard', 'Electronics', 1500, 10, '{"wireless":true,"warranty_months":12}'),
('Mouse', 'Electronics', 500, 20, '{"wireless":false}'),
('SQL Book', 'Books', 800, 15, '{"language":"en","pages":300}'),
('Mug', 'Home', 250, 0, '{}');

INSERT INTO orders (customer_id, status, ordered_at) VALUES
(1, 'completed', '2026-01-10 10:00:00+00'),
(2, 'completed', '2026-01-12 11:00:00+00'),
(1, 'pending', '2026-02-02 09:00:00+00'),
(3, 'completed', '2026-02-05 14:00:00+00'),
(4, 'cancelled', '2026-02-07 12:00:00+00'),
(2, 'completed', '2026-03-01 08:00:00+00'),
(5, 'pending', '2026-03-03 16:00:00+00');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 2, 100), (1, 2, 3, 20),
(2, 3, 1, 1500), (2, 4, 1, 500),
(3, 5, 1, 800),
(4, 1, 1, 90), (4, 5, 2, 800),
(5, 4, 1, 500),
(6, 2, 5, 17),
(7, 1, 4, 100);

INSERT INTO employees (name, manager_id, salary) VALUES
('Nisha', NULL, 150000),
('Arjun', 1, 100000),
('Tara', 1, 100000),
('Ishan', 2, 70000),
('Leela', 2, 65000);
COMMIT;
SET search_path TO learn_sql, public;
SET TIME ZONE 'UTC';
