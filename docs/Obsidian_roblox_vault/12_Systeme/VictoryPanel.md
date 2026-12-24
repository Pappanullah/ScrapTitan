---
type: system
status: aktuell
beweisstufe: D
bereich: ui
system: client
tags: [system/client]
aliases: []
quelle: src/client/ui/VictoryPanel.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# VictoryPanel

TL;DR: Sieg-Tafel: erscheint, wenn der Boss-Rush gewonnen ist (Workspace-Attribut BossRushState = "Victory"). Gold-Hintergrund, gruenes Band mit Titel, ein Satz und ein Knopf. Schliesst nach 9 Sekunden von selbst. Es gibt keine Niederlage im Boss-Rush (Zustaende: Idle, Active, Victory), darum gibt es dafuer keine Tafel.

## Datei
`src/client/ui/VictoryPanel.luau` (183 Zeilen), Schicht: Client-UI-Modul. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[UiKit]]
- [[UiTheme]]

## Genutzt von
- [[Client_Init]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Barrierefreiheits-Schalter: `LowVfxMode`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_08_Keine_Glyphen]]
