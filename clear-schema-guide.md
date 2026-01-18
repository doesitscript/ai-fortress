# How to Clear PostgreSQL Schemas

## Method 1: Using the Shell Script (Recommended)

```powershell
# Copy script to container and run it
docker cp clear-postgres-schema.sh lf_postgres:/tmp/clear-schema.sh
docker exec lf_postgres bash /tmp/clear-schema.sh
docker compose restart langfuse
```

## Method 2: Direct SQL Command

```powershell
# Single command to drop and recreate schema
docker exec lf_postgres psql -U langfuse -d langfuse -c "DROP SCHEMA IF EXISTS public CASCADE; CREATE SCHEMA public; GRANT ALL ON SCHEMA public TO langfuse; GRANT ALL ON SCHEMA public TO public;"
```

## Method 3: Complete Volume Reset (Nuclear Option)

```powershell
# This removes ALL data including the database itself
docker compose down
docker volume rm ai-fortress_postgres_data
docker compose up -d
```

## Method 4: Using PowerShell Script

```powershell
.\reset-postgres-schema.ps1
```

## What Each Method Does

### Method 1 & 2: Schema Reset
- Drops the `public` schema and all tables/objects
- Creates a fresh `public` schema
- Grants permissions
- **Keeps**: Database, users, connections
- **Removes**: All tables, data, migrations

### Method 3: Complete Reset
- Removes the entire PostgreSQL data volume
- Creates a completely fresh database
- **Keeps**: Nothing - starts from scratch
- **Removes**: Everything including database initialization

## When to Use Each

- **Method 1/2**: When you want to keep the database but reset all tables (e.g., after schema changes, testing migrations)
- **Method 3**: When you want a completely fresh start (e.g., version upgrades, major issues)
- **Method 4**: Convenience wrapper for Method 1

## After Clearing Schema

After clearing, Langfuse will automatically:
1. Detect the empty schema
2. Run all 271 migrations from scratch
3. Recreate all tables and indexes
4. Initialize the database properly




