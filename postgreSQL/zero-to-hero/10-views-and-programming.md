# 10 — Views, functions, procedures, and triggers

[Previous](09-window-functions.md) · [Index](README.md) · [Next](11-transactions-and-concurrency.md)

Run the object-creation examples once. They add course objects without changing seed rows.

## View: a named query

```sql
CREATE VIEW learn_sql.order_totals AS
SELECT o.order_id, o.customer_id, o.status, o.ordered_at,
       COALESCE(SUM(i.quantity * i.unit_price), 0) AS total
FROM learn_sql.orders o
LEFT JOIN learn_sql.order_items i USING (order_id)
GROUP BY o.order_id;

SELECT * FROM learn_sql.order_totals
WHERE status = 'completed' ORDER BY order_id;
```

A regular view stores its query definition, not a cached result. Base-table changes are reflected when queried. Simple views can be updatable; an aggregated view like this generally is not automatically updatable. A view is not inherently faster or a sufficient security boundary in every configuration.

## Materialized view: a stored result

```sql
CREATE MATERIALIZED VIEW learn_sql.category_revenue AS
SELECT p.category, SUM(i.quantity * i.unit_price) AS revenue
FROM learn_sql.products p
JOIN learn_sql.order_items i USING (product_id)
JOIN learn_sql.orders o USING (order_id)
WHERE o.status = 'completed'
GROUP BY p.category;

REFRESH MATERIALIZED VIEW learn_sql.category_revenue;
```

The result becomes stale until refreshed. `REFRESH ... CONCURRENTLY` has prerequisites, including a suitable unique index and an already populated view. Decide acceptable staleness before caching reports.

## SQL function

```sql
CREATE FUNCTION learn_sql.customer_completed_spend(p_customer_id integer)
RETURNS numeric
LANGUAGE sql
STABLE
AS $$
    SELECT COALESCE(SUM(i.quantity * i.unit_price), 0)
    FROM learn_sql.orders o
    JOIN learn_sql.order_items i USING (order_id)
    WHERE o.customer_id = p_customer_id AND o.status = 'completed';
$$;

SELECT learn_sql.customer_completed_spend(2); -- 2085.00
```

`$$ ... $$` quotes the function body without escaping every single quote. Volatility classifications are promises to the optimizer: IMMUTABLE for same result forever for the same inputs, STABLE for statement-stable behavior, VOLATILE for results/side effects that may vary. A function reading changing table data must not be labeled IMMUTABLE.

## PL/pgSQL and triggers

PL/pgSQL adds variables, branches, loops, and exceptions. Prefer set-based SQL when it expresses the operation clearly; loops often add unnecessary work.

```sql
CREATE TABLE learn_sql.practice_notes (
    note_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    body text NOT NULL,
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE FUNCTION learn_sql.touch_note()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    NEW.updated_at := clock_timestamp();
    RETURN NEW;
END;
$$;

CREATE TRIGGER practice_notes_touch
BEFORE UPDATE ON learn_sql.practice_notes
FOR EACH ROW EXECUTE FUNCTION learn_sql.touch_note();
```

`NEW` is the proposed row in this update trigger. Row triggers run once per affected row; statement triggers run once per statement. Prefer constraints for ordinary integrity rules. Triggers create implicit behavior, so document and test them carefully.

A **procedure** is invoked with CALL; a function participates in expressions or SELECT. Procedures can manage transactions only in permitted invocation contexts; functions cannot independently COMMIT. Keep transaction ownership explicit in application designs.

Avoid dynamic SQL until needed. In PL/pgSQL, bind data with `EXECUTE ... USING` and quote identifiers using `format('%I', identifier)`. Privileged SECURITY DEFINER functions need a carefully controlled search_path and tightly reviewed permissions.

**Checkpoint:** Explain view versus materialized view. Write a function returning the number of orders for one customer. Identify one rule that belongs in a CHECK constraint rather than a trigger.
