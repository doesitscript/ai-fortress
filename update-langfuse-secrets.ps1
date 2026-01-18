# Update Langfuse SALT and NEXTAUTH_SECRET with strong random values
# This script generates cryptographically strong values and updates .env

Write-Host "=== Generating Strong Langfuse Secrets ===" -ForegroundColor Cyan

# Generate strong SALT (32 bytes, base64 encoded)
$saltBytes = New-Object byte[] 32
[System.Security.Cryptography.RNGCryptoServiceProvider]::Create().GetBytes($saltBytes)
$strongSalt = [Convert]::ToBase64String($saltBytes)

# Generate strong NEXTAUTH_SECRET (32 bytes, base64 encoded)
$secretBytes = New-Object byte[] 32
[System.Security.Cryptography.RNGCryptoServiceProvider]::Create().GetBytes($secretBytes)
$strongSecret = [Convert]::ToBase64String($secretBytes)

Write-Host "`n=== Generated Values ===" -ForegroundColor Yellow
Write-Host "LANGFUSE_SALT=$strongSalt" -ForegroundColor Green
Write-Host "LANGFUSE_NEXTAUTH_SECRET=$strongSecret" -ForegroundColor Green

# Try to update .env if it exists
$envFile = ".env"
if (Test-Path $envFile) {
    Write-Host "`n=== Updating .env file ===" -ForegroundColor Cyan
    try {
        $content = Get-Content $envFile
        $newContent = @()
        foreach ($line in $content) {
            if ($line -match '^LANGFUSE_SALT=') {
                $newContent += "LANGFUSE_SALT=$strongSalt"
            } elseif ($line -match '^LANGFUSE_NEXTAUTH_SECRET=') {
                $newContent += "LANGFUSE_NEXTAUTH_SECRET=$strongSecret"
            } else {
                $newContent += $line
            }
        }
        $newContent | Set-Content $envFile
        Write-Host "Successfully updated .env file" -ForegroundColor Green
        Write-Host "`nRestarting Langfuse..." -ForegroundColor Yellow
        docker compose restart langfuse
    } catch {
        Write-Host "Could not automatically update .env file" -ForegroundColor Red
        Write-Host "Please manually update the values shown above" -ForegroundColor Yellow
    }
} else {
    Write-Host ".env file not found. Please create it with the values above." -ForegroundColor Yellow
}
