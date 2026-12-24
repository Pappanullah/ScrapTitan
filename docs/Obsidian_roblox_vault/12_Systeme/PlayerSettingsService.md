---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/PlayerSettingsService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# PlayerSettingsService

TL;DR: O76 D: laedt und speichert die Optionen eines Spielers.

## Datei
`src/server/services/PlayerSettingsService.luau` (71 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[DataService]]
- [[PlayerDataService]]

## Genutzt von
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[UpdateSetting]] | empfaengt vom Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
