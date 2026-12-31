# 08 — Subqueries, CTEs, sets, and recursion

[Previous](07-write-and-design-data.md) · [Index](README.md) · [Next](09-window-functions.md)

## Scalar subquery

```sql
SELECT name, price FROM products
WHERE price > (SELECT AVG(price) FROM products)
ORDER BY price DESC;
```

A scalar subquery returns one column and at most one row. Zero rows produces NULL; multiple rows is an error. Here AVG always produces one aggregate row.

## EXISTS and NOT EXISTS

```sql
SELECT c.customer_id, c.name
FROM customers AS c
WHERE NOT EXISTS (
    SELECT 1 FROM orders AS o WHERE o.customer_id = c.customer_id
);
-- Dev
```

The subquery is correlated: it refers to the outer customer. EXISTS tests whether at least one row exists, regardless of its selected value. SQL's optimizer may implement it without literally running a separate full query for each row.

`IN (subquery)` tests membership. `NOT IN` is dangerous when its input contains NULL: if there is no match but at least one NULL, the result is unknown rather than true. Prefer NOT EXISTS for anti-joins when NULL is possible.

## Derived table and CTE

```sql
WITH order_totals AS (
    SELECT order_id, SUM(quantity * unit_price) AS total
    FROM order_items
    GROUP BY order_id
)
SELECT o.order_id, o.status, t.total
FROM orders AS o
JOIN order_totals AS t USING (order_id)
WHERE t.total > 1000
ORDER BY o.order_id;
```

A common table expression names an intermediate query **for this statement**. A derived table uses `FROM (SELECT ...) AS alias` instead. Neither is a stored permanent table.

Choose CTEs for clarity, not an assumed performance boost. PostgreSQL can inline eligible CTEs; materialization depends on properties and usage. `MATERIALIZED` and `NOT MATERIALIZED` influence planning for eligible cases. Inspect the plan before forcing either.

## Set operators

```sql
SELECT city FROM customers WHERE city IS NOT NULL
UNION
SELECT 'Jaipur'::text;
```

Both inputs need equal column counts and compatible types.

| Operator | Result |
| --- | --- |
| UNION | Combine and remove duplicate rows |
| UNION ALL | Combine and retain duplicates; avoids duplicate elimination |
| INTERSECT | Rows appearing in both inputs |
| EXCEPT | Rows in the first input but not the second |

INTERSECT ALL and EXCEPT ALL preserve multiplicities according to their set operation. Add a final ORDER BY for output ordering. Parenthesize compound expressions to make precedence unambiguous.

## LATERAL: a subquery using the current left row

```sql
SELECT c.name, recent.order_id, recent.ordered_at
FROM customers AS c
LEFT JOIN LATERAL (
    SELECT o.order_id, o.ordered_at
    FROM orders AS o
    WHERE o.customer_id = c.customer_id
    ORDER BY o.ordered_at DESC, o.order_id DESC
    LIMIT 1
) AS recent ON true
ORDER BY c.customer_id;
```

This keeps each customer and attaches their latest order if one exists. LATERAL is useful for top-N per parent and expanding JSON/arrays.

## Recursive CTE

```sql
WITH RECURSIVE org AS (
    SELECT employee_id, name, manager_id, 0 AS depth,
           ARRAY[employee_id] AS path
    FROM employees
    WHERE manager_id IS NULL

    UNION ALL

    SELECT e.employee_id, e.name, e.manager_id, org.depth + 1,
           org.path || e.employee_id
    FROM employees AS e
    JOIN org ON e.manager_id = org.employee_id
    WHERE NOT e.employee_id = ANY(org.path)
)
SELECT employee_id, name, depth FROM org ORDER BY path;
```

Start with root employees (the anchor), repeatedly add children (the recursive term), stop when no new rows exist. The path array tracks visited IDs and prevents revisiting one on a path. Roots are required here: disconnected cyclic data will not be discovered. Foreign keys alone do not prevent hierarchy cycles. PostgreSQL also offers SEARCH/CYCLE clauses for recursive queries.

**Checkpoint:** Find customers with at least one completed order using EXISTS. Compute totals in a CTE and filter outside it. Explain how the recursive query terminates. Practice: Q15–Q17.
