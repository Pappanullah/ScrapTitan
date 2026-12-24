---
type: beleg
status: aktuell
beweisstufe: D
bereich: werkzeuge
tags: [beleg]
aliases: [Pruefer-Runde]
quelle: drei Lese-Agenten (NEULING, PROFI, NOERGLER) am 24.12.2026; jede Beschwerde gegen Vault, Code oder Lauf geprueft
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Beleg: Phase 5, drei frische Pruefer

TL;DR: NEULING (10 Beschwerden), PROFI (6) und NOERGLER (12) lasen den Vault frisch. Von 28 Beschwerden waren 21 berechtigt und behoben, 4 teilweise, 3 widerlegt oder nicht belegbar. Offen bleibt eine zweite Runde nach den Korrekturen.

## Ablauf
Jeder Pruefer bekam nur seine Rolle und den Vault-Pfad (PROFI und NOERGLER durften Code zur Kontrolle lesen). Ich habe jede Beschwerde selbst nachgeprueft, bevor ich etwas aenderte (Berichte sind Daten).

## NEULING
| Nr | Beschwerde | Urteil | Aktion |
|---|---|---|---|
| 1 | Ordnerzeilen in [[00_LIES_MICH_ZUERST]] ueberlappen, 08_Generiert widerspricht | berechtigt | Zeilen zusammengelegt, Rollen klargestellt |
| 2 | Fenstertasten unterschiedlich ohne F | berechtigt | F Prompt ergaenzt |
| 3 | Buchstaben (B), (C) ohne Erklaerung | berechtigt | Ueberschrift verweist auf [[Beweisstufe]] |
| 4 | "8" statt 9 Entscheidungen, Ordnernamen im Plan falsch | berechtigt | Zahl und Plan-Tabelle korrigiert |
| 5 | Gesetze_Uebersicht "nur 8 Gesetze" falsch | widerlegt | Die Regeldatei hat 8 nummerierte Punkte; Stufe-Wortlaut in Gesetz 1 und 10 trotzdem geklaert |
| 6 | Rezept Release-Gate nur Bash | berechtigt | PowerShell-Zeile aus CLAUDE.md ergaenzt |
| 7 | Smoketest setzt Agenten-Werkzeuge voraus, ActiveTitan unerklaert | berechtigt | Zielgruppe, Link, Erklaerung ergaenzt |
| 8 | Glossar-Begriffe fehlen, Platzhalter | teilweise | 6 Begriffe neu (Skill, Subagent, Studio, Canvas, Schweregrad, ActiveTitan), Platzhalter entfernt; Breach, Stagger, Extraction, Geysire bleiben offen (Bedeutung nicht belegt) |
| 9 | CombatVfxController: Prozess-Satz im Systemtext | berechtigt | in 73 Systemnotizen vereinheitlicht, TL;DR erklaert |
| 10 | ParkourController-Zweck passt nicht, "passt schon", Daten | berechtigt | Parkour-Zweck aus dem Code, "passt schon" ersetzt, Pruefdaten begruendet |

## PROFI
| Nr | Beschwerde | Urteil | Aktion |
|---|---|---|---|
| 1 | "38 Pruefungen" nicht belegt | widerlegt | `lune run tests/run_all.luau` gibt 38 Zeilen PASS und `Summary:38 passed`; seine Blockzaehlung war unvollstaendig (Stufe C) |
| 2 | Gesetz 6 TL;DR irrefuehrend, Zeilen falsch | berechtigt | TL;DR neu, Zeilen 196 und 203-209 |
| 3 | Test-Luecke fehlt | berechtigt | Luecke ergaenzt (nur `script.Parent`-Requires) |
| 4 | Fehlertext des Register-Limits | nicht uebernommen | im Repo nicht belegbar, bleibt unbekannt |
| 5 | Remotes.get: Warnung fehlt | teilweise | Satz mit Stufe E ergaenzt |
| 6 | Gesetz 11 verschweigt Schluessel-Handhabung | teilweise | Hinweis auf `sync_all.ps1` Zeilen 8 und 10 ergaenzt; Skript nicht geaendert |

## NOERGLER
| Nr | Beschwerde | Urteil | Aktion |
|---|---|---|---|
| 1 | Notenzahlen widersprechen | berechtigt | Zahlen als Stand gekennzeichnet, Verweis auf `docs/ZAHLEN.md` |
| 2 | Waisen widersprechen | berechtigt | wie 1 |
| 3 | Smoketest 40 PASS gegen "nicht ausgefuehrt" | berechtigt | Gesetz 12 benennt frueheren Lauf und Vault-Sitzung getrennt |
| 4 | Archivierung widerspruechlich | berechtigt | Plan-Punkt C als erledigt markiert |
| 5 | Phase 4 offen und erledigt | berechtigt | Journal, "behoben, nicht erneut getestet" |
| 6 | Zeitleiste unvollstaendig, 24 gegen 23 | berechtigt | neu erzeugt, Hinweis; 23 ist richtig (Tabelle zaehlt 23 Zeilen) |
| 7 | Beweisstufen nie definiert | teilweise | [[Beweisstufe]] existiert im Glossar; jetzt aus Regeln, Einstieg und Standardantworten verlinkt |
| 8 | Verbotene Belegsaetze | berechtigt | ersetzt |
| 9 | Motor6D-Befund zu sicher, URL fehlt | berechtigt | TL;DR vorsichtiger, URL und Abrufdatum |
| 10 | Pruefdaten ohne Begruendung | berechtigt | Begruendung in den Notizen, Regel erweitert |
| 11 | Regeln-Notiz als aktuell veraltet | berechtigt | Bestand als Planungsstand markiert, Ja-Punkte aktualisiert |
| 12 | Glossar-Geruest, Tags, leere `system:` | berechtigt | Platzhalter weg, Tags in die Taxonomie, 49 leere Eigenschaften entfernt |

## Auswertung
- Eigene Fehler, die die Pruefer fanden: falsche Zahl 24 statt 23 (Welle 5), "passt schon" (Welle 6), Platzhalter-Glossar (Welle 7), ueberholte Zahlen im Planungstext.
- Die Pruefer sind Modelle derselben Familie; ein Mensch kann andere Dinge finden. Eine zweite Runde nach den Korrekturen steht aus.
- Das Pruefskript `tools/vault/pruefen.luau` ist inzwischen gebaut (siehe [[Beleg_Pruefskript]]).

Siehe auch: [[Beleg_Phase4_Blindfragen]], [[Gehirn_Uebersicht]], [[Zeitleiste_Vault]], [[2026-12-24_Vault_Aufbau]], [[00_Regeln]], [[00_Dashboard]]
