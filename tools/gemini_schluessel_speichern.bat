@echo off
chcp 65001 >nul
title Gemini-Schluessel speichern
echo.
echo Fuege jetzt Deinen Gemini-Schluessel ein (Rechtsklick = einfuegen) und druecke ENTER.
echo Der Schluessel wird nur auf diesem PC gespeichert und nirgends angezeigt.
echo.
set /p KEY=Schluessel: 
if "%KEY%"=="" (echo Nichts eingegeben. Abbruch. & pause & exit /b 1)
setx GEMINI_API_KEY "%KEY%" >nul
echo.
echo Fertig! Schliesse dieses Fenster. Starte danach gemini_test.bat
pause
