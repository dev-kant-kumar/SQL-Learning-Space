# 13 — PostgreSQL data types and search

[Previous](12-indexes-and-query-plans.md) · [Index](README.md) · [Next](14-security-and-application-sql.md)

## JSONB

Use relational columns for stable attributes, joins, and rules. Use JSONB for flexible optional metadata. `json` preserves the original text representation; `jsonb` stores a processed representation, supports useful indexing, and does not preserve whitespace, key order, or duplicate object keys.

```sql
SELECT name, metadata -> 'color' AS json_color,
       metadata ->> 'color' AS text_color
FROM products;

SELECT name FROM products
WHERE metadata @> '{"wireless": true}'::jsonb;

SELECT name FROM products
WHERE (metadata ->> 'warranty_months')::integer >= 12;
```

`->` returns JSON; `->>` returns text. `@>` tests containment. A missing key gives SQL NULL for these extraction operators. A JSON literal `null` and SQL NULL are different concepts. Enforce or validate JSON shapes before assuming every value can be cast to integer.

```sql
BEGIN;
UPDATE products
SET metadata = jsonb_set(metadata, '{color}', '"green"'::jsonb, true)
WHERE product_id = 1;
ROLLBACK;

CREATE INDEX products_metadata_gin_idx ON learn_sql.products USING gin (metadata);
```

Default JSONB GIN supports several operators; operator-class choices change support and size. An index on the whole JSON document does not automatically optimize every extracted-text expression.

## Arrays

```sql
SELECT ARRAY['sql', 'postgres']::text[] AS tags;
SELECT 'sql' = ANY(ARRAY['sql', 'postgres']) AS contains_sql;
SELECT unnest(ARRAY['sql', 'postgres']) AS tag;
```

Arrays are typed collections, usually 1-based in ordinary constructors. They suit compact attributes; a separate relation is better when elements need foreign keys, per-element attributes, or frequent independent updates.

## Ranges

```sql
SELECT daterange(DATE '2026-01-01', DATE '2026-02-01', '[)')
       @> DATE '2026-01-15' AS contains_date;

SELECT int4range(1, 5) && int4range(4, 8) AS overlaps;
```

`[)` means inclusive lower, exclusive upper. `@>` contains; `&&` overlaps. Range types model bookings and validity periods. GiST exclusion constraints can enforce non-overlap with appropriate operator classes; adding equality on another type may require the `btree_gist` extension. Cross-row booking rules deserve a constraint/locking design, not just an application pre-check.

## UUID, enum, domain, generated column

```sql
SELECT gen_random_uuid();

CREATE DOMAIN learn_sql.nonnegative_amount AS numeric(12,2)
CHECK (VALUE >= 0);

CREATE TYPE learn_sql.priority AS ENUM ('low', 'normal', 'high');

CREATE TABLE learn_sql.practice_lines (
    quantity integer NOT NULL CHECK (quantity > 0),
    unit_price numeric(10,2) NOT NULL CHECK (unit_price >= 0),
    total numeric(14,2) GENERATED ALWAYS AS (quantity * unit_price) STORED
);
```

UUIDs are useful identifiers but do not grant access control. The built-in `gen_random_uuid()` is available in the course's version baseline. A domain packages a type rule; a nullable domain value can still be NULL unless prohibited. Enums suit stable sets; frequent status changes can be easier with a lookup table. Stored generated columns derive a value under restrictions, including immutable expressions; they cannot calculate aggregates over other rows.

## Full-text search

```sql
SELECT name FROM products
WHERE to_tsvector('english', name)
      @@ plainto_tsquery('english', 'SQL book');

CREATE INDEX products_name_fts_idx ON learn_sql.products
USING gin (to_tsvector('english', name));
```

`tsvector` represents normalized searchable terms; `tsquery` represents a search expression; `@@` matches them. Use a consistent language configuration. `plainto_tsquery` handles ordinary text without requiring the user to write query operators. Full-text search is based on tokens/lexemes, not arbitrary substring matching. For typo/substring search, evaluate the optional `pg_trgm` extension and its indexes.

**Checkpoint:** Find wireless products using containment, extract a JSON text field, and explain whether customer IDs belong in an array or a junction table. Practice: Q23.
