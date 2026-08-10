# Create (or recreate) the `admin/example` database and load the tutorial dataset.
#
#   .\seed.ps1          create if missing, then load
#   .\seed.ps1 -Force   delete the database first, then recreate and load
#
# Safe to re-run. Every other section of the tutorial assumes this has been run.

param([switch]$Force)

$ErrorActionPreference = 'Stop'

$hostUrl = if ($env:TERMINUSDB_HOST) { $env:TERMINUSDB_HOST } else { 'http://localhost:6363' }
$db      = if ($env:TERMINUSDB_DB)   { $env:TERMINUSDB_DB }   else { 'admin/example' }
$here    = Split-Path -Parent $MyInvocation.MyCommand.Path

$user = 'admin'
$pass = 'root'
$pair = "$($user):$($pass)"
$b64  = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes($pair))
$headers = @{ Authorization = "Basic $b64" }

if ($Force) {
    Write-Host "Deleting $db (if it exists) ..."
    try { Invoke-RestMethod -Method Delete -Uri "$hostUrl/api/db/$db" -Headers $headers | Out-Null } catch {}
}

Write-Host "Creating $db ..."
$body = '{"label":"Film Example","comment":"TerminusDB tutorial dataset","schema":true}'
try {
    Invoke-RestMethod -Method Post -Uri "$hostUrl/api/db/$db" -Headers $headers `
        -ContentType 'application/json' -Body $body | Out-Null
    Write-Host "  created"
} catch {
    Write-Host "  already exists (continuing)"
}

Write-Host "Loading schema ..."
$schema = Get-Content -Raw "$here\dataset\schema.json"
Invoke-RestMethod -Method Post `
    -Uri "$hostUrl/api/document/$db`?graph_type=schema&author=tutorial&message=load%20schema&full_replace=true" `
    -Headers $headers -ContentType 'application/json' -Body $schema | Out-Null
Write-Host "  schema loaded"

Write-Host "Loading data ..."
$data = Get-Content -Raw "$here\dataset\data.json"
$ids = Invoke-RestMethod -Method Post `
    -Uri "$hostUrl/api/document/$db`?author=tutorial&message=load%20data" `
    -Headers $headers -ContentType 'application/json' -Body $data
Write-Host "  $($ids.Count) documents inserted"

Write-Host ""
Write-Host "Done. Try:"
Write-Host "  .\tdb.ps1 doc get $db --type Film --as-list"
