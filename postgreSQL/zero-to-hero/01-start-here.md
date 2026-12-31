# 01 — Start here

[Course index](README.md) · [Next: practice database](02-practice-database.md)

## The six words you need first

| Word | Meaning | Example |
| --- | --- | --- |
| Database | A named collection of database objects | `sql_learning` |
| Schema | A namespace inside a database | `learn_sql` |
| Table | Rows with named, typed columns | `customers` |
| Row | One record | One customer |
| Column | One attribute | `email` |
| Query | A request written in SQL | Read customers in Delhi |

SQL is a language. PostgreSQL is a database server that understands its own SQL dialect. pgAdmin, psql, and editor extensions are clients that send commands to that server. Installing an editor extension alone does not create a database server.

A server can hold several databases. A connection selects one database. That database contains schemas, which contain tables and other objects. `learn_sql.customers` means the `customers` table in the `learn_sql` schema.

## Connect on Windows

If you already have a working PostgreSQL server, use it. Otherwise follow the [official Windows download and installer information](https://www.postgresql.org/download/windows/). Keep the credentials you choose during installation. Use a disposable database for this course.

In pgAdmin: connect to your server, create a database named `sql_learning`, select that database, then open Query Tool. Server connection details usually include host, port, username, password, and database. Local servers commonly use `localhost` and port `5432`; your installation may differ.

If the command-line client is installed and on PATH, run this in PowerShell:

```powershell
psql -h localhost -p 5432 -U postgres -d postgres
```

Inside **psql**, run these one at a time:

```sql
CREATE DATABASE sql_learning;
```

```text
\connect sql_learning
```

`CREATE DATABASE` requires permission and cannot run inside a transaction block. A hosted service may require creating databases through its dashboard instead.

Run this **SQL** in the learning database:

```sql
SELECT 'Hello, SQL!' AS message;
SELECT 2 + 3 AS result;
SELECT current_database(), current_user;
SHOW server_version;
```

The first two results are `Hello, SQL!` and `5`. `AS` gives an output column a readable name. You can calculate values without reading a table.

## Basic syntax

```sql
-- This is a single-line comment.
/* This comment
   spans lines. */
SELECT 'Dev' AS learner;
```

- A semicolon ends a statement. Use one consistently.
- SQL keywords are case-insensitive: `select` and `SELECT` work. Uppercase keywords improve scanning.
- Single quotes mean text: `'Delhi'`.
- Double quotes mean an exact identifier: `"CustomerName"`. Avoid mixed-case identifiers; use `customer_name`.
- Unquoted names fold to lowercase. `Customers` and `customers` refer to the same unquoted name.
- Whitespace and line breaks usually just improve readability.
- Rows have no guaranteed order without `ORDER BY`.

Useful **psql commands**, not SQL (no semicolon needed):

| Command | Purpose |
| --- | --- |
| `\l` | List databases |
| `\dn` | List schemas |
| `\dt learn_sql.*` | List the course tables |
| `\d learn_sql.customers` | Inspect a table |
| `\conninfo` | Show connection details |
| `\timing on` | Display elapsed time |
| `\q` | Quit |

In a GUI, use its database browser instead of entering backslash commands in a SQL editor.

## Troubleshooting

| Symptom | First check |
| --- | --- |
| `psql` not recognized | Install the client or add its `bin` directory to PATH; pgAdmin can still work |
| Connection refused | Server running? Correct host and port? |
| Password authentication failed | Correct role, password, server, and authentication configuration? |
| Database does not exist | Connect to an existing database first |
| Relation does not exist | Correct database, schema, spelling, and search path? |
| Query hangs at a prompt | Missing semicolon or closing quote? In psql, Ctrl+C cancels input |

**Checkpoint:** Explain the difference between a server, database, schema, and table. Run a query returning your name and the result of `12 * 3` with meaningful aliases.
