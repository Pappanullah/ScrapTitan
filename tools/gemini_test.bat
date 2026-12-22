@echo off
chcp 65001 >nul
title Gemini Test: 1 Bild
cd /d "%~dp0.."
python -X utf8 tools\gemini_bilder.py --test
echo.
echo Fenster darf jetzt zu. Bilder liegen in: docs\ui-neubau\04_ergebnisse\roh\musterspiel
pause
