# 14 — Security and application SQL

[Previous](13-postgresql-data-and-search.md) · [Index](README.md) · [Next](15-operations-and-migrations.md)

## Bind values, don't concatenate input

Application query text should keep SQL structure separate from user values. In node-postgres, values use `$1`, `$2`, etc. These are driver parameters, not substitutions you can paste directly into an ordinary GUI query.

**Node.js example**, assuming an existing `pool` from the `pg` package:

```js
const result = await pool.query(
  `SELECT customer_id, name, email
   FROM learn_sql.customers
   WHERE email = $1`,
  [inputEmail],
);
```

Don't build SQL by inserting `inputEmail` into the query string. Parameters are for **values**, not identifiers or keywords. For user-selected sort columns/directions, map input to a small fixed allowlist of SQL fragments. Don't accept arbitrary SQL fragments from requests.

Parameterization prevents values being interpreted as SQL structure; authorization still decides which rows a caller can access. A valid query returning another user's order is still a security bug.

## Transactions must use one checked-out connection

**Node.js example**, assuming `pool` is configured and `productId`/`quantity` are validated:

```js
const client = await pool.connect();
try {
  await client.query('BEGIN');
  const result = await client.query(
    `UPDATE learn_sql.products
     SET stock = stock - $1
     WHERE product_id = $2 AND stock >= $1
     RETURNING product_id, stock`,
    [quantity, productId],
  );
  if (result.rowCount !== 1) throw new Error('Unavailable stock');
  // Insert the corresponding order and items using this client.
  await client.query('COMMIT');
} catch (error) {
  await client.query('ROLLBACK');
  throw error;
} finally {
  client.release();
}
```

Validate that quantity is a positive integer. This demonstrates transaction ownership, not a complete checkout implementation. A production wrapper should preserve the original error if rollback also fails and discard an unusable client according to the driver API.

Separate `pool.query('BEGIN')`, `pool.query('UPDATE ...')`, and `pool.query('COMMIT')` calls can use different connections. Always use one client for an entire transaction. Release it in finally. Avoid retaining clients during external HTTP calls.

See the existing [connection-pooling notes](../../notes/connection-pooling.md) for a longer treatment. Session state is especially important with transaction-mode external pooling: do not assume a session setting or temporary table follows every subsequent transaction.

## Roles and privileges

PostgreSQL roles can own objects, inherit membership, and optionally log in. Ownership and superuser rights are powerful; applications generally need a restricted role, not `postgres`.

**Administrative example:** run only as an authorized object owner/admin in the learning environment. These commands create a role once; they are not required for ordinary course queries.

```sql
CREATE ROLE sql_learning_reader NOLOGIN;
GRANT USAGE ON SCHEMA learn_sql TO sql_learning_reader;
GRANT SELECT ON ALL TABLES IN SCHEMA learn_sql TO sql_learning_reader;
ALTER DEFAULT PRIVILEGES IN SCHEMA learn_sql
GRANT SELECT ON TABLES TO sql_learning_reader;
```

Schema USAGE lets a role resolve objects but does not grant table SELECT. `ALTER DEFAULT PRIVILEGES` affects future objects created by the role whose defaults you change; it doesn't modify all creators globally. Grant membership separately to the intended login role. Do not put passwords in tracked files. Use environment configuration or a secret manager, and follow the provider's TLS verification requirements.

Writers need only the operations they actually perform. Sequence privileges may also be needed, depending on how generated defaults and sequences are used. Functions have their own EXECUTE permissions; review public/default privileges rather than assuming everything starts private.

## Row-level security (RLS)

RLS adds policies deciding which rows a role may see or write. It is useful for multi-tenant applications, but requires careful role and session design.

- `USING` filters accessible existing rows.
- `WITH CHECK` validates proposed new/updated rows.
- After enabling RLS, no applicable policy means ordinary access is denied by default.
- Superusers and BYPASSRLS roles bypass RLS. Table owners ordinarily bypass unless forced, subject to role capabilities.
- RLS supplements grants; it does not replace them.

Don't treat a freely user-settable `tenant_id` session setting as trusted identity. A real RLS design must derive tenant context from authenticated, controlled application behavior and test cross-tenant access with the actual runtime role.

## Store and expose only what you need

Our shop dataset intentionally has no password column. Real passwords require a dedicated password-hashing library in application code; do not store plaintext or reuse toy SQL examples as authentication design. Restrict logs and exports containing personal data. Use explicit column lists in API responses.

**Checkpoint:** Explain injection prevention versus authorization, and why transactions cannot hop between pool connections. Rewrite an interpolated email lookup as a parameterized query.
