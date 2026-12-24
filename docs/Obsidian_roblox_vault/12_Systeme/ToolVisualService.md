---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/ToolVisualService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# ToolVisualService

TL;DR: Baut das Werkzeug in der Spielerhand (Teile per WeldConstraint an die Hand, Massless, CanQuery false); mit Flag NEW_CUT wird nur das alte Werkzeug entfernt.

## Datei
`src/server/services/ToolVisualService.luau` (257 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[PlayerDataService]]

## Genutzt von
- [[AdminTestService]]
- [[Server_Init]]
- [[UpgradeService]]
- [[WorldBuilderService]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: keine
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
