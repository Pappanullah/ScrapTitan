# Live-Abnahme Overhaul 74 (Stufe 0 von O75)

Stand: 2026-12-12, Studio-Playtest, 1 Spieler.

| Test | Methode | Ergebnis | Status |
|---|---|---|---|
| Live-Smoke | `AdminTestService.runCombatLoopSmokeTest` per temporärem Script | 36 Flags `O32..O74_SMOKE_PASS`, `true` | grün |
| Katapult, reine Physik (vorher) | Dwell-Start auf dem Pad | Abweichung 3 bis 40 Studs, Rückflug streift die Hub-Kante | verworfen |
| Katapult, geführter Flug | Gleiche Führungslogik wie `_guideFlight`, im Client ausgeführt | PitCenter, PitEast, RustCanyon, Return je 0,0 Studs, HP 100 | grün (Algorithmus) |
| Geführter Flug über den echten Remote-Pfad | `CombatVfxController` im Spiel | nicht gemessen (Rojo-Plugin war nicht verbunden) | offen |
| Zielwechsel per F-Prompt | Prompt von Hand drücken | nicht automatisierbar ohne sichtbares Fenster | offen, Nutzer |
| Frametimes | Studio im Hintergrund | ungültig (Fenster wird nicht gerendert) | offen, Nutzer |
| Zwei Spieler (Titan-Fenster, Assist, Duo) | braucht zweiten Client | nicht getestet | offen |

## Bekannte Befunde
- Steht man auf dem Pad, startet nach 0,6 s der Flug. Zum Zielwechsel muss man neben dem Pad stehen. Wird in Stufe 4 mit dem neuen Katapult-Modell gelöst (Wahlschalter abseits des Pads).
- HUD ist überladen und überlappt oben rechts. Siehe `docs/PLAN_O75.md`, Mängelliste.
