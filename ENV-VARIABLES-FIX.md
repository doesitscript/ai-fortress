# Environment Variables Fix

## Problem
Langfuse was failing with error: `CLICKHOUSE_PASSWORD is not set` during migrations, even though the variable was defined in the `environment:` section.

## Root Cause
Docker Compose has two ways environment variables work:

1. **Compose file substitution** (for `${VAR}` in docker-compose.yml): Automatically reads from `.env` file in the same directory
2. **Container runtime environment**: Requires either:
   - Explicit `env_file:` directive, OR
   - Explicit `environment:` entries with `${VAR}` substitution

The issue was that while `${CLICKHOUSE_PASSWORD}` was being substituted in the compose file, the **container runtime** wasn't getting the actual environment variable value that Langfuse's migration script needed.

## Solution

### 1. Added `env_file: - .env` to services
This ensures the `.env` file is explicitly loaded into the container's runtime environment:

- ✅ **langfuse** - Now has `env_file: - .env` (critical for migrations)
- ✅ **litellm** - Added for consistency
- ✅ **openwebui** - Added for consistency  
- ✅ **notion-mcp-proxy** - Added for consistency

### 2. Fixed CLICKHOUSE_MIGRATION_URL
Changed from:
```yaml
CLICKHOUSE_MIGRATION_URL: clickhouse://clickhouse:9000
```

To:
```yaml
CLICKHOUSE_MIGRATION_URL: clickhouse://${CLICKHOUSE_USER}:${CLICKHOUSE_PASSWORD}@clickhouse:9000/${CLICKHOUSE_DB}
```

This ensures the migration connection string includes credentials.

## How It Works Now

1. **Compose file parsing**: Docker Compose reads `.env` and substitutes `${VAR}` in the compose file
2. **Container runtime**: `env_file: - .env` loads all variables from `.env` into the container's environment
3. **Explicit overrides**: `environment:` section can still override specific variables if needed

## Verification

To verify environment variables are loaded:

```bash
# Check if .env file exists
ls -la .env

# Verify variables are set in container
docker compose exec langfuse env | grep CLICKHOUSE

# Check compose config (shows substituted values)
docker compose config | grep CLICKHOUSE
```

## Important Notes

- The `.env` file must exist in the same directory as `docker-compose.yml`
- Variables in `.env` should not have quotes unless needed
- `env_file` loads variables into the container, but `${VAR}` substitution in compose file happens at parse time
- Both mechanisms work together: compose substitution for compose file values, `env_file` for container runtime

## Storage Services

Note: Storage services (postgres, redis, clickhouse) don't need `env_file` because:
- They use `${VAR}` substitution in the compose file (which works automatically)
- They don't run scripts that need runtime environment variables
- Their environment variables are set explicitly in the `environment:` section

