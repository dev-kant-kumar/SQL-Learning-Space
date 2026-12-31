# 07 — Write data and design tables

[Previous](06-joins-and-relationships.md) · [Index](README.md) · [Next](08-subqueries-ctes-and-sets.md)

CRUD means create, read, update, delete. `INSERT`, `SELECT`, `UPDATE`, and `DELETE` implement those operations. `CREATE TABLE` creates the structure; INSERT creates rows.

## INSERT and RETURNING

The following examples wrap writes in transactions and undo them. Chapter 11 explains transactions fully; for now, BEGIN starts a group and ROLLBACK undoes it.

```sql
BEGIN;
INSERT INTO customers (name, email, city)
VALUES ('Anika', 'anika@example.com', 'Jaipur')
RETURNING customer_id, name, joined_on;
ROLLBACK;
```

Always name inserted columns. Omitted columns use defaults or NULL when allowed. An identity generates an ID; do not calculate IDs with `MAX(id) + 1` because concurrent requests can choose the same number. Sequence/identity values can have gaps, including after rollback. Never depend on gapless IDs.

## UPDATE and DELETE

```sql
BEGIN;
SELECT * FROM products WHERE product_id = 1;
UPDATE products SET price = 110 WHERE product_id = 1
RETURNING product_id, name, price;
ROLLBACK;

BEGIN;
DELETE FROM customers WHERE customer_id = 6
RETURNING customer_id, name;
ROLLBACK;
```

Without WHERE, UPDATE or DELETE affects every qualifying row in the table. Preview the predicate with SELECT; inspect RETURNING and affected-row counts. A preview alone does not prevent a concurrent change between SELECT and UPDATE.

## UPSERT

```sql
BEGIN;
INSERT INTO customers (name, email, city)
VALUES ('Asha', 'asha@example.com', 'Jaipur')
ON CONFLICT (email) DO UPDATE
SET city = EXCLUDED.city
RETURNING customer_id, name, city;
ROLLBACK;
```

`EXCLUDED` is the proposed inserted row. Conflict targets need a suitable unique/exclusion arbiter; this example uses email's UNIQUE constraint. `DO NOTHING` skips conflicting rows. Upsert handles the conflict atomically; “SELECT then INSERT if absent” has a race.

`MERGE` can conditionally insert/update/delete from a source relation (available from PostgreSQL 15). Its concurrency guarantees differ from `ON CONFLICT`; prefer ON CONFLICT for a straightforward unique-key upsert and consult your version's MERGE reference for synchronization jobs.

## Constraints are executable rules

```sql
CREATE TABLE learn_sql.practice_accounts (
    account_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email text NOT NULL UNIQUE,
    balance numeric(12,2) NOT NULL DEFAULT 0 CHECK (balance >= 0),
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```

| Constraint | Enforces |
| --- | --- |
| PRIMARY KEY | Unique, non-NULL row identity; can cover multiple columns |
| FOREIGN KEY | Referenced row exists, unless NULL is allowed and used |
| NOT NULL | A value must exist |
| UNIQUE | No duplicate constrained key values |
| CHECK | A row condition cannot be false |
| DEFAULT | Value when omitted; not validation |

CHECK accepts unknown, so `CHECK (balance >= 0)` alone allows NULL; combine with NOT NULL. Ordinary UNIQUE permits multiple NULLs. PostgreSQL 15+ supports `UNIQUE NULLS NOT DISTINCT` when NULL must count as a duplicate. Text email uniqueness is ordinarily case-sensitive: decide and enforce a normalization policy.

A foreign key is not automatically indexed on its **referencing** columns. It references a suitable unique key on the other side. In our dataset, order-items' composite primary key also prevents the same product appearing twice in one order.

### Delete actions

- Default `NO ACTION`: reject a reference violation when the constraint is checked. A deferrable constraint can be checked later in the transaction.
- `RESTRICT`: reject the referenced deletion without deferring that check.
- `CASCADE`: delete dependent rows too. Our order-items disappear when their order is deleted.
- `SET NULL`: clear the reference; requires nullable columns.

Choose actions from business rules. Do not cascade-delete a customer's financial history just because it simplifies a demo.

## Relationships and normalization

- One-to-one: a foreign key with UNIQUE, such as one profile per customer.
- One-to-many: orders carry `customer_id`.
- Many-to-many: a junction table carries both references, such as order_items.

Practical normalization:

1. **1NF:** use a defined value per column, with identifiable rows. Avoid comma-separated product IDs that require string parsing for relationships.
2. **2NF:** non-key facts depend on the whole candidate key. In `(order_id, product_id)`, product name belongs in products, not repeated on each item merely to describe the current product.
3. **3NF:** non-key facts should not depend transitively on other non-key facts. Store customer city on customers, not copied onto every order as the current customer city.

Historical snapshots are deliberate exceptions: the purchase `unit_price` and shipping address at checkout are facts about the order. They must survive later changes to the product/customer. Denormalize deliberately, with an owner and a synchronization rule.

## ALTER TABLE and schema changes

Run once on the extra practice table:

```sql
ALTER TABLE learn_sql.practice_accounts ADD COLUMN nickname text;
ALTER TABLE learn_sql.practice_accounts RENAME COLUMN nickname TO display_name;
ALTER TABLE learn_sql.practice_accounts ALTER COLUMN balance SET DEFAULT 100;
ALTER TABLE learn_sql.practice_accounts
    ADD CONSTRAINT practice_email_nonempty CHECK (LENGTH(TRIM(email)) > 0);
```

`DELETE` removes selected rows. `TRUNCATE` removes all rows efficiently and takes strong locks; foreign keys and identity restart options need care. `DROP TABLE` removes the object itself. Avoid `CASCADE` on DROP unless you have inspected dependent objects. Most ordinary PostgreSQL DDL is transactional, but some commands are exceptions.

**Checkpoint:** Design authors, books, and book_authors. Enforce a nonnegative book price and unique author/book pairs. Explain every key and deletion rule. Practice: Q13–Q14.
