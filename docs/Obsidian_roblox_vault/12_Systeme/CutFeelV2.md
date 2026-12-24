---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/CutFeelV2.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# CutFeelV2

TL;DR: CUT_V2: alles, was man beim Zerlegen zusaetzlich sieht. Schwachlinie mit Punkten, Hitze, Kombo, goldene Krit-Zahl, Zeitlupen-Stoss und Beuteflug. Entscheidet nichts: alle Werte kommen vom Server (Remote CutV2State, Attribut CutSpot).

## Datei
`src/client/controllers/CutFeelV2.luau` (899 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[FeedbackController]]

## Genutzt von
- [[CutterController]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[CutV2State]] | empfaengt vom Server |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Barrierefreiheits-Schalter: `LowVfxMode`, `DisableCameraShake`, `HideDamageNumbers`
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_08_Keine_Glyphen]]
