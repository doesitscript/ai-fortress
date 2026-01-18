# Fix common .env file issues
# Usage: .\fix-env.ps1

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$EnvFile = Join-Path $ScriptDir ".env"

Write-Host "=== Fixing .env File ===" -ForegroundColor Cyan
Write-Host ""

if (-not (Test-Path $EnvFile)) {
    Write-Host "ERROR: .env file not found" -ForegroundColor Red
    exit 1
}

# Read current .env
$content = Get-Content $EnvFile
$updated = $false
$newContent = @()

foreach ($line in $content) {
    $newLine = $line
    
    # Fix empty CLICKHOUSE_PASSWORD
    if ($line -match '^CLICKHOUSE_PASSWORD\s*=\s*$') {
        Write-Host "Fixing empty CLICKHOUSE_PASSWORD..." -ForegroundColor Yellow
        # Generate a random password
        $password = -join ((48..57) + (65..90) + (97..122) | Get-Random -Count 32 | ForEach-Object {[char]$_})
        $newLine = "CLICKHOUSE_PASSWORD=$password"
        $updated = $true
        Write-Host "  Set CLICKHOUSE_PASSWORD to: $password" -ForegroundColor Green
    }
    
    # Add ENCRYPTION_KEY if missing but LANGFUSE_SALT exists
    if ($line -match '^LANGFUSE_SALT\s*=\s*(.+)$' -and -not ($content | Select-String -Pattern '^ENCRYPTION_KEY\s*=')) {
        $saltValue = $matches[1]
        Write-Host "Adding ENCRYPTION_KEY from LANGFUSE_SALT..." -ForegroundColor Yellow
        $newContent += "ENCRYPTION_KEY=$saltValue"
        $updated = $true
        Write-Host "  Added ENCRYPTION_KEY" -ForegroundColor Green
    }
    
    $newContent += $newLine
}

if ($updated) {
    # Backup original
    $backupFile = "$EnvFile.backup.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    Copy-Item $EnvFile $backupFile
    Write-Host "Backed up original to: $backupFile" -ForegroundColor Cyan
    
    # Write updated content
    $newContent | Set-Content $EnvFile -Encoding UTF8
    Write-Host ""
    Write-Host ".env file updated!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Please review the changes and restart docker compose:" -ForegroundColor Yellow
    Write-Host "  docker compose down" -ForegroundColor White
    Write-Host "  docker compose up -d" -ForegroundColor White
} else {
    Write-Host "No issues found to fix." -ForegroundColor Green
}

