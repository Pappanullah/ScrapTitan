---
type: beleg
status: aktuell
beweisstufe: B
bereich: werkzeuge
tags: [beleg]
aliases: [Blindfragen]
quelle: Blindtest mit frischem Lese-Agenten, 24.12.2026; Loesungen gegen src/ und tests/ geprueft
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Beleg: Phase 4, 20 Blindfragen

TL;DR: Ein frischer Lese-Agent ohne Vorwissen beantwortete 20 Fragen nur aus dem Vault: 19 richtig, 1 nicht gefunden. Die Luecke (Rangliste) ist behoben, aber nicht erneut blind getestet (Stufe D). Ziel war mindestens 18 von 20.

## Ablauf
- Ich schrieb 20 Fragen und die Loesungen und pruefte die Loesungen vorher gegen den Code (Schema 6, Crew 3, 9 von 19 Schaltern aus, 40 Gegner, 12 Bosse, 10 Zonen, 253 Erfolge, 8 Begleiter, `WRITE_INTERVAL = 60`, 16 Studs, Test-Zahl 38).
- Der Agent (nur Lesen) durfte `src/`, `tests/` und `tools/` nicht ansehen und musste je Antwort die Notiz nennen. Er las 25 verschiedene Notizen und brauchte pro Frage 1 bis 2.
- Bewertung: Antwort muss mit meiner Loesung uebereinstimmen.

## Ergebnis
| Nr | Thema | Ergebnis | Notiz |
|---|---|---|---|
| 1 | Schema-Version | richtig | [[Gesetz_10_Schema_Version]] |
| 2 | Crew-Groesse | richtig | [[CrewService]] |
| 3 | rbxassetid-Whitelist | richtig | [[Gesetz_02_Asphalt_Whitelist]] |
| 4 | Speicher-Schluessel | richtig | [[Rezept_Speicher_Schema]] |
| 5 | Zahl der Pruefungen | richtig | [[Gesetz_12_Release_Gate]] |
| 6 | Rangliste: Speichername und Schreibrate | NICHT GEFUNDEN | jetzt [[RankStatService]] |
| 7 | Schalter | richtig | [[Schalter_Atlas]] |
| 8 | Fehlender Remote | richtig | [[Vorfall_OpenContractBoard_fehlt]] |
| 9 | Joint-Upgrade-Datum | richtig | [[Roblox_Befund_Motor6D_2027]] |
| 10 | Distanz Prompt | richtig | [[Rezept_ProximityPrompt_Absichern]] |
| 11 | Gegner, Bosse, Zonen | richtig | [[Content_Uebersicht]] |
| 12 | Pool-Groesse | richtig | [[Gesetz_07_Laufzeit_und_Sicherheit]] |
| 13 | Schrift und Knopf | richtig | [[Rezept_Fenster_Bauen]] |
| 14 | StateSync | richtig | [[Remotes_Uebersicht]] |
| 15 | Erfolge | richtig | [[Erfolge_Uebersicht]] |
| 16 | Begleiter | richtig | [[Begleiter_Uebersicht]] |
| 17 | Selbsttest-Befehl | richtig | [[Rezept_Smoketest]] |
| 18 | Dreiecke Gratis-Weg | richtig | [[Rezept_Modell_Gratis_3D]] |
| 19 | Abweichende Zonenlisten | richtig | [[Vorfall_Zwei_Zonenlisten]] |
| 20 | Joint-Upgrade nicht lesbar | richtig | [[Roblox_Befund_Motor6D_2027]] |

## Behebung der Luecke
Die erzeugte Systemnotiz von `RankStatService` nannte nur den Zweck. Ich ergaenzte Speichername `ScrapTitan_TitanRank_v1`, 60 Sekunden und den Creator-Hub-Schritt von Hand mit Zeilenangabe, ausserdem in [[Roblox_Friends_Global_Leaderboards]]. Lehre: erzeugte Systemnotizen nennen Zweck und Abhaengigkeiten, aber oft nicht die wichtigsten Konstanten; haeufig gefragte Werte gehoeren von Hand dazu.

## Grenzen
- Die Fragen habe ich selbst gewaehlt, also eher aus gut abgedeckten Bereichen: das Ergebnis ist eine Untergrenze fuer Faelle, die der Vault kennt, kein Beweis fuer alle Faelle.
- Ein Modell dasselben Herstellers prueft: andere Leser (Phase 5) koennen andere Luecken zeigen.
- Mit dem Verbesserungsschritt waere Frage 6 jetzt beantwortbar (nicht erneut blind getestet, Stufe D).

Siehe auch: [[Gehirn_Uebersicht]], [[Beleg_Welle9_Stichproben]], [[Wenn_X_dann_Y]], [[00_Regeln]], [[00_Dashboard]]
