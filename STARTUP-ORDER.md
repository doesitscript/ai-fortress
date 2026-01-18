# Docker Compose Startup Order & Best Practices

## Fixed Issues

1. **ClickHouse container name**: Fixed from `redis` → `lf_clickhouse`
2. **ClickHouse dependency**: Removed incorrect `depends_on: postgres` (ClickHouse is independent)
3. **LiteLLM dependency**: Added `depends_on: langfuse` (was missing)
4. **LiteLLM master key**: Removed trailing `/` from environment variable
5. **Health checks**: Added health checks to storage services for reliable startup
6. **Dependency conditions**: Upgraded to use `condition: service_healthy` for storage services

## Startup Order (Tiers)

### Tier 1: Storage Services (No Dependencies)
**Start these first - they are independent foundation services:**

1. **postgres** (`lf_postgres`)
   - PostgreSQL database for Langfuse
   - Health check: `pg_isready`
   - Port: Internal only

2. **redis** (`lf_redis`)
   - Redis cache for Langfuse
   - Health check: `redis-cli ping`
   - Port: Internal only

3. **clickhouse** (`lf_clickhouse`)
   - ClickHouse analytics database for Langfuse
   - Health check: HTTP ping to port 8123
   - Port: Internal only
   - **Note**: Previously had incorrect dependency on postgres - now independent

### Tier 2: Core Application
**Waits for all storage services to be healthy:**

4. **langfuse** (`langfuse`)
   - Main observability platform
   - Depends on: postgres (healthy), redis (healthy), clickhouse (healthy)
   - Port: 3000
   - **Critical**: Uses `condition: service_healthy` to ensure storage is ready

### Tier 3: Gateway Service
**Waits for Langfuse to start:**

5. **litellm** (`litellm`)
   - OpenAI-compatible API gateway
   - Depends on: langfuse (started)
   - Port: 4000
   - **Note**: Can start even if Langfuse isn't fully ready (uses `service_started`)

### Tier 4: Application Services
**Depend on gateway/core services:**

6. **openwebui** (`openwebui`)
   - Web UI for chat interface
   - Depends on: litellm (started)
   - Port: 8080

7. **notion-mcp-proxy** (`notion_mcp_proxy`)
   - MCP proxy for Notion API logging
   - Depends on: langfuse (started)
   - Port: 7331

### Tier 5: Optional Services

8. **ngrok** (`ngrok`)
   - Optional tunnel for LiteLLM
   - Depends on: litellm (started)
   - Port: Dynamic (via ngrok)
   - **Note**: Disabled by default (use `--profile ngrok`)

## Best Practices

### 1. Startup Command
```bash
# Start all services (respects dependencies automatically)
docker compose up -d

# Start only storage services first (for testing)
docker compose up -d postgres redis clickhouse

# Then start the rest
docker compose up -d
```

### 2. Health Checks
- Storage services have health checks that verify readiness
- Langfuse waits for storage services to be **healthy**, not just started
- This prevents connection errors during startup

### 3. Dependency Conditions
- `service_healthy`: Waits for health check to pass (used for storage → langfuse)
- `service_started`: Waits for container to start (used for app dependencies)

### 4. Troubleshooting Startup Issues

**If services fail to start:**
```bash
# Check service status
docker compose ps

# Check logs for specific service
docker compose logs postgres
docker compose logs redis
docker compose logs clickhouse
docker compose logs langfuse

# Verify health checks
docker inspect lf_postgres | grep -A 10 Health
docker inspect lf_redis | grep -A 10 Health
docker inspect lf_clickhouse | grep -A 10 Health
```

**Common issues:**
- Missing environment variables → Check `.env` file
- Port conflicts → Check if ports 3000, 4000, 8080, 7331 are in use
- Storage not ready → Wait for health checks to pass before starting dependent services

### 5. Safe Startup Sequence

For maximum reliability, start in phases:

```bash
# Phase 1: Storage (wait for health checks)
docker compose up -d postgres redis clickhouse
docker compose ps  # Verify all are healthy

# Phase 2: Core application
docker compose up -d langfuse
docker compose logs -f langfuse  # Monitor startup

# Phase 3: Gateway and apps
docker compose up -d litellm openwebui notion-mcp-proxy
```

## Anchor File for Automation

The installation script creates `.ai-fortress-state.json` which tracks:
- Installation status
- Service health
- Port mappings
- Configuration status

Other automations can check this file to verify the stack is ready before proceeding.

