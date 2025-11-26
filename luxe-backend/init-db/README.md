# Database Initialization Scripts

This directory contains SQL scripts that run automatically when the PostgreSQL container starts for the first time.

## Script Execution Order

Scripts are executed in alphabetical order:
1. `01-init.sql` - Extensions and basic setup
2. `02-schema.sql` - Custom schema (if needed)
3. `03-seed.sql` - Initial data (if needed)

## Notes

- Scripts only run on **first container startup** (when volume is empty)
- If you need to re-run scripts, delete the volume: `docker-compose down -v`
- Scripts run as the PostgreSQL superuser
- Errors will prevent container from starting

## Custom Scripts

Add your custom initialization scripts here. Examples:

### Schema Creation
```sql
-- 02-schema.sql
CREATE SCHEMA IF NOT EXISTS hotel;
```

### Seed Data
```sql
-- 03-seed.sql
INSERT INTO hotels (name, address) VALUES ('Luxe Hotel', 'Hanoi, Vietnam');
```
