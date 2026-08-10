# Run the TerminusDB CLI inside the tutorial container.
#
#   .\tdb.ps1 db list
#   .\tdb.ps1 doc get admin/example --type Film
#   .\tdb.ps1 --help
#
# The binary lives at /app/terminusdb/terminusdb and is NOT on $PATH inside
# the image, which is why this wrapper exists.

$ErrorActionPreference = 'Stop'

$container = if ($env:TERMINUSDB_CONTAINER) { $env:TERMINUSDB_CONTAINER } else { 'terminusdb-tutorial' }

$running = docker ps --format '{{.Names}}'
if ($running -notcontains $container) {
    Write-Error "Container '$container' is not running. Start it with: docker compose up -d"
    exit 1
}

& docker exec -i $container /app/terminusdb/terminusdb @args
exit $LASTEXITCODE
