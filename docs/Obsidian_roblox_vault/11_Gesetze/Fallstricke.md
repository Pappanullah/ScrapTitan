---
type: gesetz
status: aktuell
beweisstufe: B
bereich: werkzeuge
tags: [gesetz, fallstricke]
aliases: [Stolpersteine, Pitfalls]
quelle: Sitzungen 21. bis 24.12.2026, docs/AGENT_HANDOFF.md, docs/qualitaet/maengelliste.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Fallstricke

TL;DR: Zehn Dinge, an denen Arbeit am meisten Zeit verloren hat. Jeder Eintrag sagt, was passiert, was man tut und wie sicher das ist. Die Gesetze selbst stehen in [[Gesetze_Uebersicht]].

| Nr | Falle | Was tun | Beweis |
|---|---|---|---|
| 1 | Rojo nicht mit Studio verbunden: Studio zeigt alten Code (am 24.12.2026 gesehen: `DevConsoleController` ohne neue Zeile in Edit und Play) | In Studio Plugins, Rojo, Connect. Nach Skriptaenderung Play stoppen und neu starten. Pruefen per `execute_luau`, ob eine neue Zeile im `Source` steht. | B |
| 2 | `ForceField`, `Health`, `MaxHealth` im Client-Skript wirken nicht am Server (M-0808, M-0810) | Schutz im Server-Kontext setzen, sonst faellt der Test-Spieler K.o. | B |
| 3 | Maus-Klicks per Studio-Werkzeug loesen `Activated` nicht aus (Klick auf Collection-Kachel blieb wirkungslos) | Fenster per Taste oeffnen: B Shop, M Karte, H Werkstatt, N Mehr, F Prompt | B |
| 4 | `ENEMY_ANIMATIONS` in `src/shared/config/FeatureFlags.luau:34` ist `false`. Test 38 verlangt das | Nur zum Testen kurz einschalten, nie so committen | C |
| 5 | Der Vault-Generator `tools/generate_obsidian_vault.ps1` loescht vorhandene Notizen (Warnung im alten Dashboard) | Nie ausfuehren. Nur Hand-Notizen in den Ordnern ab 10 | D |
| 6 | `_archiv/` steht in `.gitignore`. Verschobene Dateien verschwinden aus dem Arbeitsbaum. Test 27 prueft tote Verweise in `docs/AGENT_HANDOFF.md` | Nach jedem Verschieben Verweise suchen, Test 27 laufen lassen | B |
| 7 | Zweite Sitzung arbeitet parallel im selben Repo (Modell-Pipeline) | Fremde, nicht committete Dateien nicht anfassen und nicht committen: gezielt `git add <Datei>` statt `git add -A` | B |
| 8 | Fotos: bei K.o.-Spieler zeigt `screen_capture` nur die Oberflaeche, direkt nach Play-Start kann das Bild leer sein | Erst 6 bis 7 Sekunden warten, Spieler am Leben halten | B |
| 9 | `docs/ZAHLEN.md` und `08_Generiert/Systemkarte.md` werden nur vom Werkzeug geschrieben | `lune run tools/docs_zahlen_schreiben.luau`, nie von Hand | D |
| 10 | Hochladen, Speichern, Veroeffentlichen nur auf ausdruecklichen Satz des Nutzers (Upload jetzt Datei, Speichere die Place) | Sonst nichts hochladen oder speichern. Ein Satz gilt nur fuer das, was er nennt | D |

## Dazu gefunden in Welle 1 (Widersprueche zwischen Doku und Code)
- Farb-Schluessel: 15 in `CLAUDE.md`, 24 im Code ([[Gesetz_09_UiTheme_Farben]]).
- Gesetz 6: Test 4 erlaubt fuenf Partner fuer WorldBuilderService ([[Gesetz_06_Keine_Zirkel]]).
- Gesetz 7: Tests 9 und 11 gelten nur fuer WorldBuilderService ([[Gesetz_07_Laufzeit_und_Sicherheit]]).
- Gesetz 5: kein Test, Studio meldet beim Laden ([[Gesetz_05_Register_Limit]]).

Siehe auch: [[00_LIES_MICH_ZUERST]], [[00_Regeln]], [[Gesetz_12_Release_Gate]], [[Gesetz_11_Shell_und_Geheimnisse]], [[00_Dashboard]]
