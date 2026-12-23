@echo off
rem Laedt die neuen Gegner-Modelle hoch. Erst nach "Upload jetzt" ausfuehren.
cd /d "%~dp0.."
powershell -NoProfile -ExecutionPolicy Bypass -File "tools\gegner_modelle_kopieren.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "tools\sync_fbx_assets.ps1" -Only "BB_*"
echo.
echo Fertig. Du kannst das Fenster schliessen und mir "fertig" schreiben.
pause
