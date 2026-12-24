---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/TitanRigAnimator.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# TitanRigAnimator

TL;DR: Animiert das Titan-Rig per Teil-Cache (Kopf, Torso, Kanonen, Beine, Fangarme, Augen) mit Drop-Settle-Verzoegerung 1.15 s (nur Kopf gelesen).

## Datei
`src/client/controllers/TitanRigAnimator.luau` (2308 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[AudioEngineController]]
- [[FeedbackController]]

## Genutzt von
- [[Client_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[BossTelegraphFx]] | empfaengt vom Server |
| [[CutVfx]] | empfaengt vom Server |
| [[TitanAnimEvent]] | empfaengt vom Server |
| [[TitanCollapseFinisher]] | empfaengt vom Server |
| [[TitanStaggerState]] | empfaengt vom Server |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`
- Barrierefreiheits-Schalter: `LowVfxMode`, `DisableCameraShake`
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[Gesetz_08_Keine_Glyphen]]
