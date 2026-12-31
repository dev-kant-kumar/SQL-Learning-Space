# 09 — Window functions

[Previous](08-subqueries-ctes-and-sets.md) · [Index](README.md) · [Next](10-views-and-programming.md)

GROUP BY collapses rows. A window function calculates across related rows **while retaining each row**. `OVER` defines that window.

## Ranking

```sql
SELECT name, salary,
       ROW_NUMBER() OVER (ORDER BY salary DESC, employee_id) AS position,
       RANK() OVER (ORDER BY salary DESC) AS rank_with_gaps,
       DENSE_RANK() OVER (ORDER BY salary DESC) AS rank_no_gaps
FROM employees
ORDER BY salary DESC, employee_id;
```

For salaries 150000, 100000, 100000, 70000, 65000:

- ROW_NUMBER: 1, 2, 3, 4, 5. Tie order needs an explicit tie-breaker.
- RANK: 1, 2, 2, 4, 5.
- DENSE_RANK: 1, 2, 2, 3, 4.

If you add employee_id to RANK's ordering, equal salaries no longer tie. Define ties using the business requirement.

## PARTITION BY

```sql
SELECT product_id, name, category, price,
       AVG(price) OVER (PARTITION BY category) AS category_average
FROM products
ORDER BY category, product_id;
```

Each category is its own window partition. Unlike GROUP BY, every product remains visible.

## Latest row per group

```sql
WITH ranked AS (
    SELECT o.*,
           ROW_NUMBER() OVER (
               PARTITION BY customer_id
               ORDER BY ordered_at DESC, order_id DESC
           ) AS rn
    FROM orders AS o
)
SELECT customer_id, order_id, ordered_at
FROM ranked WHERE rn = 1
ORDER BY customer_id;
```

Window functions are computed after WHERE and grouping; filter their results in an outer query. PostgreSQL's shorter alternative:

```sql
SELECT DISTINCT ON (customer_id) customer_id, order_id, ordered_at
FROM orders
ORDER BY customer_id, ordered_at DESC, order_id DESC;
```

DISTINCT ON chooses the first row per group. Its expressions must match the leftmost ORDER BY expressions. Specify complete ordering to make “first” deterministic.

## Running totals and frames

```sql
WITH totals AS (
    SELECT o.order_id, o.ordered_at, SUM(i.quantity * i.unit_price) AS total
    FROM orders o JOIN order_items i USING (order_id)
    WHERE o.status = 'completed'
    GROUP BY o.order_id, o.ordered_at
)
SELECT order_id, total,
       SUM(total) OVER (
           ORDER BY ordered_at, order_id
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_revenue,
       LAG(total) OVER (ORDER BY ordered_at, order_id) AS previous_total
FROM totals
ORDER BY ordered_at, order_id;
```

Running revenue: 260, 2260, 3950, 4095. LAG returns the previous row's value; LEAD the next row's value. Neither invents a missing calendar day.

The **frame** is the portion of a partition used by frame-sensitive functions. With ORDER BY, the default frame includes peers through the current ordering value, which can surprise you with duplicate dates. Explicit ROWS frames make row-based cumulative behavior clear.

For a three-row moving average: `ROWS BETWEEN 2 PRECEDING AND CURRENT ROW`. Three rows is not necessarily three days. For LAST_VALUE over a whole partition, explicitly use `ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING`; its default frame usually does not mean “last row in the entire partition.”

**Checkpoint:** Return the two most expensive products per category. Decide whether equal prices should yield exactly two rows or potentially more. Practice: Q18–Q20.
