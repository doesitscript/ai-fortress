# Diagnose Langfuse container issues
# Usage: .\diagnose-langfuse.ps1

Write-Host "=== Container Status ===" -ForegroundColor Cyan
docker ps --filter "name=langfuse" --format "table {{.Names}}\t{{.Status}}"

Write-Host "`n=== Resolved Environment Variables (from docker-compose config) ===" -ForegroundColor Cyan
docker compose config | Select-String -Pattern "langfuse:" -Context 0,35 | Select-String -Pattern "CLICKHOUSE|DATABASE|URL|KEY" 

Write-Host "`n=== Recent Logs (showing the error) ===" -ForegroundColor Cyan
docker compose logs langfuse --tail 30 | Select-String -Pattern "error|failed|scheme" -Context 2,2

Write-Host "`n=== ClickHouse Status ===" -ForegroundColor Cyan
docker ps --filter "name=clickhouse" --format "table {{.Names}}\t{{.Status}}"
docker compose logs clickhouse --tail 5

Write-Host "`n=== Postgres Status ===" -ForegroundColor Cyan
docker ps --filter "name=postgres" --format "table {{.Names}}\t{{.Status}}"

Write-Host "`n=== To follow logs in real-time: ===" -ForegroundColor Yellow
Write-Host "docker compose logs langfuse --follow" -ForegroundColor Green

Write-Host "`n=== Current Environment Values from .env ===" -ForegroundColor Cyan
Write-Host "CLICKHOUSE_URL: http://clickhouse:8123" -ForegroundColor White
Write-Host "CLICKHOUSE_USER: langfuse" -ForegroundColor White
Write-Host "CLICKHOUSE_PASSWORD: change_me_clickhouse" -ForegroundColor White
Write-Host "CLICKHOUSE_DATABASE: langfuse" -ForegroundColor White
Write-Host "DATABASE_URL: postgres://langfuse:change_me_postgres@postgres:5432/langfuse" -ForegroundColor White





