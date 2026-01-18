# Check ai-fortress installation state
# Usage: .\check-state.ps1
# Other automations can use this to verify installation status

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$StateFile = Join-Path $ScriptDir ".ai-fortress-state.json"

if (-not (Test-Path $StateFile)) {
    Write-Host "ai-fortress is not installed (state file not found)" -ForegroundColor Red
    exit 1
}

$state = Get-Content $StateFile | ConvertFrom-Json

Write-Host "=== ai-fortress Installation State ===" -ForegroundColor Cyan
Write-Host "Installed: $($state.installed)" -ForegroundColor $(if ($state.installed) { "Green" } else { "Red" })
Write-Host "Installed at: $($state.installed_at)" -ForegroundColor White
Write-Host ""

Write-Host "Service Status:" -ForegroundColor Cyan
foreach ($service in $state.services.PSObject.Properties) {
    $status = $service.Value.status
    $color = if ($status -eq "running") { "Green" } else { "Red" }
    Write-Host "  $($service.Name): $status" -ForegroundColor $color
}

Write-Host ""
Write-Host "Endpoints:" -ForegroundColor Cyan
foreach ($endpoint in $state.endpoints.PSObject.Properties) {
    Write-Host "  $($endpoint.Name): $($endpoint.Value)" -ForegroundColor White
}

Write-Host ""
Write-Host "Configuration:" -ForegroundColor Cyan
foreach ($config in $state.configuration.PSObject.Properties) {
    $value = $config.Value
    $color = if ($value) { "Green" } else { "Yellow" }
    Write-Host "  $($config.Name): $value" -ForegroundColor $color
}

# Exit with appropriate code for automation
if ($state.installed) {
    exit 0
} else {
    exit 1
}

