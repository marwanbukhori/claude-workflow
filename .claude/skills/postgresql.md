# Skill: PostgreSQL

## When This Applies
Database schema design, queries, migrations, performance tuning, backup/recovery.

## Core Patterns
- Use migrations (never manual DDL in production)
- Every migration must be reversible (up + down)
- Foreign keys for referential integrity
- Indexes on columns used in WHERE, JOIN, ORDER BY
- Use JSONB for semi-structured data (not JSON — JSONB is indexed)
- Connection pooling (PgBouncer or built-in pool in ORM)
- Use transactions for multi-statement writes
- EXPLAIN ANALYZE before deploying complex queries

## Anti-Patterns
- SELECT * in application code (select only needed columns)
- Missing indexes on foreign key columns
- Using LIKE '%term%' without full-text search (kills performance)
- Storing files/blobs in database (use S3 + store URL)
- Not using prepared statements (SQL injection risk)
- Large transactions holding locks for extended periods
- Using SERIAL instead of GENERATED ALWAYS AS IDENTITY (modern PG)

## Gotchas
- NULL != NULL — use IS NULL, not = NULL
- VACUUM doesn't reclaim disk space (use VACUUM FULL, but it locks)
- pg_dump locks tables briefly — schedule during low traffic
- Connection limits: default is 100, may need tuning
- Partial indexes can dramatically improve specific query patterns
- UPSERT (INSERT ... ON CONFLICT) needs a unique constraint

## Testing Patterns
- Testcontainers for integration tests with real PostgreSQL
- Separate test database, not shared dev database
- Test migrations forward AND backward
- Load test critical queries with representative data volumes

## Security Considerations
- Use SCRAM-SHA-256 authentication (not MD5)
- Restrict pg_hba.conf to specific IPs/subnets
- Separate read-only users for reporting/analytics
- Enable audit logging (pgAudit extension)
- Encrypt connections with SSL

## Performance Notes
- Use EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT) for query analysis
- Composite indexes: column order matters (most selective first)
- VACUUM ANALYZE after bulk data loads
- Consider table partitioning for tables >100M rows
- Use read replicas for heavy read workloads

## Reference Commands
- `psql -h host -U user -d dbname` — connect
- `\dt` — list tables, `\d table` — describe table
- `\di` — list indexes
- `pg_dump -Fc dbname > backup.dump` — backup
- `pg_restore -d dbname backup.dump` — restore
