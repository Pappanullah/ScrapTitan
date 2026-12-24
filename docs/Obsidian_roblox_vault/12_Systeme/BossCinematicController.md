---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/BossCinematicController.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# BossCinematicController

TL;DR: Client-Kinoeffekte fuer Boss-Auftritte: Intro mit Letterbox und FOV-Zoom, Titan-Fall, Schatten-Warnung am Boden, Staub-Puffs (max. 20, Low-VFX 8) und Synergie-Strahlen.

## Datei
`src/client/controllers/BossCinematicController.luau` (600 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[FeedbackController]]

## Genutzt von
- [[Client_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[BossIntroEvent]] | empfaengt vom Server |
| [[CoopSynergyState]] | empfaengt vom Server |
| [[TitanImpact]] | empfaengt vom Server |
| [[TitanStateSync]] | empfaengt vom Server |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`
- Barrierefreiheits-Schalter: `LowVfxMode`, `DisableCameraShake`
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[Gesetz_08_Keine_Glyphen]]
