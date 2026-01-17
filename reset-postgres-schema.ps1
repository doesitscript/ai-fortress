# Reset PostgreSQL schema completely
# This will drop all tables and let Langfuse recreate them

Write-Host "=== Resetting PostgreSQL Schema ===" -ForegroundColor Cyan

Write-Host "`n1. Stopping containers..." -ForegroundColor Yellow
docker compose stop langfuse

Write-Host "`n2. Dropping all tables in public schema..." -ForegroundColor Yellow
$sql = 'DROP SCHEMA IF EXISTS public CASCADE; CREATE SCHEMA public; GRANT ALL ON SCHEMA public TO langfuse; GRANT ALL ON SCHEMA public TO public;'
docker exec lf_postgres psql -U langfuse -d langfuse -c $sql 2>&1

Write-Host "`n3. Restarting Langfuse to run migrations..." -ForegroundColor Yellow
docker compose up -d langfuse

Write-Host "`n4. Waiting for migrations..." -ForegroundColor Yellow
Start-Sleep -Seconds 5

Write-Host "`n5. Checking Langfuse logs..." -ForegroundColor Yellow
docker compose logs langfuse --tail 30 | Select-String -Pattern "migration|error|P3005|schema" -Context 1,1

Write-Host "`n=== Done ===" -ForegroundColor Green
Write-Host "If you see P3005 errors, you may need to baseline:" -ForegroundColor Yellow
Write-Host "  docker exec langfuse npx prisma migrate resolve --applied <migration_name>" -ForegroundColor White

