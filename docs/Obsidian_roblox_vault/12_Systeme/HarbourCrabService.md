---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/HarbourCrabService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# HarbourCrabService

TL;DR: Schrott-Krabbe: eigener Gegner in der Hafen-Arena. Erst Beine und Scheren abschneiden, dann den Panzer knacken. Sie laeuft auf Spieler zu und schlaegt mit angekuendigten Hieben. Aufbau: ein verankerter Root, alles andere per Weld daran (nur der Root wird bewegt).

## Datei
`src/server/services/HarbourCrabService.luau` (832 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[CarryService]]
- [[PlayerDataService]]

## Genutzt von
- [[SalvageService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ActionFeed]] | sendet an alle Clients |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
