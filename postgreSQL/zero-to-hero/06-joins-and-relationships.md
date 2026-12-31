# 06 — Join tables correctly

[Previous](05-group-and-summarize.md) · [Index](README.md) · [Next](07-write-and-design-data.md)

A join combines matching rows. First decide the desired **output grain**: one row per customer, order, line item, or category? Many wrong reports are valid SQL at the wrong grain.

## INNER JOIN

```sql
SELECT o.order_id, c.name, o.status
FROM orders AS o
JOIN customers AS c ON c.customer_id = o.customer_id
ORDER BY o.order_id;
```

Only matches survive. Here each order matches one customer because the referenced customer ID is unique. Aliases shorten names; qualify columns when tables share a name like `name` or `customer_id`.

## LEFT JOIN

```sql
SELECT c.customer_id, c.name, o.order_id
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.customer_id
ORDER BY c.customer_id, o.order_id;
```

Every customer survives. A customer with two orders appears twice. Dev has one result row whose order columns are NULL.

```sql
SELECT c.name, COUNT(o.order_id) AS orders
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.name
ORDER BY c.customer_id;
```

Use COUNT(o.order_id), not COUNT(*): the NULL-extended row for Dev should count as zero orders.

## ON versus WHERE in an outer join

```sql
SELECT c.name, COUNT(o.order_id) AS completed_orders
FROM customers AS c
LEFT JOIN orders AS o
  ON o.customer_id = c.customer_id AND o.status = 'completed'
GROUP BY c.customer_id, c.name
ORDER BY c.customer_id;
```

The condition in ON restricts matches while preserving every customer. Putting `o.status = 'completed'` in WHERE removes the NULL-extended rows; customers with no completed orders disappear.

## Other joins

| Join | Meaning |
| --- | --- |
| `RIGHT JOIN` | Preserve every right-side row; often clearer as a reversed LEFT JOIN |
| `FULL OUTER JOIN` | Preserve unmatched rows from both sides; useful for reconciliation |
| `CROSS JOIN` | Every combination: N × M rows |
| Self-join | Join a table to itself with distinct aliases |

```sql
SELECT e.name AS employee, m.name AS manager
FROM employees AS e
LEFT JOIN employees AS m ON m.employee_id = e.manager_id
ORDER BY e.employee_id;
```

`JOIN ... USING (customer_id)` is shorthand when both join-column names match and emits a single copy of that column. Avoid `NATURAL JOIN`: adding a same-named column can silently change its meaning.

## Revenue at the correct grain

```sql
SELECT o.order_id, c.name,
       SUM(i.quantity * i.unit_price) AS total
FROM orders AS o
JOIN customers AS c ON c.customer_id = o.customer_id
JOIN order_items AS i ON i.order_id = o.order_id
WHERE o.status = 'completed'
GROUP BY o.order_id, c.name
ORDER BY o.order_id;
```

Expected totals: order 1 = 260; 2 = 2000; 4 = 1690; 6 = 85. Total revenue = 4095.

An order joined to two line items produces two rows. Counting orders at this point with COUNT(*) counts line items. Use `COUNT(DISTINCT o.order_id)` for order counts, or aggregate line items first.

If you later join both line items and payments, an order with 3 items and 2 payments can produce 6 rows. Aggregate each child table to one row per order before joining. `SUM(DISTINCT amount)` is not a reliable repair: two legitimate payments can have the same amount.

**Checkpoint:** List every customer with completed revenue, including zero. Find unsold products. Before executing, describe how many rows each join can create. Practice: Q10–Q12.
