# Validate .env file and show missing/empty required variables
# Usage: .\validate-env.ps1

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$EnvFile = Join-Path $ScriptDir ".env"

Write-Host "=== .env File Validation ===" -ForegroundColor Cyan
Write-Host ""

if (-not (Test-Path $EnvFile)) {
    Write-Host "ERROR: .env file not found at: $EnvFile" -ForegroundColor Red
    Write-Host "Run .\install.ps1 to create it from .env.example" -ForegroundColor Yellow
    exit 1
}

# Load .env variables
$envVars = @{}
$emptyVars = @()
$missingVars = @()

Get-Content $EnvFile | ForEach-Object {
    if ($_ -match '^\s*([^#=]+)=(.*)$') {
        $key = $matches[1].Trim()
        $value = $matches[2].Trim()
        # Remove quotes if present
        if ($value -match '^"(.*)"$') { $value = $matches[1] }
        if ($value -match "^'(.*)'$") { $value = $matches[1] }
        $envVars[$key] = $value
        
        if ([string]::IsNullOrWhiteSpace($value) -or $value -match '^change_me') {
            $emptyVars += $key
        }
    }
}

# Required variables
$requiredVars = @(
    "POSTGRES_USER", "POSTGRES_PASSWORD", "POSTGRES_DB",
    "CLICKHOUSE_DB", "CLICKHOUSE_USER", "CLICKHOUSE_PASSWORD",
    "LANGFUSE_URL", "LANGFUSE_NEXTAUTH_SECRET", "ENCRYPTION_KEY", "LANGFUSE_SECRET_KEY",
    "LITELLM_MASTER_KEY", "OLLAMA_API_BASE"
)

Write-Host "Checking required variables..." -ForegroundColor Cyan
Write-Host ""

foreach ($var in $requiredVars) {
    if (-not $envVars.ContainsKey($var)) {
        $missingVars += $var
        Write-Host "✗ $var : MISSING" -ForegroundColor Red
    } elseif ($emptyVars -contains $var) {
        Write-Host "✗ $var : EMPTY or has default value" -ForegroundColor Yellow
    } else {
        $displayValue = if ($var -match "PASSWORD|SECRET|KEY") { "***" } else { $envVars[$var] }
        Write-Host "✓ $var : $displayValue" -ForegroundColor Green
    }
}

Write-Host ""
if ($missingVars.Count -gt 0 -or $emptyVars.Count -gt 0) {
    Write-Host "=== Issues Found ===" -ForegroundColor Red
    if ($missingVars.Count -gt 0) {
        Write-Host "Missing variables:" -ForegroundColor Yellow
        $missingVars | ForEach-Object { Write-Host "  - $_" -ForegroundColor Yellow }
    }
    if ($emptyVars.Count -gt 0) {
        Write-Host "Empty or default variables:" -ForegroundColor Yellow
        $emptyVars | ForEach-Object { Write-Host "  - $_" -ForegroundColor Yellow }
    }
    Write-Host ""
    Write-Host "Please edit .env file and set these values:" -ForegroundColor Cyan
    Write-Host "  $EnvFile" -ForegroundColor White
    exit 1
} else {
    Write-Host "✓ All required variables are set!" -ForegroundColor Green
    exit 0
}

