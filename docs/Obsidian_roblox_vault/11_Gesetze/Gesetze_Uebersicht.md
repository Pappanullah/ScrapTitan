---
type: moc
status: aktuell
beweisstufe: C
bereich: werkzeuge
tags: [moc, gesetz]
aliases: [Gesetze]
quelle: CLAUDE.md, .claude/rules/scraptitan-laws.md, tests/run_all.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gesetze Uebersicht

TL;DR: Die 12 unverhandelbaren Gesetze von SCRAP TITAN mit Pruefweg. Ein Verstoss wird vor Abschluss behoben. Zusaetzlich siehe [[Fallstricke]]. Einstieg: [[00_LIES_MICH_ZUERST]].

| Nr | Gesetz | Kern | Beweis |
|---|---|---|---|
| 1 | [[Gesetz_01_Strict\|Strict]] | Jede .luau-Datei unter src/ beginnt in Zeile 1 mit --!strict. Test 2 meldet sonst sofort. | C |
| 2 | [[Gesetz_02_Asphalt_Whitelist\|Asphalt-Whitelist]] | Nur AsphaltPbrAssets.luau und AsphaltAudioAssets.luau duerfen rbxassetid:// enthalten. Alles andere hat 0 Treffer. | C |
| 3 | [[Gesetz_03_Trove_Import\|Trove-Import]] | Trove wird nur ueber Shared:WaitForChild(utils):WaitForChild(Trove) geladen, nie ueber Packages.Trove. | C |
| 4 | [[Gesetz_04_String_Format\|Format-Escaping]] | Jedes literale % in einem string.format-Formattext wird als %% geschrieben. | C |
| 5 | [[Gesetz_05_Register_Limit\|Register-Limit]] | In MainHud.init() keine neuen aeusseren locals, in CombatVfxController neue Bloecke in eine sofort aufgerufene Funktion kapseln. Kein Test dafuer. | D |
| 6 | [[Gesetz_06_Keine_Zirkel\|Zirkel-Verbot]] | WorldBuilderService laedt keine Gameplay-Services, DockTrophyService laedt SalvageService nicht. Test 4 erlaubt fuer WorldBuilder fuenf namentlich genannte Ausnahmen. | C |
| 7 | [[Gesetz_07_Laufzeit_und_Sicherheit\|Runtime-Gesetz]] | Kein GetDescendants in Heartbeat, VFX-Pools bis 24, Barrierefreiheits-Schalter beachten, Charakter-Teile ohne Kollision, LightInfluence 0, jeder ProximityPrompt mit SecurityAudit. | C |
| 8 | [[Gesetz_08_Keine_Glyphen\|Glyph-Verbot]] | Keine Glyphen und keine Emojis in Spieltexten. Symbole sind gezeichnete Bilder. Test 14 prueft nur src/client. | C |
| 9 | [[Gesetz_09_UiTheme_Farben\|Farb-Token]] | Nur Schluessel, die in UiTheme.COLORS stehen. CLAUDE.md nennt 15, der Code hat 24; Test 13 gilt. | C |
| 10 | [[Gesetz_10_Schema_Version\|Schema eingefroren]] | SCHEMA_VERSION in DataService.luau bleibt 6. Es gibt keine neuen Speicherfelder. | C |
| 11 | [[Gesetz_11_Shell_und_Geheimnisse\|Shell-Gesetz]] | PowerShell-Befehle ohne && und ||, vor Rokit/Git den PATH setzen, API-Schluessel nie ausgeben, loggen, speichern oder committen. | D |
| 12 | [[Gesetz_12_Release_Gate\|Release-Gate]] | Vor jedem Abschluss muss das Release-Gate mit [GATE PASSED] enden. Bei neuen FBX, PNG oder OGG zuerst Asset-Sync. | C |

## Befunde dieser Welle
- `.claude/rules/scraptitan-laws.md` hat nur 8 Gesetze, `CLAUDE.md` hat 12. Beide gelten; CLAUDE.md ist die vollstaendigere.
- Gesetz 9: CLAUDE.md nennt 15 Farb-Schluessel, der Code hat 24 ([[Gesetz_09_UiTheme_Farben]]).
- Gesetz 6: Test 4 erlaubt fuenf Partner fuer WorldBuilderService ([[Gesetz_06_Keine_Zirkel]]).
- Gesetz 7: Tests 9 und 11 decken nur WorldBuilderService ab ([[Gesetz_07_Laufzeit_und_Sicherheit]]).
- Gesetz 5 hat keinen Test ([[Gesetz_05_Register_Limit]]).
- Gesetz 8: Test 14 prueft nur `src/client` ([[Gesetz_08_Keine_Glyphen]]).

Siehe auch: [[00_Regeln]], [[00_Dashboard]], [[Systemkarte]], [[Beleg_Welle1_Stichproben]]
