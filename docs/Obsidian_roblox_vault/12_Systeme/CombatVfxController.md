---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/CombatVfxController.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# CombatVfxController

TL;DR: Client-VFX fuer Kampf-Effekte (Breach, Stagger, Extraction, Schild, Geysire, Schaden-Zahlen) mit begrenzten Effekt-Pools (Wiederverwendungs-Vorrat, je Pool 4 bis 24 Objekte, nie mehr als 24 nach Gesetz 7).

## Datei
`src/client/controllers/CombatVfxController.luau` (10847 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Lesung des Quelltexts (Stichproben in [[Beleg_Welle2_Stichproben]]).

## Abhaengigkeiten (require)
- [[FeedbackController]]

## Genutzt von
- [[Client_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[AerialBoostState]] | empfaengt vom Server |
| [[BossAttackTelegraph]] | empfaengt vom Server |
| [[CutVfx]] | empfaengt vom Server |
| [[DamageNumber]] | empfaengt vom Server |
| [[StateSync]] | empfaengt vom Server |
| [[TitanCollapseFinisher]] | empfaengt vom Server |
| [[TitanStaggerState]] | empfaengt vom Server |
| [[TitanStateSync]] | empfaengt vom Server |
| [[WorldEventPulse]] | empfaengt vom Server |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`
- Barrierefreiheits-Schalter: `LowVfxMode`, `DisableCameraShake`, `MuteAudio`, `HideDamageNumbers`
- nutzt `FeatureFlags`
- Erwaehnt in Lune-Test(s): 7, 8, 19

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_05_Register_Limit]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[Gesetz_08_Keine_Glyphen]]
