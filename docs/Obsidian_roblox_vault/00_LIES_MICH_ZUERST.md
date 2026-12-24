---
type: moc
status: aktuell
beweisstufe: D
bereich: werkzeuge
tags: [moc, einstieg]
aliases: [Einstieg, Start]
quelle: CLAUDE.md, .claude/rules/scraptitan-laws.md, docs/KERN/STATUS.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# LIES MICH ZUERST

TL;DR: SCRAP TITAN ist ein Roblox-Spiel (Luau, Rojo, Windows): Spieler zerlegen einen Titan, tragen Schrott ins Dock, bauen aus. Dies ist der erste Griff jeder neuen Sitzung. Danach `docs/KERN/STATUS.md` lesen. Bei Widerspruch gewinnt der Code.

## Aktiver Auftrag
Kernauftrag "Von funktioniert zu Wow" (`docs/PROMPT_KERNAUFTRAG.md`): immer genau ein Bereich, aktuell Bereich 1 UI. Stand lebt in `docs/KERN/STATUS.md`. Landkarte: `docs/KERN/ORIENTIERUNG.md`. Plan dieses Vaults: [[00_Regeln]].

## Die 12 Gesetze und ihr Pruefbefehl (Quelle CLAUDE.md, Stufe D)
| Nr | Gesetz | Pruefung |
|---|---|---|
| 1 | `--!strict` in Zeile 1 jeder `.luau` unter `src/` | Test 2, Gate MISSING_STRICT |
| 2 | `rbxassetid://` nur in AsphaltPbrAssets und AsphaltAudioAssets | Test 3, Gate RBXASSETID_HITS |
| 3 | Trove nur ueber `Shared:WaitForChild("utils"):WaitForChild("Trove")` | Test 12 |
| 4 | Literales `%` in `string.format` als `%%` | Test 6 |
| 5 | Keine neuen aeusseren locals in `MainHud.init()`; Bloecke in `CombatVfxController` in `;(function(): () ... end)()` | nur Compiler, kein Test |
| 6 | Keine zirkulaeren requires (WorldBuilder ohne Gameplay-Services, DockTrophy ohne Salvage) | Test 4 |
| 7 | Kein `GetDescendants()` in RenderStepped/Heartbeat, VFX-Pools bis 24, `LightInfluence = 0`, jeder ProximityPrompt mit SecurityAudit | Tests 7, 8, 9, 11 (9 und 11 nur WorldBuilderService) |
| 8 | Keine Glyphen und keine Emojis in Spieltexten | Test 14 |
| 9 | Nur echte Schluessel aus `UiTheme.COLORS` | Test 13 |
| 10 | `SCHEMA_VERSION = 6` nie aendern | Test 5 |
| 11 | PowerShell 5.1 ohne `&&` und `||`; Schluessel nie ausgeben | Hand |
| 12 | Asset-Sync und Release-Gate vor jedem Abschluss | `tools/release_gate.ps1` |

