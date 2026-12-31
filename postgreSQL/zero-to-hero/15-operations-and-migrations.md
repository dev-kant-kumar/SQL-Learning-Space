# 15 — Imports, migrations, backups, and operations

[Previous](14-security-and-application-sql.md) · [Index](README.md) · [Next: practice](16-practice.md)

These are practical foundations, not a full DBA manual. Commands below assume an authorized local learning server. Replace connection details as needed and use only disposable practice databases for restore experiments.

## COPY and CSV

SQL `COPY` with a file path operates on the **database server's** filesystem and requires relevant privileges. psql's `\copy` streams through the **client**, using your machine's filesystem.

Run in **psql** from a writable directory:

```text
\copy (SELECT customer_id, name, email, city FROM learn_sql.customers ORDER BY customer_id) TO 'customers-export.csv' WITH (FORMAT csv, HEADER true)
```

For import, load a CSV into a staging table, inspect and validate it, then insert into target tables. This avoids mixing untrusted raw data with application data and gives you a place to report invalid rows. Agree on encoding, date formats, NULL representation, and column order. CSV headers do not automatically map arbitrary input column names to destination columns.

## Migrations

A migration is a versioned database change recorded in source control. A team migration system records what has already run. Do not silently edit a migration already applied in shared environments; add a new one.

For a large populated table, use an expand/backfill/enforce approach:

1. Add a new compatible nullable column.
2. Deploy application code that can handle old and new states.
3. Backfill old rows in bounded batches; monitor load and lock waits.
4. Validate constraints and enforce the new rule.
5. Remove obsolete behavior only after deployed clients no longer depend on it.

Ordinary DDL can acquire strong locks. `CREATE INDEX CONCURRENTLY` reduces blocking of writes but has extra costs, cannot run inside a transaction block, and can leave an invalid index after failure. Constraint validation and type changes also need planning. Rehearse using realistic data sizes and an explicit rollback/recovery plan.

## Backup and restore

**PowerShell**, assuming PostgreSQL client tools are on PATH:

```powershell
pg_dump -h localhost -U postgres -d sql_learning -Fc -f sql_learning.dump
createdb -h localhost -U postgres sql_learning_restore
pg_restore -h localhost -U postgres -d sql_learning_restore --no-owner --no-privileges --exit-on-error sql_learning.dump
```

Use a new, empty restore database. These commands do not overwrite the original database. A custom-format dump is restored with pg_restore; a plain SQL dump is restored with psql. Match tools to server compatibility requirements: pg_dump cannot dump a server newer than the tool's major version. Restoring into an older server is not generally guaranteed.

Logical per-database dumps do not include all cluster-wide objects such as role definitions. A complete operational strategy may need separate global-object handling, physical backups, and WAL archiving for point-in-time recovery.

**A backup is only useful if a restore succeeds.** Query row counts and reports in the restored database; test application behavior too. Record recovery point objectives (how much data loss is tolerable) and recovery time objectives (how long recovery may take). A replica is not a replacement for backups: accidental deletes can replicate.

## VACUUM and ANALYZE

- UPDATE/DELETE leave old row versions for MVCC.
- VACUUM reclaims space for reuse and supports transaction-ID maintenance; ordinary vacuum usually does not shrink the file back to the operating system.
- ANALYZE gathers statistics used by the planner.
- Autovacuum performs both automatically as needed; monitor it instead of disabling it.
- `VACUUM FULL` rewrites the table and takes a strong lock. It is not a routine “speed up my query” command.
- Long-running or idle-in-transaction sessions can retain snapshots and delay cleanup.

Example maintenance **outside a transaction block**:

```sql
VACUUM (ANALYZE) learn_sql.orders;
```

## Inspect activity

```sql
SELECT pid, state, wait_event_type, wait_event,
       now() - xact_start AS transaction_age
FROM pg_stat_activity
WHERE datname = current_database()
ORDER BY xact_start NULLS LAST;

SELECT relname, n_live_tup, n_dead_tup, last_autovacuum, last_analyze
FROM pg_stat_user_tables
WHERE schemaname = 'learn_sql';
```

Statistics can be estimates and visibility depends on your privileges. Inspect blockers with `pg_blocking_pids(pid)`; don't terminate sessions blindly. The optional `pg_stat_statements` extension aggregates query workload statistics and requires configuration before use.

## Partitioning and replication

Partitioning splits one logical table into child tables, often by date. It can help pruning and data lifecycle management when queries constrain the partition key. It does not automatically accelerate every query. There is planning/maintenance overhead, and partitioned-table unique constraints generally need to include partition-key columns.

Streaming physical replication copies the database's change stream to compatible replicas. Logical replication publishes selected table changes and has different schema/DDL considerations. Replicas can lag; a write followed immediately by a replica read may not see that write. Failover and application reconnection must be rehearsed.

**Checkpoint:** Export a CSV, restore a dump into a new database, and confirm completed revenue is still 4095. Explain why a replica cannot undo an accidental committed DELETE.
