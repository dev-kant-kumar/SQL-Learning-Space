# 12 — Indexes, plans, and pagination

[Previous](11-transactions-and-concurrency.md) · [Index](README.md) · [Next](13-postgresql-data-and-search.md)

An index is an extra structure that can help find rows or produce ordering without scanning/sorting all rows. It consumes disk and adds write/maintenance work. An index is useful only if it serves a real query pattern.

## Start with B-tree

```sql
CREATE INDEX orders_customer_time_idx
ON learn_sql.orders (customer_id, ordered_at DESC, order_id DESC);
```

This suits equality on customer followed by recent-order retrieval:

```sql
SELECT order_id, ordered_at FROM orders
WHERE customer_id = 1
ORDER BY ordered_at DESC, order_id DESC
LIMIT 10;
```

In a multicolumn B-tree, constraints on leading columns are generally most effective at narrowing the scanned range. Later columns may still help, and planner capabilities vary by version; don't treat “never useful without the first column” as an absolute rule. Design for actual filters and ordering.

Primary keys and UNIQUE constraints already create supporting unique indexes. Don't duplicate them. Foreign keys do not automatically create an index on the referencing side. Our order_items primary key `(order_id, product_id)` supports looking up an order's items, but a product-first lookup may benefit from a separate product_id index at larger scale.

## Other index patterns

```sql
-- Expression index: query must use a compatible expression.
CREATE INDEX customers_lower_email_idx ON learn_sql.customers (LOWER(email));

-- Partial index: only the pending subset.
CREATE INDEX orders_pending_time_idx ON learn_sql.orders (ordered_at, order_id)
WHERE status = 'pending';

-- Covering index: extra payload for possible index-only scans.
CREATE INDEX products_category_cover_idx ON learn_sql.products (category)
INCLUDE (name, price);
```

An index-only scan also depends on MVCC visibility information; INCLUDE does not guarantee no heap access. Partial-index predicates must be provably satisfied by the query, which can be difficult with generic parameterized plans.

| Method | Typical use |
| --- | --- |
| B-tree | Equality, ranges, ordered retrieval |
| GIN | JSONB containment, arrays, full-text search |
| GiST / SP-GiST | Suitable specialized operators, ranges, spatial/search structures |
| BRIN | Very large tables where physical ordering correlates with values |
| Hash | Equality; B-tree is usually the first option to evaluate |

## Read a plan

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id FROM orders WHERE customer_id = 1;
```

EXPLAIN estimates; EXPLAIN ANALYZE **executes**. On write statements it changes data and can fire triggers. Even an enclosing ROLLBACK cannot undo all external side effects or sequence consumption.

Read a plan from child nodes upward:

- **Seq Scan:** examine table rows. Often optimal for tiny tables or large result fractions.
- **Index Scan / Bitmap Scan:** use index information to locate rows.
- **Nested Loop / Hash Join / Merge Join:** alternative ways to combine inputs.
- **Sort / Aggregate:** ordering or summarizing work.
- Compare estimated `rows` against actual rows. Large errors can suggest stale statistics or correlated data the estimates miss.
- Actual per-node timing/rows are averaged over loops; inspect `loops` before judging repeated work.
- Buffer hits/read counts describe access, not a complete wall-clock explanation.

Costs are planner units, not milliseconds. Parent times include child work: don't simply sum all node times. A sequential scan of our seven orders is normal even with an index.

## A useful performance experiment

Create a separate temporary table so the fixture remains unchanged:

```sql
CREATE TEMP TABLE plan_lab AS
SELECT g AS id, g % 1000 AS customer_id, repeat('x', 60) AS payload
FROM generate_series(1, 100000) AS g;
ANALYZE plan_lab;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM plan_lab WHERE customer_id = 42;
CREATE INDEX ON plan_lab (customer_id);
ANALYZE plan_lab;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM plan_lab WHERE customer_id = 42;
```

Compare scan type and work. Do not promise a specific millisecond speedup: cache, hardware, row count, and selectivity matter. A temporary table exists only in its connection.

## Query improvements before tuning settings

1. Verify correct results and appropriate output grain.
2. Read only required rows and columns.
3. Avoid N+1 queries: fetching 100 orders then separately fetching each order's items causes 101 round trips. Fetch/batch deliberately.
4. Keep useful column comparisons index-friendly: a timestamp range often suits an ordinary timestamp index better than wrapping that column in a date conversion.
5. Inspect plans and statistics before adding indexes or changing server settings.

## Keyset pagination

For newest orders, use a composite cursor, not an increasingly large OFFSET:

```sql
-- Next page after the row with this timestamp and ID:
SELECT order_id, ordered_at FROM orders
WHERE (ordered_at, order_id) < (TIMESTAMPTZ '2026-03-01 08:00+00', 6)
ORDER BY ordered_at DESC, order_id DESC
LIMIT 2;
```

A suitable global index would start with `(ordered_at DESC, order_id DESC)`, whereas the earlier index targets customer-filtered pages. Cursor fields must be stable and have explicit NULL handling if nullable. Concurrent updates to sort keys can still move records; cursor pagination alone does not create a snapshot across requests.

**Checkpoint:** Explain why an index can slow writes, why a small table uses Seq Scan, and why an index on customer_id alone may still require sorting. Practice: Q22.
