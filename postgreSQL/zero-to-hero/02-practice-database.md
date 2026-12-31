# 02 — One database for the entire course

[Previous](01-start-here.md) · [Course index](README.md) · [Next](03-read-and-filter.md)

We will study a small shop: customers place orders; orders contain products. Fixed dates and amounts make answers reproducible.

## Load the dataset

Connect to `sql_learning`. In pgAdmin, open [`sql/01-setup.sql`](sql/01-setup.sql) with Query Tool and execute the file. In **psql**, from the repository root:

```text
\i 'postgreSQL/zero-to-hero/sql/01-setup.sql'
\i 'postgreSQL/zero-to-hero/sql/02-check-data.sql'
```

You can also use **PowerShell** from the repository root:

```powershell
psql -h localhost -U postgres -d sql_learning -v ON_ERROR_STOP=1 -f "postgreSQL/zero-to-hero/sql/01-setup.sql"
psql -h localhost -U postgres -d sql_learning -v ON_ERROR_STOP=1 -f "postgreSQL/zero-to-hero/sql/02-check-data.sql"
```

The setup creates only a new `learn_sql` schema and its objects. It does not delete existing objects. If the schema already exists, setup fails rather than replacing your work. If a GUI leaves the failed transaction open, execute `ROLLBACK;`.

To start over, create another empty learning database and run setup there. This avoids deleting anything you may want to keep.

## Relationships

```mermaid
erDiagram
    customers ||--o{ orders : places
    orders ||--o{ order_items : contains
    products ||--o{ order_items : appears_in
    employees o|--o{ employees : manages
```

`customers` → `orders` is one-to-many: a customer can have many orders. `orders` ↔ `products` is many-to-many, represented by `order_items`. Employees exist separately for self-join and recursion exercises.

| Table | Important columns | Seed rows |
| --- | --- | ---: |
| `customers` | `customer_id`, `name`, `email`, nullable `city` | 6 |
| `products` | `product_id`, `name`, `category`, `price`, `stock`, `metadata` | 6 |
| `orders` | `order_id`, `customer_id`, `status`, `ordered_at` | 7 |
| `order_items` | `order_id`, `product_id`, `quantity`, `unit_price` | 10 |
| `employees` | `employee_id`, `name`, nullable `manager_id`, `salary` | 5 |

You do not need to understand every setup statement yet. Read the data first; chapter 07 explains the table definitions.

## Session setup

```sql
SET search_path TO learn_sql, public;
SET TIME ZONE 'UTC';
SELECT * FROM customers ORDER BY customer_id;
```

Expected customers:

| ID | Name | City |
| ---: | --- | --- |
| 1 | Asha | Delhi |
| 2 | Ravi | Mumbai |
| 3 | Meera | Delhi |
| 4 | Kabir | NULL |
| 5 | Zoya | Pune |
| 6 | Dev | Bengaluru |

`NULL` is a missing or unknown value, not the text `'NULL'`.

## Rules for reports

- Order total = `SUM(quantity * unit_price)` from `order_items`.
- `unit_price` records the price at purchase time. A later product price change must not rewrite old sales.
- Revenue in this course means **completed orders only**, excluding pending and cancelled orders.
- The dataset's currency is INR; no conversion is involved.
- Expected seed revenue: **4095.00** across **4** completed orders.
- Customer 6 has no orders. Product 6 has never sold. These rows reveal join mistakes.
- Dates are in January–March 2026. Use explicit date ranges, not “this month,” for reproducible practice.

**Checkpoint:** Inspect every table. Find the customer with no orders, an order with multiple line items, and a product with no line items by reading the rows. Later you will query all three.
