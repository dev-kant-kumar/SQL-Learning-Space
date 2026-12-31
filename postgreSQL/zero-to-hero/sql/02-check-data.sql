SET search_path TO learn_sql, public;
SELECT 'customers' AS table_name, COUNT(*) AS rows FROM customers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'employees', COUNT(*) FROM employees
ORDER BY table_name;

-- Expected: 4095.00
SELECT SUM(i.quantity * i.unit_price) AS completed_revenue
FROM orders AS o
JOIN order_items AS i ON i.order_id = o.order_id
WHERE o.status = 'completed';

-- Raise an error if the fixture differs from the course assumptions.
DO $$
BEGIN
    IF (SELECT COUNT(*) FROM customers) <> 6
       OR (SELECT COUNT(*) FROM products) <> 6
       OR (SELECT COUNT(*) FROM orders) <> 7
       OR (SELECT COUNT(*) FROM order_items) <> 10
       OR (SELECT COUNT(*) FROM employees) <> 5 THEN
        RAISE EXCEPTION 'Seed row counts differ from the course dataset';
    END IF;
    IF (SELECT SUM(i.quantity * i.unit_price)
        FROM orders o JOIN order_items i USING (order_id)
        WHERE o.status = 'completed') IS DISTINCT FROM 4095.00::numeric THEN
        RAISE EXCEPTION 'Expected completed revenue of 4095.00';
    END IF;
END;
$$;
