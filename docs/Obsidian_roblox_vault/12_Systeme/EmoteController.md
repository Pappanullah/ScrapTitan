---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/EmoteController.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# EmoteController

TL;DR: Client-Emotes: setzt Posen ueber Motor6D-C0 am Charakter, spawnt ein Flex-Kern-Prop, hat ein Emote-Rad-GUI und einen Clean-Clip-Modus; weitere Details nicht im Kopf gelesen.

## Datei
`src/client/controllers/EmoteController.luau` (420 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[AnimationController]]

## Genutzt von
- [[Client_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[PlayEmote]] | sendet an Server, empfaengt vom Server |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[Gesetz_08_Keine_Glyphen]]
