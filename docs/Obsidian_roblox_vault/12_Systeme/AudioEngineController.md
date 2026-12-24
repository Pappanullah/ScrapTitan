---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/AudioEngineController.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# AudioEngineController

TL;DR: Overhaul 72: Anti-Fatigue Pitch-Faktor 0.92..1.08 fuer wiederholte Einzel-SFX (Cut/Ping/Lock-On)

## Datei
`src/client/controllers/AudioEngineController.luau` (1941 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Kopfkommentar der Datei.

## Genutzt von
- [[Client_Init]]
- [[SettingsController]]
- [[TitanRigAnimator]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[AerialBoostState]] | empfaengt vom Server |
| [[BossAttackTelegraph]] | empfaengt vom Server |
| [[BossTelegraphFx]] | empfaengt vom Server |
| [[CutVfx]] | empfaengt vom Server |
| [[DamageNumber]] | empfaengt vom Server |
| [[TitanAnimEvent]] | empfaengt vom Server |
| [[TitanCollapseFinisher]] | empfaengt vom Server |
| [[TitanImpact]] | empfaengt vom Server |
| [[WorldEventPulse]] | empfaengt vom Server |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`
- Barrierefreiheits-Schalter: `MuteAudio`
- Erwaehnt in Lune-Test(s): 7, 19

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[Gesetz_08_Keine_Glyphen]]
