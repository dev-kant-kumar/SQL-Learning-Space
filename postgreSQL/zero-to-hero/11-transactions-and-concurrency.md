# 11 — Transactions, MVCC, and concurrency

[Previous](10-views-and-programming.md) · [Index](README.md) · [Next](12-indexes-and-query-plans.md)

A transaction makes several operations one unit. Either commit the intended unit or roll it back. Outside an explicit transaction, clients commonly run each statement in its own transaction (autocommit).

```sql
BEGIN;
UPDATE products SET price = 120 WHERE product_id = 1;
SAVEPOINT before_second_change;
UPDATE products SET price = 25 WHERE product_id = 2;
ROLLBACK TO SAVEPOINT before_second_change;
SELECT product_id, price FROM products WHERE product_id IN (1, 2);
ROLLBACK;
```

The SELECT sees 120 and 20. The final ROLLBACK undoes the first change too. After many SQL errors, a transaction is aborted: ROLLBACK, or roll back to an earlier savepoint, before continuing.

## ACID in practical terms

| Property | What it buys you |
| --- | --- |
| Atomicity | A transaction's writes succeed together or are undone |
| Consistency | Transactions must respect declared constraints; you still design correct business logic |
| Isolation | Rules governing what concurrent transactions can observe |
| Durability | A successfully committed write survives under the configured durability guarantees |

Durability does not mean protection against every hardware failure or deletion; backup and replication strategy still matters.

## MVCC and isolation

PostgreSQL uses multi-version concurrency control: readers see versions visible to a snapshot rather than simply blocking every writer. Writes and explicit locks can still block each other. Long transactions retain old versions and interfere with cleanup.

| Isolation level | PostgreSQL behavior to remember |
| --- | --- |
| READ UNCOMMITTED | Behaves as READ COMMITTED |
| READ COMMITTED (default) | Each command gets a new committed-data snapshot; two SELECTs may differ |
| REPEATABLE READ | Stable transaction snapshot; prevents phantom reads in PostgreSQL, but serialization anomalies remain possible |
| SERIALIZABLE | Committed transactions behave like some serial order; conflicts can abort a transaction |

See the official [transaction isolation reference](https://www.postgresql.org/docs/current/transaction-iso.html) for full guarantees and exceptions. Serializable is not “no failures”; applications must retry the **entire** transaction on serialization failure (`40001`), with bounded attempts/backoff. Deadlock errors (`40P01`) also commonly require retrying a transaction.

## Avoid read-modify-write races

Unsafe pattern: read stock 10 in application memory, subtract 1, then write 9. Two requests can both write 9, losing one decrement.

Use a conditional atomic update:

```sql
BEGIN;
UPDATE products
SET stock = stock - 2
WHERE product_id = 3 AND stock >= 2
RETURNING product_id, stock;
ROLLBACK;
```

One returned row means success; zero means no matching product or insufficient stock. Concurrent updates on the same row coordinate through PostgreSQL's locking. At higher isolation levels a conflicting update may require retrying the transaction.

## Row locking

```sql
BEGIN;
SELECT product_id, stock FROM products WHERE product_id = 3 FOR UPDATE;
-- Make dependent decisions/writes on this same connection.
ROLLBACK;
```

FOR UPDATE prevents conflicting row modifications/locks until transaction end. Ordinary snapshot SELECTs generally still read committed versions. For multi-row operations, acquire locks in a consistent order to reduce deadlocks. Do not wait on payment APIs or user input while holding locks.

`NOWAIT` fails immediately when the requested row lock cannot be acquired. `SKIP LOCKED` skips busy rows and is useful for work queues; its incomplete view is unsuitable for ordinary financial reporting.

## Try two sessions

Open two query windows connected to the same learning database. Follow [`sql/03-transaction-lab.sql`](sql/03-transaction-lab.sql) step by step. Run each labeled section in the correct session, not the whole file.

Second experiment: session A starts `BEGIN ISOLATION LEVEL REPEATABLE READ;` and reads a product. B updates that product and commits. A repeats its SELECT: it still sees its earlier snapshot. Finish A with ROLLBACK. Repeat with READ COMMITTED to observe the new committed value on A's next SELECT. If you commit a price change in this experiment, restore it deliberately afterward or use a fresh learning database.

**Checkpoint:** Explain why two application requests cannot safely calculate a new shared stock value from an unlocked old value. Demonstrate blocking and rollback in two sessions. Practice: Q21.
