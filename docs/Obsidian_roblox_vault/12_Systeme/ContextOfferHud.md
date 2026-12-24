---
type: system
status: aktuell
beweisstufe: D
bereich: ui
system: client
tags: [system/client]
aliases: []
quelle: src/client/ui/ContextOfferHud.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# ContextOfferHud

TL;DR: Overhaul 73: Kontext-Offer-Karte (CarryFull / UpgradeNudge), Duo-Challenge-Chip, Auto-Haul-Pop. Wird von Overhaul72Hud.init() aufgerufen (MainHud bleibt unangetastet: 200-Register-Limit).

## Datei
`src/client/ui/ContextOfferHud.luau` (391 Zeilen), Schicht: Client-UI-Modul. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[UiTheme]]

## Genutzt von
- [[Overhaul72Hud]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ContextOffer]] | empfaengt vom Server |
| [[DroneHaulFx]] | empfaengt vom Server |
| [[DuoChallengeSync]] | empfaengt vom Server |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Barrierefreiheits-Schalter: `HideDamageNumbers`
- Erwaehnt in Lune-Test(s): 19

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_08_Keine_Glyphen]]
