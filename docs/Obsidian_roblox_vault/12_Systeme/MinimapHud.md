---
type: system
status: aktuell
beweisstufe: D
bereich: ui
system: client
tags: [system/client]
aliases: []
quelle: src/client/ui/MinimapHud.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# MinimapHud

TL;DR: Mini-Radar 132 px: zeigt Titan- und Dock-Punkte auf einer Karte mit 260 Studs Radius, Aktualisierung alle 0,1 s.

## Datei
`src/client/ui/MinimapHud.luau` (324 Zeilen), Schicht: Client-UI-Modul. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[UiTheme]]

## Genutzt von
- [[MainHud]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[StateSync]] | empfaengt vom Server |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[Gesetz_08_Keine_Glyphen]]
