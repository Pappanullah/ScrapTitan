---
type: rezept
status: aktuell
beweisstufe: D
bereich: werkzeuge
tags: [rezept]
aliases: []
quelle: src/shared/config/FeatureFlags.luau:1-25; tests/run_all.luau:2460
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Rezept_Feature_Schalter

TL;DR: `src/shared/config/FeatureFlags.luau` schaltet Systeme ab, ohne sie zu loeschen; gespeicherte Daten bleiben unberuehrt.

## Wann
Wenn ein System die Kernschleife stoert oder noch nicht fertig ist.

## Voraussetzungen
Schalter-Liste in [[Schalter_Atlas]] (19 Schalter, 9 aus).

## Schritte
1. Schalter in `FeatureFlags.luau` mit Kommentar eintragen; `false` heisst aus, `true` wieder an.
2. Im Code die Abfrage `if FeatureFlags.<NAME> then` setzen; der alte Weg bleibt als Rueckfall.
3. [[Schalter_Atlas]] und die Doku-Zahlen aktualisieren (`lune run tools/docs_zahlen_schreiben.luau`).
4. Test pruefen: Test 38 verlangt, dass `ENEMY_ANIMATIONS` aus ist.

## Pruefung
`lune run tests/run_all.luau`: 38 passed (Stufe C).

## Verlinkte Skills
Skill `release-pruefung`.

## Wenn es schiefgeht
Pruefung schlaegt an, weil ein Schalter anders steht als erwartet: Pruefung nicht lockern, Wert klaeren.

## Siehe auch
[[Rezepte_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Schalter_Atlas]], [[Konfig_Uebersicht]], [[Rezept_Release_Gate]]
