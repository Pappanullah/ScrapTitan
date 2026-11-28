@echo off
setlocal
set "SCRIPT_DIR=%~dp0"
set "BLENDER_EXE="

where blender >nul 2>nul
if %errorlevel%==0 (
    set "BLENDER_EXE=blender"
) else (
    for /d %%D in ("C:\Program Files\Blender Foundation\Blender*") do (
        if exist "%%~D\blender.exe" set "BLENDER_EXE=%%~D\blender.exe"
    )
)

if "%BLENDER_EXE%"=="" (
    echo [FEHLER] Blender wurde nicht gefunden. Bitte Blender installieren oder zum PATH hinzufuegen.
    pause
    exit /b 1
)

echo [ScrapTitan] Starte Blender Export: "%BLENDER_EXE%"
"%BLENDER_EXE%" --background --python "%SCRIPT_DIR%generate_scrap_titan_assets.py"
if %errorlevel% neq 0 (
    echo [FEHLER] Blender-Export fehlgeschlagen.
    pause
    exit /b 1
)

echo [ScrapTitan] Fertig! Alle 8 FBX-Dateien liegen in "%SCRIPT_DIR%exports\".
pause
