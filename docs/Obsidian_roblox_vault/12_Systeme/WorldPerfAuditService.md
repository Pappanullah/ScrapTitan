---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/WorldPerfAuditService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# WorldPerfAuditService

TL;DR: Overhaul 72 Pillar 6: Top-N Heavy-Model Deko-Audit. Einmaliger Pass (nie in Heartbeat/RenderStepped). Nur Namenspraefix-Whitelist; interaktive/ kollisionskritische Teile (Prompts, Click, Break-Groups, Wracks, begehbare Parts) bleiben unveraendert.

## Datei
`src/server/services/WorldPerfAuditService.luau` (134 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Genutzt von
- [[AdminTestService]]
- [[Server_Init]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: keine
- Erwaehnt in Lune-Test(s): 19

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
