---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/AssetHydratorService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# AssetHydratorService

TL;DR: Laedt fehlende Assets per InsertService nach ReplicatedStorage.Assets, setzt Anker und Kollision, wendet PBR-Materialien an und schreibt das Attribut HydratedAssetCount.

## Datei
`src/server/services/AssetHydratorService.luau` (81 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Genutzt von
- [[Server_Init]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: keine

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
