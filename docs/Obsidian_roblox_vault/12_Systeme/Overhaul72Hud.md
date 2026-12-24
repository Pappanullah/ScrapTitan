---
type: system
status: aktuell
beweisstufe: D
bereich: ui
system: client
tags: [system/client]
aliases: []
quelle: src/client/ui/Overhaul72Hud.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Overhaul72Hud

TL;DR: Overhaul 72: HUD-Teile ausserhalb MainHud.init() (200-Register-Limit): * TitanCannonChip ("TITAN CANNON: 15s") * CoopBonusChip ("CO-OP +15%") + Friend-Join-Banner * KoSaveLootOffer (kontextuell, nur nach K.O. mit Volatile-Cargo-Verlust)

## Datei
`src/client/ui/Overhaul72Hud.luau` (325 Zeilen), Schicht: Client-UI-Modul. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[ChipStack]]
- [[ContextOfferHud]]
- [[UiTheme]]

## Genutzt von
- [[MainHud]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[FriendCoopBonusSync]] | empfaengt vom Server |
| [[KoLossOffer]] | empfaengt vom Server |
| [[StateSync]] | empfaengt vom Server |
| [[TitanCannonState]] | empfaengt vom Server |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`
- Erwaehnt in Lune-Test(s): 19

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[Gesetz_08_Keine_Glyphen]]
