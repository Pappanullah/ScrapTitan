$ErrorActionPreference = "Stop"
$env:Path = "C:\Program Files\Git\cmd;$env:USERPROFILE\.aftman\bin;$env:USERPROFILE\.rokit\bin;$env:USERPROFILE\.cargo\bin;$env:Path"

$RepoRoot = Split-Path -Parent $PSScriptRoot
Set-Location $RepoRoot

Write-Host "[1/4] Syncing Asphalt textures & audio..."
$asphaltKey = [Environment]::GetEnvironmentVariable("ASPHALT_API_KEY", "User")
if (-not [string]::IsNullOrWhiteSpace($asphaltKey)) {
    $env:ASPHALT_API_KEY = $asphaltKey
    & asphalt sync cloud
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} else {
    Write-Warning "ASPHALT_API_KEY not set in User environment; skipping Asphalt cloud sync."
}

Write-Host "[2/4] Syncing Blender FBX models via Open Cloud..."
& powershell -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "sync_fbx_assets.ps1")
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "[3/4] Regenerating Obsidian Knowledge Vault..."
& powershell -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "generate_obsidian_vault.ps1")
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "[4/4] Running Release Gate..."
& powershell -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "release_gate.ps1")
exit $LASTEXITCODE
