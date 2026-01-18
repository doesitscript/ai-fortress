# Inspect Langfuse container environment and logs
# Usage: .\inspect-langfuse.ps1

Write-Host "=== Langfuse Container Status ===" -ForegroundColor Cyan
docker ps --filter "name=langfuse" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

Write-Host "`n=== Environment Variables ===" -ForegroundColor Cyan
docker exec langfuse env 2>$null | Where-Object { $_ -match "LANGFUSE|POSTGRES|CLICKHOUSE|DATABASE|NEXTAUTH|SALT" } | Sort-Object

Write-Host "`n=== Recent Logs (last 50 lines) ===" -ForegroundColor Cyan
docker compose logs langfuse --tail 50

Write-Host "`n=== To follow logs in real-time, run: ===" -ForegroundColor Yellow
Write-Host "docker compose logs langfuse --follow" -ForegroundColor Green

Write-Host "`n=== To see all environment variables: ===" -ForegroundColor Yellow
Write-Host "docker exec langfuse env" -ForegroundColor Green

Write-Host "`n=== To see specific variable (example): ===" -ForegroundColor Yellow
Write-Host "docker exec langfuse printenv DATABASE_URL" -ForegroundColor Green





