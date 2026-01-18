# List remote Docker images and tags from Docker Hub
# Usage: .\list-remote-docker-images.ps1 [image-name]

param(
    [Parameter(Mandatory=$false)]
    [string]$ImageName = "langfuse/langfuse"
)

Write-Host "=== Listing Remote Docker Images ===" -ForegroundColor Cyan
Write-Host "Image: $ImageName" -ForegroundColor Yellow
Write-Host ""

# Split namespace/repo
$parts = $ImageName -split '/'
if ($parts.Length -eq 2) {
    $namespace = $parts[0]
    $repo = $parts[1]
} else {
    $namespace = "library"
    $repo = $ImageName
}

try {
    Write-Host "Fetching tags from Docker Hub..." -ForegroundColor Cyan
    $url = "https://hub.docker.com/v2/repositories/$namespace/$repo/tags?page_size=100"
    $response = Invoke-RestMethod -Uri $url
    
    Write-Host "`n=== Available Tags (showing first 30) ===" -ForegroundColor Green
    $response.results | Select-Object -First 30 name,last_updated,full_size | Format-Table -AutoSize
    
    Write-Host "`nTotal tags available: $($response.count)" -ForegroundColor Yellow
    Write-Host "Showing: $($response.results.Count) tags" -ForegroundColor Yellow
    
    if ($response.next) {
        Write-Host "`nNote: More tags available. Use pagination to see all." -ForegroundColor Yellow
    }
    
} catch {
    Write-Host "Error fetching tags: $_" -ForegroundColor Red
    Write-Host "`nAlternative: Visit https://hub.docker.com/r/$namespace/$repo/tags" -ForegroundColor Yellow
}

Write-Host "`n=== To search for other images ===" -ForegroundColor Cyan
Write-Host "docker search <image-name>" -ForegroundColor White



