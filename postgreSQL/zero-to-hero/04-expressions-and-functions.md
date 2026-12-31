# 04 — Expressions, types, and useful functions

[Previous](03-read-and-filter.md) · [Index](README.md) · [Next](05-group-and-summarize.md)

An expression produces a value: a column, literal, calculation, function call, or conditional result. A function transforms or computes values. You do not need to memorize the whole function catalog.

## Types worth learning first

| Type | Use | Watch for |
| --- | --- | --- |
| `integer`, `bigint` | Whole numbers and IDs | Finite ranges; choose capacity deliberately |
| `numeric(p,s)` | Exact decimals, monetary amounts | Precision `p`, fractional digits `s`; defined scale rounds input |
| `real`, `double precision` | Approximate scientific values | Binary approximation; avoid for exact currency |
| `text` | Variable-length text | Prefer unless a length limit is a business rule |
| `varchar(n)` | Text with a maximum length | No general speed advantage over text |
| `boolean` | True/false | Can be NULL without NOT NULL |
| `date` | Calendar date | No time or time zone |
| `timestamp` | Wall-clock date and time | Means `timestamp without time zone` |
| `timestamptz` | An instant | Display depends on session time zone |
| `interval` | Duration/calendar interval | A month is not a fixed number of seconds |
| `uuid` | UUID identifiers | Generation strategy is a separate choice |
| `jsonb` | Structured JSON data | No replacement for relational constraints |

`timestamptz` does not preserve the original zone name. Store a zone like `Asia/Kolkata` separately if the business needs it. For recurring local events, model local date/time and zone deliberately.

## Arithmetic and casts

```sql
SELECT 5 / 2 AS integer_division, 5.0 / 2 AS decimal_division;
-- 2 and 2.500000...

SELECT CAST('42' AS integer), '2026-02-01'::date;

SELECT name, ROUND(price * 1.18, 2) AS price_with_tax
FROM products;
```

`::type` is PostgreSQL's cast syntax; `CAST(... AS type)` is standard SQL. Invalid text-to-number casts raise errors. Avoid silently treating bad input as valid data.

```sql
SELECT 10.0 / NULLIF(0, 0) AS safe_ratio; -- NULL rather than division error
```

`NULLIF(a,b)` returns NULL if the values are equal. Choosing NULL instead of an error is a business decision, not always the correct policy.

## Text

```sql
SELECT name, UPPER(name), LOWER(email), LENGTH(name)
FROM customers;

SELECT TRIM('  SQL  '), REPLACE('learn SQL', 'SQL', 'PostgreSQL');
SELECT SUBSTRING('PostgreSQL' FROM 1 FOR 4); -- Post
SELECT name || ' <' || email || '>' AS contact FROM customers;
```

`||` concatenation propagates NULL. `concat()` ignores NULL arguments; `concat_ws()` also inserts a separator between non-NULL values.

## CASE and COALESCE

```sql
SELECT name, price,
       CASE
           WHEN price >= 1000 THEN 'premium'
           WHEN price >= 500 THEN 'midrange'
           ELSE 'budget'
       END AS price_band
FROM products;

SELECT name, COALESCE(city, 'Unknown') AS display_city
FROM customers;
```

CASE uses the first matching branch. `COALESCE` returns the first non-NULL argument. Displaying “Unknown” does not modify the stored NULL. Make CASE branches compatible in type.

## Dates and times

```sql
SELECT CURRENT_DATE, CURRENT_TIMESTAMP;
SELECT DATE '2026-01-10' + 7; -- 2026-01-17
SELECT TIMESTAMPTZ '2026-01-10 10:00+00' + INTERVAL '2 days';

SELECT order_id,
       ordered_at AT TIME ZONE 'Asia/Kolkata' AS india_local_time,
       EXTRACT(YEAR FROM ordered_at AT TIME ZONE 'UTC') AS utc_year,
       DATE_TRUNC('month', ordered_at AT TIME ZONE 'UTC') AS utc_month
FROM orders;
```

For `timestamptz`, `AT TIME ZONE` produces a local timestamp in the requested zone; for a timestamp without a zone, it interprets it in the supplied zone and produces an instant. These are opposite directions.

`CURRENT_TIMESTAMP` is the transaction start time. `clock_timestamp()` gives the changing wall-clock time. Use explicit boundaries when filtering; formatting with `to_char()` is usually for presentation.

**Checkpoint:** Return product name, uppercase category, price including 18% tax, and a label for zero stock. Replace missing cities only in the output. Practice: Q5–Q6.
