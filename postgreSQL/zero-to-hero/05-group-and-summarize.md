# 05 — Group and summarize

[Previous](04-expressions-and-functions.md) · [Index](README.md) · [Next](06-joins-and-relationships.md)

An aggregate summarizes multiple input rows. Without GROUP BY, the whole filtered input is one group.

```sql
SELECT COUNT(*) AS products,
       MIN(price) AS cheapest,
       MAX(price) AS most_expensive,
       ROUND(AVG(price), 2) AS average_price,
       SUM(stock) AS units_in_stock
FROM products;
```

`COUNT(*)` counts rows. `COUNT(column)` counts non-NULL values. `COUNT(DISTINCT column)` counts distinct non-NULL values. Most aggregates ignore NULL inputs; `COUNT(*)` does not.

```sql
SELECT COUNT(*) AS customers, COUNT(city) AS known_cities
FROM customers; -- 6 and 5
```

With no input rows, COUNT returns 0, while SUM and AVG return NULL. Use `COALESCE(SUM(...), 0)` if zero is the correct meaning.

## GROUP BY

```sql
SELECT category, COUNT(*) AS product_count, ROUND(AVG(price), 2) AS avg_price
FROM products
GROUP BY category
ORDER BY category;
```

Each output row is now one category. A selected expression generally must be grouped or aggregated; PostgreSQL also recognizes some functional dependencies, such as other columns determined by a grouped table primary key. Group explicitly while learning.

```sql
SELECT city, COUNT(*) AS customers
FROM customers
GROUP BY city
ORDER BY customers DESC, city NULLS LAST;
```

All NULL cities form one group. That grouping behavior does not make `NULL = NULL` true.

## WHERE versus HAVING

```sql
SELECT category, COUNT(*) AS in_stock_products
FROM products
WHERE stock > 0
GROUP BY category
HAVING COUNT(*) >= 2
ORDER BY category;
```

WHERE removes rows **before** grouping. HAVING removes groups **after** aggregation. This returns Electronics and Stationery, each with two in-stock products.

## Conditional aggregation

```sql
SELECT COUNT(*) AS total,
       COUNT(*) FILTER (WHERE status = 'completed') AS completed,
       COUNT(*) FILTER (WHERE status = 'pending') AS pending
FROM orders;
-- 7, 4, 2
```

The portable CASE approach is `SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END)`. FILTER makes independent aggregate conditions readable.

## Subtotals

```sql
SELECT category, SUM(stock) AS stock, GROUPING(category) AS is_total
FROM products
GROUP BY ROLLUP(category)
ORDER BY GROUPING(category), category;
```

ROLLUP adds hierarchical subtotals and a grand total. `GROUPING(category) = 1` identifies a generated total row, distinguishing it from a real NULL category. `GROUPING SETS` selects particular group combinations; `CUBE` generates all combinations and can grow quickly.

**Checkpoint:** Count customers per city and keep only cities with at least two customers. Explain why COUNT(city) and COUNT(*) differ. Practice: Q7–Q9.
