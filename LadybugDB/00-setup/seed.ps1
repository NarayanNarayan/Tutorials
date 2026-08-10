# Create the tutorial database and load the schema and data.
#
#   .\seed.ps1           create if missing, then load
#   .\seed.ps1 -Force    delete the database first, then rebuild
#
# Every other section assumes this has been run.

param([switch]$Force)

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $MyInvocation.MyCommand.Path)

$container = if ($env:LADYBUG_CONTAINER) { $env:LADYBUG_CONTAINER } else { 'ladybugdb-tutorial' }
$dbName    = if ($env:LBUG_FILE)         { $env:LBUG_FILE }         else { 'tutorial.lbdb' }
$db        = "/data/$dbName"

$running = docker ps --format '{{.Names}}'
if ($running -notcontains $container) {
    Write-Error "Container '$container' is not running. Start it with: docker compose up -d"
    exit 1
}

if ($Force) {
    Write-Host "Removing the existing database ..."
    # Explorer holds a handle on the database directory; stop it first.
    docker compose stop explorer 2>&1 | Out-Null
    Remove-Item -Recurse -Force ".\data\$dbName" -ErrorAction SilentlyContinue
    Remove-Item -Force ".\data\$dbName.wal" -ErrorAction SilentlyContinue
}

function Invoke-CypherFile($path) {
    Get-Content -Raw $path | docker exec -i $container lbug $db -b -s
}

Write-Host "Loading schema ..."
Invoke-CypherFile ".\dataset\schema.cypher" | Select-String -Pattern 'created|error'

Write-Host "Loading data ..."
Invoke-CypherFile ".\dataset\data.cypher" | Select-String -Pattern 'error'

Write-Host "Installing extensions (algo, fts, vector, json) ..."
"INSTALL algo; INSTALL fts; INSTALL vector; INSTALL json;" |
    docker exec -i $container lbug $db -b -s |
    Select-String -Pattern 'installed|error'

Write-Host ""
Write-Host "Row counts:"
@"
MATCH (p:Person)   RETURN 'Person'   AS node_table, count(*) AS n
UNION ALL MATCH (k:Package) RETURN 'Package' AS node_table, count(*) AS n
UNION ALL MATCH (c:Company) RETURN 'Company' AS node_table, count(*) AS n;
"@ | docker exec -i $container lbug $db -b -s

Write-Host ""
Write-Host "Done. Open the shell with:  .\lbug.ps1"
Write-Host "Explorer UI:                http://localhost:8000"
