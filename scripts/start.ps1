$ErrorActionPreference = "Stop"
Set-Location (Resolve-Path (Join-Path $PSScriptRoot ".."))
docker compose up --build --wait -d
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Host "Open http://localhost:8000"
