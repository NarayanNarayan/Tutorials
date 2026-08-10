<#
.SYNOPSIS
    Run a .cypher file against the tutorial container.

.EXAMPLE
    .\run-cypher.ps1 ..\01-basics\NodesAndLabels.cypher

.EXAMPLE
    .\run-cypher.ps1 ..\14-administration\UsersAndRoles.cypher -Database system

.NOTES
    Administration commands (CREATE DATABASE / CREATE USER / GRANT) must target
    the `system` database.
#>
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$File,

    [string]$Database = 'neo4j',
    [string]$Container = 'neo4j-tutorial',
    [string]$User = 'neo4j',
    [string]$Password = 'tutorialpass'
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path $File)) {
    Write-Error "no such file: $File"
    exit 1
}

$running = docker ps --format '{{.Names}}'
if ($running -notcontains $Container) {
    Write-Error "container '$Container' is not running - try: docker compose up -d"
    exit 1
}

Write-Host "==> $File (database: $Database)" -ForegroundColor Cyan

# -Raw keeps the file as a single string so multi-line statements survive the pipe.
Get-Content $File -Raw |
    docker exec -i $Container cypher-shell -u $User -p $Password -d $Database --format verbose
