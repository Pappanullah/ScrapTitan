---
type: system
status: aktuell
beweisstufe: D
bereich: ui
system: client
tags: [system/client]
aliases: []
quelle: src/client/ui/hud/StyleWindow.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# StyleWindow

TL;DR: O76 P6: Dock-Farben und Titel als Karten.

## Datei
`src/client/ui/hud/StyleWindow.luau` (213 Zeilen), Schicht: Client-UI-Fenster. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[UiTheme]]
- [[WindowKit]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[BuyOrEquipDockSkin]] | sendet an Server |
| [[EquipTitle]] | sendet an Server |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_08_Keine_Glyphen]]
