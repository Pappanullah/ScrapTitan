---
type: regel
status: aktuell
beweisstufe: D
bereich: werkzeuge
tags: [gehirn, regeln, plan]
aliases: [Vault-Regeln, Gehirn-Plan]
quelle: docs/Obsidian_roblox_vault (Bestandsaufnahme 24.12.2026)
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Regeln fuer das Zweite Gehirn (Plan zur Abnahme)

TL;DR: Ein Vault, der in jeder neuen Sitzung in unter 5 Minuten auf Stand bringt. Neue, von Hand gepflegte Ordner 10 bis 23. Die alten Ordner 01 bis 07 bleiben als Rohdaten, bis ihr Ersatz fertig ist. Jede Aussage traegt eine Beweisstufe. Bei Widerspruch gewinnt der Code.

## 1. Bestand bei Planungsbeginn (Stufe D, gezaehlt am 24.12.2026 vor Welle 1; aktuelle Zahlen: [[Gehirn_Uebersicht]] und `docs/ZAHLEN.md`)
- 242 Notizen, 2563 Links, 0 tote Links, 3 Waisen. Technisch sauber, inhaltlich alt (Overhaul 64).
- Code hat 86 Services (Vault 60), 39 Config-Dateien in `src/shared/config` (Vault 26), 94 Remote-Namen (Vault 98 Notizen, 18 davon ohne Remote im Code, mind. 14 Remotes ohne Notiz).
- Damals fehlten: Gesetze, Entscheidungen, Fehler, Content, Roblox-Wissen, Rezepte, Beweisstufen, Einstieg. Alles ist inzwischen gebaut (Wellen 1 bis 9, siehe [[Zeitleiste_Vault]]); die Beweisstufen A bis E erklaert [[Beweisstufe]].
- Der Generator `tools/generate_obsidian_vault.ps1` loescht Notizen und wird nie mehr ausgefuehrt. `08_Generiert` bleibt unberuehrt.

## 2. Ordnerplan (aendert gegenueber dem Auftrag: eine Karten-Ebene und Belege/Glossar/Journal bekommen eigene Ordner)
| Ordner | Inhalt |
|---|---|
| `00_LIES_MICH_ZUERST.md` | Einstieg, hoechstens 80 Zeilen, erster Griff jeder Sitzung |
| `00_Dashboard.md` | Live-Zentrale mit Bases-Ansichten (wird neu gebaut) |
| `10_Gehirn` | Regeln, Suchkarte, Wenn-X-dann-Y, Metriken, Personas, WOW-Tests, Prompt-Bibliothek |
| `11_Gesetze` | Die 12 Gesetze, je eine Notiz, plus Fallstricke |
| `12_Systeme` | Services, Controller, UI-Module (aus dem Code neu geschrieben) |
| `13_Remotes` | Schnittstellen mit Validierung und Rate-Limit |
| `14_Konfig` | Konfig-Atlas: Zahl, Datei, Zeile, Einheit, Wirkung |
| `15_Content` | Zonen, Gegner, Bosse, Titanen, Waffen, Gear, Haustiere, Quests mit Bases-Tabellen |
| `16_Fehler` | Fehler-Museum (im Plan zuerst als `17_Fehler` gefuehrt, gebaut als `16_Fehler`) |
| `17_Entscheidungen` | Standardantworten und Entscheidungen (im Plan zuerst als `16_Entscheidungen`, gebaut als `17_Entscheidungen`) |
| `18_Roblox` | Engine-Wissen, Neuheiten-Radar, Luau-Muster, Mobile, Monetarisierung |
| `19_Rezepte` | Schritt-fuer-Schritt-Anleitungen mit Skill-Verweis |
| `20_Karten` | MOCs und Canvas-Karten |
| `21_Journal` | Eine Notiz je Sitzung, hoechstens 25 Zeilen |
| `22_Belege` | Fotos und Messungen mit Stufe |
| `23_Glossar` | Ein Begriff je Notiz, deutsch/englisch |
| `90_Templates` | Je Notiztyp eine Vorlage mit Beispiel |
| `01` bis `07`, `08_Generiert`, `99_Archiv` | Bestand, wird nicht erweitert; Ersatz erst, dann Verschieben nach `_archiv\<Datum>\vault_ersetzt\` mit INHALT.md |

## 3. Properties (Pflicht je Notiz)
`type`, `status` (aktuell, entwurf, veraltet), `beweisstufe` (A bis E, sonst `unbekannt`), `bereich`, `quelle` (Datei:Zeile oder URL), `geprueft_am`, `naechste_pruefung` (60 Tage; Roblox-Wissen und Befunde mit Frist frueher, der Grund steht dann in der Notiz), `tags`, `aliases`.
Je nach Typ zusaetzlich: `system`, `zone`, `richtung` (Remote), `datum` und `wer` (Entscheidung), `gesetz` (Fehler), `abgerufen_am` (Roblox-Wissen).
`type` ist einer von: gesetz, system, remote, konfig, content, entscheidung, fehler, roblox, rezept, beleg, sitzung, glossar, moc, regel.

## 4. Schreibregeln
- Zeile 1 nach dem Frontmatter: `TL;DR:` mit 1 bis 3 Saetzen.
- Mindestens 5 sinnvolle Wikilinks: Eltern, Kinder, Verwandte, Gesetz, Fehler. Ziel: 0 Waisen, 0 tote Links, Mittel ueber 6.
- Dateinamen: PascalCase ohne Leerzeichen fuer Systeme und Remotes (wie der Code), sonst `Kurzer_Name_mit_Unterstrich`. Eindeutig im ganzen Vault, weil Wikilinks nach Dateiname aufloesen.
- ASCII-Umlaute (ae, oe, ue). Keine Glyphen, keine Emojis, auch keine farbigen Hervorhebungen.
- Nur Fakten aus Code, Messung oder Quelle. Keine Zahl ohne Fundstelle. Verbotene Belegsaetze: "passt schon", "sollte funktionieren".
- Widerspruch Notiz gegen Code: Code gewinnt, Notiz bekommt `status: veraltet` und einen Verweis auf die Maengelliste (`docs/qualitaet/maengelliste.md`, M-0001 bis M-0813, wird gelesen, nicht erweitert).
- Roblox-Wissen: eigene Kurzfassung, Quell-URL, Abrufdatum, Beispielcode in unserem Stil. Keine langen Zitate.
- Keine Schluessel, keine Passwoerter, keine `.env`, nie `docs/roblox_backup_codes.txt`.

## 5. Tag-Taxonomie (klein halten)
`#einstieg`, `#dashboard`, `#gehirn`, `#regeln`, `#plan`, `#glossar`, `#journal`, `#gesetz`, `#system/server`, `#system/client`, `#system/shared`, `#remote`, `#konfig`, `#content/<art>`, `#adr`, `#fehler`, `#roblox/<thema>`, `#rezept`, `#beleg`, `#moc`. Bereich steht in der Property `bereich`, nicht als Tag.

