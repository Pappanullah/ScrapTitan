---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/ContextOfferService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# ContextOfferService

TL;DR: Overhaul 73: Kontext-Offer-Engine (fair monetarisieren). Regeln: max. 1 Offer pro 90 s und Spieler, nie in den ersten 60 s nach Join, nie waehrend eines Boss-Telegraphs. Trigger: K.O.-Verlust (ExtractionRiskService), Carry >= 95 % (-> 2x Carry Pass), Upgrade fast bezahlbar (reiner Hinweis).

## Datei
`src/server/services/ContextOfferService.luau` (194 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[PlayerDataService]]

## Genutzt von
- [[AdminTestService]]
- [[DockVisualProgressionService]]
- [[ExtractionRiskService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ContextOffer]] | sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`
- Erwaehnt in Lune-Test(s): 19

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
