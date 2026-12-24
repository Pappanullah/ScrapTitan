---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/LevelUpController.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# LevelUpController

TL;DR: Level-Up-Moment (Referenz REF_UI_026): goldenes Banner mit gezeichneter Krone, Belohnungskarte, Konfetti-Regen. Ausgeloest vom Server beim Aufstieg der Saison-Stufe (Remote "SeasonLevelUp"). Keine Glyphen: Krone und Konfetti sind gezeichnete Rahmen. Konfetti hoechstens 24 Stueck (10 bei LowVfxMode).

## Datei
`src/client/controllers/LevelUpController.luau` (558 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[FeedbackController]]
- [[PopupQueue]]

## Genutzt von
- [[Client_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[SeasonLevelUp]] | empfaengt vom Server |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`
- Barrierefreiheits-Schalter: `LowVfxMode`, `DisableCameraShake`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[Gesetz_08_Keine_Glyphen]]
