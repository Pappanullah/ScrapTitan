---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/CutterController.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# CutterController

TL;DR: ein ganz kurzes Antippen zaehlt bis zu diesem Zeitpunkt als ein Schnitt

## Datei
`src/client/controllers/CutterController.luau` (614 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[CutFeelV2]]
- [[FeedbackController]]

## Genutzt von
- [[AnimationController]]
- [[Client_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[CutBreakGroup]] | sendet an Server |
| [[CutterOverdrive]] | sendet an Server |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_08_Keine_Glyphen]]
