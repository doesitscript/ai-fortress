# Complete Docker Uninstallation Script
# Run as Administrator

Write-Host "=== Docker Uninstallation ===" -ForegroundColor Cyan

# Check if Docker Desktop is installed
$dockerInstalled = Get-ItemProperty "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*" -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like "*Docker Desktop*" }

if ($dockerInstalled) {
    Write-Host "Docker Desktop found in registry. Please uninstall via:" -ForegroundColor Yellow
    Write-Host "Settings → Apps → Installed apps → Docker Desktop → Uninstall" -ForegroundColor White
} else {
    Write-Host "Docker Desktop not found in Windows registry" -ForegroundColor Green
}

# Stop Docker processes
Write-Host "`nStopping Docker processes..." -ForegroundColor Yellow
Get-Process -Name "*docker*" -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue

# Remove Docker Desktop directories
Write-Host "`nRemoving Docker Desktop files..." -ForegroundColor Yellow
$paths = @(
    "C:\Program Files\Docker",
    "$env:APPDATA\Docker",
    "$env:LOCALAPPDATA\Docker",
    "$env:USERPROFILE\.docker"
)

foreach ($path in $paths) {
    if (Test-Path $path) {
        Write-Host "Removing: $path" -ForegroundColor Gray
        Remove-Item $path -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# Clean Chocolatey package files
Write-Host "`nCleaning Chocolatey package files..." -ForegroundColor Yellow
$chocoPaths = @(
    "C:\ProgramData\chocolatey\lib\docker-desktop",
    "C:\ProgramData\chocolatey\lib-bkp\docker-desktop"
)

foreach ($path in $chocoPaths) {
    if (Test-Path $path) {
        Write-Host "Removing: $path" -ForegroundColor Gray
        Remove-Item $path -Recurse -Force -ErrorAction SilentlyContinue
    }
}

Write-Host "`n=== Docker Uninstallation Complete ===" -ForegroundColor Green
Write-Host "`nNote: If Docker is installed in WSL, run this in WSL:" -ForegroundColor Yellow
Write-Host "  sudo apt-get remove docker.io docker-compose -y" -ForegroundColor White



