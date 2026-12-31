-- Instructions, not a batch script. Use two independent connections.
-- Session A, step 1:
SET search_path TO learn_sql, public;
BEGIN;
SELECT product_id, stock FROM products WHERE product_id = 3 FOR UPDATE;

-- Session B, step 2: run these in the OTHER connection.
-- SET search_path TO learn_sql, public;
-- BEGIN;
-- SET LOCAL lock_timeout = '5s';
-- UPDATE products SET stock = stock - 1 WHERE product_id = 3;
-- Expected: waits for A, then errors after 5s if A still holds the lock.
-- ROLLBACK;

-- Session A, step 3: release the lock without changing seed data.
ROLLBACK;

-- Session B, step 4: now the same write can proceed. Undo it afterward.
-- BEGIN;
-- UPDATE products SET stock = stock - 1 WHERE product_id = 3 RETURNING stock;
-- ROLLBACK;
