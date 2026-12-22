@echo off
chcp 65001 >nul
cd /d "%~dp0.."
python -X utf8 tools\gemini_bilder.py --textdateien
start "" "docs\ui-neubau\GEMINI\zum_kopieren"
pause
