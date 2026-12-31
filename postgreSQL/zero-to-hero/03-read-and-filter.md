# 03 — Read, filter, and sort

[Previous](02-practice-database.md) · [Index](README.md) · [Next](04-expressions-and-functions.md)

## SELECT and FROM

```sql
SELECT name, city
FROM customers;
```

`FROM` identifies the input; `SELECT` chooses output expressions. Reading only required columns makes queries clearer. `SELECT *` is useful for exploration but fragile in application contracts when schemas change.

```sql
SELECT name AS product, price, price * 2 AS cost_for_two
FROM products;
```

An alias labels an output; it does not rename the stored column.

## WHERE

```sql
SELECT name, price
FROM products
WHERE price >= 500;

SELECT name, price
FROM products
WHERE category = 'Electronics' AND stock > 0;

SELECT name, city
FROM customers
WHERE city IN ('Delhi', 'Pune');
```

Comparison operators: `=`, `<>` (not equal), `<`, `<=`, `>`, `>=`. `AND` requires both conditions; `OR` requires at least one; `NOT` reverses a known Boolean result.

`AND` binds more tightly than `OR`. Write parentheses when mixing them:

```sql
SELECT * FROM products
WHERE (category = 'Books' OR category = 'Electronics')
  AND price < 1000;
```

`BETWEEN 100 AND 500` includes **both** endpoints. For timestamps, prefer a half-open range:

```sql
SELECT order_id, ordered_at
FROM orders
WHERE ordered_at >= TIMESTAMPTZ '2026-02-01 00:00:00+00'
  AND ordered_at <  TIMESTAMPTZ '2026-03-01 00:00:00+00';
```

This includes every instant in February UTC without guessing the last fractional second. A business month in another time zone needs boundaries in that zone.

## NULL and three-valued logic

SQL conditions can be `TRUE`, `FALSE`, or `UNKNOWN`. `WHERE` keeps only true rows.

```sql
SELECT * FROM customers WHERE city IS NULL;     -- Kabir
SELECT * FROM customers WHERE city IS NOT NULL;
SELECT NULL = NULL AS result;                  -- NULL/unknown
SELECT NULL IS NULL AS result;                 -- true
```

`city = NULL` does not find missing cities. `city <> 'Delhi'` also excludes NULL cities because their comparison is unknown. Include them explicitly if needed:

```sql
SELECT name, city FROM customers
WHERE city <> 'Delhi' OR city IS NULL;

-- PostgreSQL's null-safe inequality:
SELECT name, city FROM customers
WHERE city IS DISTINCT FROM 'Delhi';
```

Empty text `''`, zero, false, and NULL are different values. Boolean columns can also be NULL unless constrained. `flag IS TRUE` keeps only true; `flag IS NOT TRUE` includes false and NULL.

## Pattern matching

```sql
SELECT name FROM customers WHERE name LIKE 'A%';
SELECT name FROM products WHERE name ILIKE '%book%';
```

`%` matches zero or more characters; `_` matches one. `LIKE` is case-sensitive in ordinary usage; PostgreSQL's `ILIKE` provides case-insensitive pattern matching according to locale. Patterns are not regular expressions. PostgreSQL also supports regex operators such as `~` and `~*`.

## Sorting, limits, and duplicates

```sql
SELECT product_id, name, price
FROM products
ORDER BY price DESC, product_id ASC
LIMIT 3;
```

Result: Keyboard (1500), SQL Book (800), Mouse (500). The ID breaks price ties, giving stable pagination.

```sql
SELECT name, city FROM customers
ORDER BY city ASC NULLS LAST, customer_id;

SELECT DISTINCT city FROM customers ORDER BY city NULLS LAST;

SELECT product_id, name FROM products
ORDER BY product_id LIMIT 2 OFFSET 2;
```

`DISTINCT` removes duplicate **output rows**, not duplicates of whichever column you happen to care about. Large offsets get expensive; chapter 12 covers keyset pagination. Concurrent changes can shift offset pages.

## A useful logical reading order

`FROM/JOIN → WHERE → GROUP BY → HAVING → SELECT → DISTINCT → ORDER BY → LIMIT`

This explains why a SELECT alias generally cannot be used in the same query's WHERE. PostgreSQL can optimize physical execution differently; this is a reasoning aid, not a promised execution plan. Window functions arrive in chapter 09.

**Checkpoint:** Find in-stock products priced from 100 through 800, highest price first, breaking ties by ID. Explain why `NULL <> 'Delhi'` does not evaluate to true. Practice: Q1–Q4.
