# Kopiert die in Blender gebauten Gegner-Modelle als BB_<Name>.fbx nach assets\blender\exports (Quelle der Hochlade-Skripte).
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$src = Join-Path $root "assets\blender\bilderbuch"
$dst = Join-Path $root "assets\blender\exports"
$py = Get-Content (Join-Path $root "tools\referenzen\blender_gegner.py") -Raw -Encoding UTF8
$names = [regex]::Matches($py, '"(\w+)": \(\w+, [\d.]+\)') | ForEach-Object { $_.Groups[1].Value }
$n = 0
foreach ($name in $names) {
    $f = Join-Path $src "$name.fbx"
    if (Test-Path $f) { Copy-Item $f (Join-Path $dst "BB_$name.fbx") -Force; $n++ }
}
Write-Host "Kopiert: $n Modelle"
