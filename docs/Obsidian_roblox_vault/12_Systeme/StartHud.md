---
type: system
status: aktuell
beweisstufe: D
bereich: ui
system: client
tags: [system/client]
aliases: []
quelle: src/client/ui/hud/StartHud.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# StartHud

TL;DR: O76 Start-HUD: Geld + Rucksack, Zahnrad, Shop + Mehr, grosser Schneide-Knopf. Alte Dauer-Elemente wandern in einen unsichtbaren Container (nichts wird geloescht).

## Datei
`src/client/ui/hud/StartHud.luau` (683 Zeilen), Schicht: Client-UI-Fenster. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[NextGoalPill]]
- [[ShopIcons]]
- [[StarterPackWindow]]
- [[UiKit]]
- [[UiTheme]]
- [[WindowKit]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[StateSync]] | empfaengt vom Server |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_08_Keine_Glyphen]]
