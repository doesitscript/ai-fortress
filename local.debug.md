
      "type": "sse",
      "url": "https://mcp.notion.com/sse

      docker compose up -d, your data will still be there.


      
PS C:\Users\joshc\develop\ai-fortress> docker compose up
Attaching to langfuse, lf_clickhouse, lf_postgres, lf_redis, litellm, notion_mcp_proxy, openwebui
lf_postgres  | 
lf_postgres  | PostgreSQL Database directory appears to contain a database; Skipping initialization
lf_postgres  |                                                                                                             
lf_postgres  | 2026-01-17 14:05:16.811 UTC [1] LOG:  starting PostgreSQL 16.11 on x86_64-pc-linux-musl, compiled by gcc (Alpine 15.2.0) 15.2.0, 64-bit
lf_postgres  | 2026-01-17 14:05:16.811 UTC [1] LOG:  listening on IPv4 address "0.0.0.0", port 5432
lf_postgres  | 2026-01-17 14:05:16.811 UTC [1] LOG:  listening on IPv6 address "::", port 5432                             
lf_postgres  | 2026-01-17 14:05:16.815 UTC [1] LOG:  listening on Unix socket "/var/run/postgresql/.s.PGSQL.5432"          
lf_postgres  | 2026-01-17 14:05:16.823 UTC [29] LOG:  database system was shut down at 2026-01-17 13:31:39 UTC             
lf_redis     | 1:C 17 Jan 2026 14:05:16.833 * oO0OoO0OoO0Oo Redis is starting oO0OoO0OoO0Oo
lf_redis     | 1:C 17 Jan 2026 14:05:16.834 * Redis version=7.4.7, bits=64, commit=00000000, modified=0, pid=1, just started                                                                                                                          
lf_redis     | 1:C 17 Jan 2026 14:05:16.834 * Configuration loaded
lf_redis     | 1:M 17 Jan 2026 14:05:16.834 * Increased maximum number of open files to 10032 (it was originally set to 1024).                                                                                                                        
lf_redis     | 1:M 17 Jan 2026 14:05:16.834 * monotonic clock: POSIX clock_gettime
lf_redis     | 1:M 17 Jan 2026 14:05:16.837 * Running mode=standalone, port=6379.                                          
lf_redis     | 1:M 17 Jan 2026 14:05:16.837 * Server initialized                                                           
lf_postgres  | 2026-01-17 14:05:16.837 UTC [1] LOG:  database system is ready to accept connections                        
lf_redis     | 1:M 17 Jan 2026 14:05:16.839 * Reading RDB base file on AOF loading...                                      
lf_redis     | 1:M 17 Jan 2026 14:05:16.840 * Loading RDB produced by version 7.4.7                                        
lf_redis     | 1:M 17 Jan 2026 14:05:16.840 * RDB age 62929 seconds                                                        
lf_redis     | 1:M 17 Jan 2026 14:05:16.840 * RDB memory usage when created 0.90 Mb                                        
lf_redis     | 1:M 17 Jan 2026 14:05:16.840 * RDB is base AOF                                                              
lf_redis     | 1:M 17 Jan 2026 14:05:16.840 * Done loading RDB, keys loaded: 0, keys expired: 0.                           
lf_redis     | 1:M 17 Jan 2026 14:05:16.840 * DB loaded from base file appendonly.aof.1.base.rdb: 0.002 seconds            
lf_redis     | 1:M 17 Jan 2026 14:05:16.840 * DB loaded from append only file: 0.002 seconds                               
lf_redis     | 1:M 17 Jan 2026 14:05:16.840 * Opening AOF incr file appendonly.aof.1.incr.aof on server start              
lf_redis     | 1:M 17 Jan 2026 14:05:16.840 * Ready to accept connections tcp                                              
notion_mcp_proxy  | notion mcp proxy listening on http://0.0.0.0:7331/notion                                               
notion_mcp_proxy  | forwarding to https://mcp.notion.com/mcp
notion_mcp_proxy  | logs -> /app/logs                                                                                      
openwebui         | Loading WEBUI_SECRET_KEY from file, not provided as an environment variable.                           
openwebui         | Loading WEBUI_SECRET_KEY from .webui_secret_key
lf_clickhouse     | /entrypoint.sh: create new user 'langfuse' instead 'default'                                           
lf_clickhouse     | ClickHouse Database directory appears to contain a database; Skipping initialization
lf_clickhouse     | Processing configuration file '/etc/clickhouse-server/config.xml'.                                     
lf_clickhouse     | Merging configuration file '/etc/clickhouse-server/config.d/docker_related_config.xml'.
lf_clickhouse     | Logging trace to /var/log/clickhouse-server/clickhouse-server.log                                      
lf_clickhouse     | Logging errors to /var/log/clickhouse-server/clickhouse-server.err.log
langfuse          | Script executed successfully.                                                                          
langfuse          | Prisma schema loaded from packages/shared/prisma/schema.prisma
langfuse          | Datasource "db": PostgreSQL database "langfuse", schema "public" at "postgres:5432"