Alle Pruefungen auf einmal: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/release_gate.ps1` (ca. 11 s, Ziel `[GATE PASSED]`). Zahlen: `docs/ZAHLEN.md`, nur per `lune run tools/docs_zahlen_schreiben.luau` erneuern.

## Die zehn wichtigsten Fallstricke (Buchstabe am Ende = [[Beweisstufe]])
1. Rojo muss in Studio verbunden sein (Plugins, Rojo, Connect), sonst zeigt Studio alten Code. Nach Skriptaenderung Play stoppen und neu starten. (B, 24.12.2026)
2. Schaden-Tests: `ForceField`, `Health`, `MaxHealth` im Client-Skript wirken nicht am Server. Schutz im Server-Kontext setzen. (B)
3. Studio-Mausklicks per MCP loesen `Activated` nicht aus. Fenster per Taste oeffnen: B Shop, M Karte, H Werkstatt, N Mehr, F Prompt. (B)
4. `ENEMY_ANIMATIONS` in den FeatureFlags bleibt `false`, Test 38 verlangt es. (C)
5. `tools/generate_obsidian_vault.ps1` nie ausfuehren, es loescht Notizen. (D)
6. `_archiv/` steht in `.gitignore`: Verschobenes verschwindet aus dem Git-Arbeitsbaum. Test 27 prueft tote Verweise in `docs/AGENT_HANDOFF.md`. (B)
7. Eine zweite Sitzung kann parallel im selben Repo arbeiten (Modelle). Fremde, nicht committete Dateien nicht anfassen. (B)
8. Foto-Vorher und Foto-Nachher vom gleichen Standpunkt, PC und Handy-Simulation. Bei K.o.-Spieler zeigt das Bild nur die Oberflaeche. (B)
9. `screen_capture` direkt nach Play-Start kann leer sein: erst 6 bis 7 Sekunden warten. (B)
10. Hochladen nur nach "Upload jetzt <Datei>", Place speichern nur nach "Speichere die Place", nichts veroeffentlichen. (D)

## Karte der Ordner
| Ordner | Inhalt |
|---|---|
| `10_Gehirn` | Regeln, Suchkarte [[Wenn_X_dann_Y]], Zeitleiste, Graph-Farben, alle Einstiege auf einer Seite: [[Gehirn_Uebersicht]] (Welle 9) |
| `11_Gesetze` | Die 12 Gesetze und die Fallstricke (fertig, Welle 1) |
| `12_Systeme` | 209 Systeme aus dem Code, Einstieg [[Systeme_Uebersicht]] (fertig, Welle 2) |
| `13_Remotes` | 95 Remotes mit Richtung, Einstieg [[Remotes_Uebersicht]] (fertig, Welle 2) |
| `14_Konfig` | 39 Konfig-Dateien mit Zahlen, Zeile und Schaltern, Einstieg [[Konfig_Uebersicht]] und [[Schalter_Atlas]] (fertig, Welle 3) |
| `15_Content` | 155 Inhalts-Notizen (Gegner, Bosse, Titanen, Zonen, Begleiter, Ereignisse, ...), Einstieg [[Content_Uebersicht]] (fertig, Welle 4) |
| `16_Fehler` | Fehler-Museum: Maengelliste ausgewertet, 12 Vorfaelle, Einstieg [[Fehler_Uebersicht]] (fertig, Welle 5) |
| `17_Entscheidungen` | Standardantworten und Entscheidungen des Nutzers, Einstieg [[Entscheidungen_Uebersicht]] (fertig, Welle 5) |
| `18_Roblox` | 17 aktuelle Roblox-Funktionen mit Quelle und Projektstand, Einstieg [[Roblox_Uebersicht]] (fertig, Welle 6) |
| `19_Rezepte` | 17 Rezepte (Gate, Studio-Pruefung, Fenster, Angriff, Remote, Modell ...), Einstieg [[Rezepte_Uebersicht]] (fertig, Welle 7) |
| `20_Karten` | 5 Canvas-Karten (Spielzug, Gesetze, Vault, Pruefweg, Roblox-Radar), Einstieg [[Karten_Uebersicht]] (fertig, Welle 8) |
| `23_Glossar` | 43 Begriffe, Einstieg [[Glossar_Uebersicht]] (fertig, Welle 7) |
| `21_Journal`, `22_Belege` | je Sitzung eine kurze Notiz; Stichproben, Blindtest und Pruefer je Welle |
| `90_Templates` | Vorlagen je Notiztyp |
| `05_Assets_Design`, `06`, `07` | Alter Bestand von Overhaul 64, nur zum Nachlesen |
| `08_Generiert`, `99_Archiv` | `08_Generiert` wird per Skript erzeugt (nie von Hand aendern); `99_Archiv` ist Ersetztes |

## Wenn X, dann lies Y
| Aufgabe | Lies |
|---|---|
| Neues Fenster | Skill `fenster-bauen`, Gesetze 5, 8, 9 |
| Neuer Gegner oder Angriff | Skill `angriff-bauen`, `EnemyService` |
| Neues Modell | Skill `modell-pipeline`, `docs/neubau-360/modelle/claude_design` |
| Aenderung im Spiel pruefen | Skill `studio-pruefung`, `vorher-nachher-foto` |
| Vor Abschluss | Skill `release-pruefung` |
| Alte Dateien aufraeumen | Skill `aufraeumen` |

Siehe auch: [[00_Dashboard]], [[Gesetze_Uebersicht]], [[Fallstricke]], [[Systemkarte]], [[06_Overhaul_Log]]
