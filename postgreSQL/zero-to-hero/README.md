# PostgreSQL: zero to confident practitioner

Learn in order. Each chapter explains the minimum theory needed, shows SQL, and ends with a checkpoint. You do not need to finish the advanced chapters before building useful applications.

This course covers the main SQL language and PostgreSQL skills used in application development, analysis, and everyday database work. PostgreSQL has additional specialist features; the final reference points you toward them. Reading alone does not establish production expertise: the exercises, concurrency experiments, and project are part of the course.

## How to study

1. Read one small section.
2. Type its query yourself. Predict the rows before running it.
3. Change one part and explain what changed.
4. Close the example and reproduce it from memory.
5. Do that chapter's checkpoint and the matching practice questions.

Spend roughly twice as much time writing queries as reading. Move forward when you can solve the checkpoint without copying; there is no deadline. Keep your own mistakes and corrected queries in a separate scratch file.

## Reading order

| Step | Chapter | You will be able to… |
| --- | --- | --- |
| 01 | [Start here](01-start-here.md) | Connect and distinguish SQL, PostgreSQL, and tools |
| 02 | [Practice database](02-practice-database.md) | Load and understand the shared dataset |
| 03 | [Read and filter](03-read-and-filter.md) | Select, filter, sort, and handle NULL |
| 04 | [Expressions and functions](04-expressions-and-functions.md) | Calculate and transform values |
| 05 | [Group and summarize](05-group-and-summarize.md) | Answer aggregate reporting questions |
| 06 | [Joins and relationships](06-joins-and-relationships.md) | Combine tables without incorrect totals |
| 07 | [Write and design data](07-write-and-design-data.md) | Use CRUD, constraints, keys, and normalization |
| 08 | [Subqueries, CTEs, and sets](08-subqueries-ctes-and-sets.md) | Break complex questions into smaller queries |
| 09 | [Window functions](09-window-functions.md) | Rank, compare, and calculate running totals |
| 10 | [Views and database programming](10-views-and-programming.md) | Reuse SQL and understand functions/triggers |
| 11 | [Transactions and concurrency](11-transactions-and-concurrency.md) | Preserve correctness with competing requests |
| 12 | [Indexes and query plans](12-indexes-and-query-plans.md) | Measure and improve query performance |
| 13 | [PostgreSQL data and search](13-postgresql-data-and-search.md) | Use JSONB, arrays, ranges, and text search |
| 14 | [Security and application SQL](14-security-and-application-sql.md) | Parameterize queries and manage permissions |
| 15 | [Operations and migrations](15-operations-and-migrations.md) | Import, migrate, back up, and monitor |
| 16 | [Practice](16-practice.md) | Solve progressively harder questions |
| 17 | [Answers](17-answers.md) | Check SQL and expected results |
| 18 | [Quick reference](18-quick-reference.md) | Revise syntax, errors, and next topics |
| 19 | [Capstone project](19-capstone-project.md) | Apply everything in a small order system |

## Files you run

- [`sql/01-setup.sql`](sql/01-setup.sql): creates and fills a dedicated `learn_sql` schema. Run once in a learning database. It stops if that schema exists.
- [`sql/02-check-data.sql`](sql/02-check-data.sql): verifies seed counts and report totals.
- [`sql/03-transaction-lab.sql`](sql/03-transaction-lab.sql): instructions for a two-session locking experiment.

All course examples assume `SET search_path TO learn_sql, public;` in the current connection. Reconnect? Run it again. GUI tabs may use separate connections.

Examples are independent unless explicitly stated. Many write examples use `ROLLBACK` so the seed stays unchanged. DDL examples in later chapters create extra objects: run them individually, once, in this learning database. Do not execute all Markdown code blocks as one script. Administrative shell commands and application examples are labeled separately.

## Milestones

- After 07: build a small CRUD database and explain every constraint.
- After 09: solve multi-table reporting questions and ranking problems.
- After 12: explain correctness under concurrency and inspect a query plan.
- After 15: connect an application safely and rehearse a restore.
- Finish by implementing [the project](19-capstone-project.md) without copying the answers.

## Documentation

The examples use established PostgreSQL syntax, with PostgreSQL 16+ as the course baseline. Run `SHOW server_version;` and use documentation for your installed major version when exploring additional features. No particular installed version is assumed.

These notes are original teaching examples. Official references for further detail: [tutorial](https://www.postgresql.org/docs/current/tutorial.html), [SQL language](https://www.postgresql.org/docs/current/sql.html), [SQL commands](https://www.postgresql.org/docs/current/sql-commands.html), and [psql](https://www.postgresql.org/docs/current/app-psql.html).
