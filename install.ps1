# ai-fortress Installation Script
# Creates .env from .env.example, validates configuration, installs docker-compose stack,
# and creates an anchor state file for other automations to reference

param(
    [switch]$SkipEnvCheck,
    [switch]$SkipDockerCompose
)

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$EnvFile = Join-Path $ScriptDir ".env"
$EnvExampleFile = Join-Path $ScriptDir ".env.example"
$StateFile = Join-Path $ScriptDir ".ai-fortress-state.json"

Write-Host "=== ai-fortress Installation ===" -ForegroundColor Cyan
Write-Host ""

# Step 1: Check/create .env file
if (-not (Test-Path $EnvFile)) {
    if (-not (Test-Path $EnvExampleFile)) {
        Write-Host "ERROR: .env.example not found. Cannot create .env file." -ForegroundColor Red
        exit 1
    }
    Write-Host "Creating .env from .env.example..." -ForegroundColor Yellow
    Copy-Item $EnvExampleFile $EnvFile
    Write-Host "✓ Created .env file. Please edit it with your configuration values." -ForegroundColor Green
    Write-Host ""
    Write-Host "IMPORTANT: Edit .env file before continuing, then run this script again." -ForegroundColor Yellow
    exit 0
}

# Step 2: Load and validate .env
Write-Host "Loading environment variables..." -ForegroundColor Cyan
$envVars = @{}
Get-Content $EnvFile | ForEach-Object {
    if ($_ -match '^\s*([^#=]+)=(.*)$') {
        $key = $matches[1].Trim()
        $value = $matches[2].Trim()
        if ($value -match '^"(.*)"$') { $value = $matches[1] }
        if ($value -match "^'(.*)'$") { $value = $matches[1] }
        $envVars[$key] = $value
    }
}

# Required variables
$requiredVars = @(
    "POSTGRES_USER", "POSTGRES_PASSWORD", "POSTGRES_DB",
    "CLICKHOUSE_DB", "CLICKHOUSE_USER", "CLICKHOUSE_PASSWORD",
    "LANGFUSE_URL", "LANGFUSE_NEXTAUTH_SECRET", "ENCRYPTION_KEY", "LANGFUSE_SECRET_KEY",
    "LITELLM_MASTER_KEY", "OLLAMA_API_BASE"
)

$missingVars = @()
$defaultVars = @()

foreach ($var in $requiredVars) {
    if (-not $envVars.ContainsKey($var) -or [string]::IsNullOrWhiteSpace($envVars[$var])) {
        $missingVars += $var
    } elseif ($envVars[$var] -match '^change_me') {
        $defaultVars += $var
    }
}

if ($missingVars.Count -gt 0) {
    Write-Host "ERROR: Missing required environment variables:" -ForegroundColor Red
    $missingVars | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
    exit 1
}

if ($defaultVars.Count -gt 0 -and -not $SkipEnvCheck) {
    Write-Host "WARNING: Some variables still have default 'change_me' values:" -ForegroundColor Yellow
    $defaultVars | ForEach-Object { Write-Host "  - $_" -ForegroundColor Yellow }
    Write-Host ""
    $response = Read-Host "Continue anyway? (y/N)"
    if ($response -ne 'y' -and $response -ne 'Y') {
        exit 0
    }
}

# Step 3: Check Docker
Write-Host "Checking Docker installation..." -ForegroundColor Cyan
try {
    $dockerVersion = docker --version 2>&1
    $dockerComposeVersion = docker compose version 2>&1
    Write-Host "✓ Docker: $dockerVersion" -ForegroundColor Green
    Write-Host "✓ Docker Compose: $dockerComposeVersion" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Docker or Docker Compose not found. Please install Docker Desktop." -ForegroundColor Red
    exit 1
}

