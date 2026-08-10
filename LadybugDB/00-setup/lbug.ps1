# Open the LadybugDB Cypher shell against the tutorial database.
#
#   .\lbug.ps1                     interactive shell
#   .\lbug.ps1 -r                  read-only
#   Get-Content script.cypher | .\lbug.ps1 -b -s
#
# Any extra arguments are passed straight through to `lbug`.
#
# Useful flags:
#   -b  no progress bar   -s  no query stats   -r  read-only
#   -m  output mode (box, csv, json, ...)

$ErrorActionPreference = 'Stop'

$container = if ($env:LADYBUG_CONTAINER) { $env:LADYBUG_CONTAINER } else { 'ladybugdb-tutorial' }
$db        = if ($env:LADYBUG_DB)        { $env:LADYBUG_DB }        else { '/data/tutorial.lbdb' }

$running = docker ps --format '{{.Names}}'
if ($running -notcontains $container) {
    Write-Error "Container '$container' is not running. Start it with: docker compose up -d"
    exit 1
}

& docker exec -it $container lbug $db @args
exit $LASTEXITCODE
