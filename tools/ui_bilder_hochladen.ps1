# Doppelklick-Skript (ueber ui_bilder_hochladen.bat): laedt fertige UI-Bilder mit Asphalt hoch.
# Zeigt nie den Schluessel an. Quelle: docs\ui-neubau\05_fertig\*.png  Ziel: assets\asphalt\ui\
$ErrorActionPreference = "Stop"
$env:Path = "C:\Program Files\Git\cmd;$env:USERPROFILE\.aftman\bin;$env:USERPROFILE\.rokit\bin;$env:USERPROFILE\.cargo\bin;$env:Path"
Set-Location (Split-Path -Parent $PSScriptRoot)
$quelle = "docs\ui-neubau\05_fertig"
$ziel = "assets\asphalt\ui"
# nur, was in hochladen.txt steht (erzeugt von tools/ui_hochladen_liste.py)
$liste = Join-Path $quelle "hochladen.txt"
if (-not (Test-Path $liste)) { Write-Host "hochladen.txt fehlt. Es wurde nichts veraendert."; exit 1 }
$dateien = Get-Content $liste | Where-Object { $_ } | ForEach-Object { Get-Item (Join-Path $quelle $_) }
if (-not $dateien) { Write-Host "Keine Bilder in $quelle gefunden. Es gibt nichts hochzuladen."; exit 0 }
if ([string]::IsNullOrEmpty($env:ASPHALT_API_KEY)) {
    Write-Host "Der Asphalt-Schluessel ist auf diesem Rechner nicht gesetzt (Umgebungsvariable ASPHALT_API_KEY)."
    Write-Host "Sage Claude Bescheid, wie Du bisher hochgeladen hast. Es wurde nichts veraendert."
    exit 1
}
New-Item -ItemType Directory -Force -Path $ziel | Out-Null
foreach ($d in $dateien) { Copy-Item $d.FullName -Destination (Join-Path $ziel $d.Name) -Force }
Write-Host ("Kopiert: " + $dateien.Count + " Bilder nach " + $ziel)
Write-Host "Starte Upload (kann einige Minuten dauern) ..."
asphalt sync cloud
if ($LASTEXITCODE -ne 0) { Write-Host "Upload fehlgeschlagen (Code $LASTEXITCODE). Schreibe Claude: Upload fehlgeschlagen."; exit $LASTEXITCODE }
Write-Host "FERTIG. Schreibe Claude: Asphalt fertig."