# Step 4: Install docker-compose stack
if (-not $SkipDockerCompose) {
    Write-Host ""
    Write-Host "Starting docker-compose stack..." -ForegroundColor Cyan
    Push-Location $ScriptDir
    try {
        docker compose up -d
        if ($LASTEXITCODE -ne 0) {
            Write-Host "ERROR: docker compose up failed" -ForegroundColor Red
            exit 1
        }
        Write-Host "✓ Docker containers started" -ForegroundColor Green
        
        # Wait a moment for services to initialize
        Write-Host "Waiting for services to initialize..." -ForegroundColor Cyan
        Start-Sleep -Seconds 5
    } finally {
        Pop-Location
    }
} else {
    Write-Host "Skipping docker-compose (--SkipDockerCompose flag)" -ForegroundColor Yellow
}

# Step 5: Check service health
Write-Host ""
Write-Host "Checking service health..." -ForegroundColor Cyan
$services = @("lf_postgres", "lf_redis", "lf_clickhouse", "langfuse", "litellm", "openwebui", "notion_mcp_proxy")
$serviceStatus = @{}

foreach ($service in $services) {
    $container = docker ps --filter "name=$service" --format "{{.Names}}:{{.Status}}" 2>&1
    if ($container -match "$service:") {
        $status = ($container -split ':')[1]
        $serviceStatus[$service] = @{
            status = "running"
            details = $status
        }
        Write-Host "✓ $service : running" -ForegroundColor Green
    } else {
        $serviceStatus[$service] = @{
            status = "not_running"
            details = "Container not found"
        }
        Write-Host "✗ $service : not running" -ForegroundColor Red
    }
}

# Step 6: Create anchor state file
Write-Host ""
Write-Host "Creating anchor state file..." -ForegroundColor Cyan

$state = @{
    installed = $true
    installed_at = (Get-Date -Format "o")
    version = "1.0.0"
    services = $serviceStatus
    ports = @{
        langfuse = 3000
        litellm = 4000
        openwebui = 8080
        notion_mcp_proxy = 7331
    }
    endpoints = @{
        langfuse = $envVars["LANGFUSE_URL"]
        litellm = "http://localhost:4000/v1"
        openwebui = "http://localhost:8080"
        notion_mcp_proxy = "http://localhost:7331/notion"
    }
    configuration = @{
        has_postgres = $true
        has_clickhouse = $true
        has_redis = $true
        has_ollama = -not [string]::IsNullOrWhiteSpace($envVars["OLLAMA_API_BASE"])
        has_openai_key = -not [string]::IsNullOrWhiteSpace($envVars["OPENAI_API_KEY"])
        has_gemini_key = -not [string]::IsNullOrWhiteSpace($envVars["GEMINI_API_KEY"])
        has_anthropic_key = -not [string]::IsNullOrWhiteSpace($envVars["ANTHROPIC_API_KEY"])
        has_langfuse_keys = $envVars["LANGFUSE_SECRET_KEY"] -notmatch '^change_me'
    }
    paths = @{
        docker_compose = (Resolve-Path (Join-Path $ScriptDir "docker-compose.yml")).Path
        env_file = (Resolve-Path $EnvFile).Path
        state_file = (Resolve-Path $StateFile).Path
        logs_dir = (Resolve-Path (Join-Path $ScriptDir "logs")).Path
    }
}

$stateJson = $state | ConvertTo-Json -Depth 10
$stateJson | Out-File -FilePath $StateFile -Encoding UTF8

Write-Host "✓ Anchor state file created: $StateFile" -ForegroundColor Green
Write-Host ""

# Step 7: Summary
Write-Host "=== Installation Summary ===" -ForegroundColor Cyan
Write-Host "Anchor file: $StateFile" -ForegroundColor White
Write-Host "Services running: $($serviceStatus.Values | Where-Object { $_.status -eq 'running' } | Measure-Object | Select-Object -ExpandProperty Count) / $($services.Count)" -ForegroundColor White
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Open http://localhost:3000 to create Langfuse project" -ForegroundColor White
Write-Host "2. Add LANGFUSE_PUBLIC_KEY and LANGFUSE_SECRET_KEY to .env" -ForegroundColor White
Write-Host "3. Run: docker compose restart litellm" -ForegroundColor White
Write-Host ""
Write-Host "Other automations can check installation status by reading:" -ForegroundColor Cyan
Write-Host "  $StateFile" -ForegroundColor Green

