---
type: system
status: aktuell
beweisstufe: D
bereich: ui
system: client
tags: [system/client]
aliases: []
quelle: src/client/ui/hud/BoostPage.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# BoostPage

TL;DR: Weltausbau W6: Seite BOOSTS im Shop. Ohne Artikel-Nummer gibt es nur in Studio einen Gratis-Test; echte Spieler sehen nie einen Kaufknopf, der nichts tut. Keine Lockzeiten, keine Zufallskisten.

## Datei
`src/client/ui/hud/BoostPage.luau` (196 Zeilen), Schicht: Client-UI-Fenster. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[UiKit]]
- [[UiTheme]]
- [[WindowKit]]

## Genutzt von
- [[ShopWindow]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[BoostAction]] | sendet an Server |
| [[BoostState]] | empfaengt vom Server |

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_08_Keine_Glyphen]]
