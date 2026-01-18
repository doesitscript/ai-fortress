# Query Notion table using MCP server
# Usage: .\query-notion-table.ps1 -Token "your-notion-token" -DatabaseId "database-id"

param(
    [Parameter(Mandatory=$true)]
    [string]$Token,
    
    [Parameter(Mandatory=$false)]
    [string]$DatabaseId,
    
    [Parameter(Mandatory=$false)]
    [string]$McpUrl = "http://127.0.0.1:7331/notion"
)

$headers = @{
    "Authorization" = "Bearer $Token"
    "Content-Type" = "application/json"
}

# First, list available tools/resources
Write-Host "Listing available MCP tools..." -ForegroundColor Cyan
$listToolsBody = @{
    jsonrpc = "2.0"
    id = 1
    method = "tools/list"
    params = @{}
} | ConvertTo-Json -Depth 10

try {
    $toolsResponse = Invoke-RestMethod -Uri $McpUrl -Method Post -Body $listToolsBody -ContentType "application/json" -Headers $headers
    Write-Host "Available tools:" -ForegroundColor Green
    $toolsResponse | ConvertTo-Json -Depth 10 | Write-Host
    
    # Try to query a database/table
    if ($DatabaseId) {
        Write-Host "`nQuerying database: $DatabaseId" -ForegroundColor Cyan
        
        # Try the notion_query_database tool
        $queryBody = @{
            jsonrpc = "2.0"
            id = 2
            method = "tools/call"
            params = @{
                name = "notion_query_database"
                arguments = @{
                    database_id = $DatabaseId
                }
            }
        } | ConvertTo-Json -Depth 10
        
        $queryResponse = Invoke-RestMethod -Uri $McpUrl -Method Post -Body $queryBody -ContentType "application/json" -Headers $headers
        Write-Host "`nQuery result:" -ForegroundColor Green
        $queryResponse | ConvertTo-Json -Depth 10 | Write-Host
    } else {
        Write-Host "`nNo database ID provided. To query a table, use:" -ForegroundColor Yellow
        Write-Host "  .\query-notion-table.ps1 -Token 'your-token' -DatabaseId 'database-id'" -ForegroundColor Yellow
    }
} catch {
    Write-Host "Error: $_" -ForegroundColor Red
    if ($_.Exception.Response) {
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $responseBody = $reader.ReadToEnd()
        Write-Host "Response: $responseBody" -ForegroundColor Red
    }
}