## 6. Wellen (je Welle ein Commit, Gate gruen)
1. Gesetze und Fallstricke (11) und Einstieg. 2. Systeme und Remotes (12, 13) gegen den Code. 3. Konfig-Atlas (14). 4. Content-Datenbank (15). 5. Fehler-Museum und Entscheidungen (16, 17). 6. Roblox-Wissen mit Quellen (18, Radar aus `get_best_practices`). 7. Rezepte und Glossar (19, 23). 8. Canvas-Karten (20). 9. MOCs, Dashboard-Bases, Vernetzung.
Fleissarbeit darf ein Subagent machen. Seine Berichte sind Daten: mindestens 10 Stichproben pro Welle gegen den Code, in einer Beleg-Notiz festgehalten.

## 7. Pflege ohne Fremdwerkzeug
- Nur Kernfunktionen von Obsidian: Links, Backlinks, Graph, Canvas, Bases, Properties, Templates. Keine Community-Plugins ohne Dein Ja.
- Pruefskript `tools/vault/pruefen.luau` (nur lesend): Notizen, Waisen, tote Links, fehlende Properties, Notizen aelter als 60 Tage, Notizen ohne Beweisstufe. Anbindung im Release-Gate nur als Warnung. Gebaut am 24.12.2026 mit Ja des Nutzers.
- Code-Abgleich: Behauptungen werden per grep gegen `src/` geprueft, Stichprobe je Welle.
- Wochenuebersicht und Dubletten-Pruefung als Rezept in `19_Rezepte`.
- Ende jeder Arbeitssitzung: 3 bis 5 neue oder verbesserte Notizen plus eine Journal-Notiz. Das gehoert zur Definition von fertig.

## 8. Aus "Think outside the box" aufgenommen / weggelassen
Aufgenommen: Not-Aus-Rezepte (Speicher-Schema, Remotes, Pools), Anti-Wissen, Personas und die acht WOW-Tests als Checklisten, Metriken-Notiz (nur Ziele, keine Ist-Werte), Prompt-Bibliothek, Roblox-Neuheiten-Radar, Zeitleiste aus git (nur lesen).
Weggelassen fuer jetzt: Graph-Farbgruppen per Plugin (Kernfunktion reicht, Anleitung in 5 Klicks kommt in Welle 9) und automatisches Schreiben ins Claude-Memory (nur ein Zeiger, kein Inhalt).

## 9. Abnahme (Phase 4 und 5)
Pruefskript 0 Waisen und 0 tote Links; 20 Blindfragen, mindestens 18 richtig, jede gegen den Code geprueft; Release-Gate gruen; drei frische Pruefer (NEULING, PROFI, NOERGLER) mit je mindestens 5 Beschwerden, abgearbeitet.

## 10. Ja/Nein-Punkte (Stand nach Welle 9)
- A: `.obsidian/workspace.json` aus Git nehmen (Eintrag in `.gitignore`, Datei bleibt lokal).
- B: Pruefskript in `tools/vault/` und Warnung im Release-Gate.
- C: ERLEDIGT mit Ja des Nutzers: Alt-Notizen 01 bis 04 liegen unter `_archiv/2026-12-24/` ([[Entscheidung_Alte_Notizen_archivieren]]).
- A: ERLEDIGT mit Ja des Nutzers (24.12.2026): `workspace.json` aus Git genommen, in `.gitignore`, Datei bleibt lokal.
- B: ERLEDIGT mit Ja des Nutzers (24.12.2026): `tools/vault/pruefen.luau` und Warnung (Schritt 9) im Release-Gate.

Siehe auch: [[00_Dashboard]], [[Systemkarte]], [[06_Overhaul_Log]], [[07_O76_Stand]], [[Figma_Design_System]]
