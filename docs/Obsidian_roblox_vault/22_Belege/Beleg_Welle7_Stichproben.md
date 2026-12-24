---
type: beleg
status: aktuell
beweisstufe: D
bereich: werkzeuge
tags: [beleg]
aliases: [Stichproben Welle 7]
quelle: .claude/skills/*/SKILL.md, CLAUDE.md, src/, tools/, tests/run_all.luau, Sitzung 24.12.2026
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Beleg: Stichproben Welle 7

TL;DR: Die 17 Rezepte folgen den Projekt-Skills in `.claude/skills/` und dem Code; die Glossar-Begriffe (37 zum Stand Welle 7, 43 nach Phase 5) stammen aus CLAUDE.md, dem Handoff und den Gesetzen. Alle genannten Namen, Funktionen und Dateien wurden einzeln gegen `src/` und `tools/` gesucht.

## Stichproben (alle gefunden)
1. `/smoketest` ist in `AdminTestService.luau:260` als Befehl behandelt; `SMOKE_PASS` steht in `AdminTestService.luau` und `DevConsoleService.luau`.
2. `/spawntitan` steht in `AdminTestService.luau:100`.
3. `QAOpenModal` wird in `DevConsoleWindow.luau:514-516` gesetzt.
4. `AttackFx.burst` (Zeile 30), `AttackFx.projectile` (95), `AttackFx.windupOffset` (152) in `AttackFx.luau`; `windupOffset` wird in `EnemyService.luau:579` benutzt.
5. `SecurityAudit.createLimiter` (35), `isValidFiniteNumber` (51), `isValidString` (71), `isAlive` (81), `isWithinDistance` (94) in `SecurityAudit.luau`.
6. `REMOTE_NAMES` in `Remotes.luau:499`, `Remotes.initServer` ab 599, Schleife `for _, name in ipairs(REMOTE_NAMES)` bei 610.
7. `CatapultCyclePrompt` mit `isAlive`, `isWithinDistance(..., 16, "CatapultCycle")` und Limiter in `CatapultService.luau:355-395`.
8. `FeatureFlags.luau`: 9 Schalter stehen auf `false` (SERVER_BOUNTY, TITAN_MUTATORS, ACID_RISE, GADGETS, WORLD_EVENTS, TRADE, SEASON_PASS, DOCK_DEFENSE und ENEMY_ANIMATIONS); `tests/run_all.luau:2460` verlangt `ENEMY_ANIMATIONS = false`.
9. `tools/sync_all.ps1`, `tools/sync_fbx_assets.ps1`, `tools/datei_inventar.py` (`--refs`) und `src/shared/config/Unlocks.luau` existieren.
10. `KeepTexture` in `ArtDirectionService.luau:156`, `MESH_GLOW` in `EnemyService.luau:136`, `enemy_spawn` in `DevConsoleWindow.luau:402`.
11. `SCHEMA_VERSION`-Schluessel `Player_<UserId>` in `DataService.luau:371`; Rangliste benutzt `ScrapTitan_TitanRank_v1` und `titanCount` (Quelle `docs/ui-neubau/RANGLISTE.md`).
12. Die Rezept-Schritte der Skills (release-pruefung, studio-pruefung, angriff-bauen, fenster-bauen, vorher-nachher-foto, wow-erster-blick, aufraeumen, pruefer-rollen, modell-pipeline) wurden Zeile fuer Zeile mit den SKILL.md-Dateien verglichen.

## Grenzen
- Die Rezepte wurden nicht neu im Spiel durchgespielt (Stufe D). Der Smoketest-Wert (40 PASS) stammt aus `docs/AGENT_HANDOFF.md`; das Skill nennt noch 37.
- Das Pruefskript `tools/vault/pruefen.luau` existiert noch nicht (Ja des Nutzers fehlt); das Rezept nennt es nur als geplant.
- Das Glossar enthaelt nur Begriffe, die in den Quellen definiert sind. Eigene Deutungen wurden weggelassen.

Siehe auch: [[Rezepte_Uebersicht]], [[Glossar_Uebersicht]], [[Beleg_Welle6_Stichproben]], [[Beleg_Welle5_Stichproben]], [[00_Regeln]], [[00_Dashboard]]
