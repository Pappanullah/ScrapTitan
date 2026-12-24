---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/FtueGuideController.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# FtueGuideController

TL;DR: Fuehrt neue Spieler per Ring und Beam zum Ziel der Schritte 1 bis 3 (Farben aus OnboardingConfig); aktiv bis Tutorial abgeschlossen oder uebersprungen, mit LowVfxMode-Pruefung.

## Datei
`src/client/controllers/FtueGuideController.luau` (468 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Genutzt von
- [[Client_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[StateSync]] | empfaengt vom Server |
| [[TutorialComplete]] | empfaengt vom Server |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`
- Barrierefreiheits-Schalter: `LowVfxMode`
- Erwaehnt in Lune-Test(s): 19

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[Gesetz_08_Keine_Glyphen]]
