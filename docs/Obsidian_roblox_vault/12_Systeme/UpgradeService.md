---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/UpgradeService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# UpgradeService

TL;DR: BuyUpgrade-Handler: prueft die Upgrade-ID, zieht Cash ab, setzt die Stufe, aktualisiert Laufgeschwindigkeit und bei CutterPower das Werkzeug, mit Rate-Limiter.

## Datei
`src/server/services/UpgradeService.luau` (80 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[AnalyticsService]]
- [[CarryService]]
- [[PlayerDataService]]
- [[SecurityAudit]]
- [[ToolVisualService]]
- [[TutorialService]]

## Genutzt von
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[BuyUpgrade]] | empfaengt vom Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `logViolation`, `PlayerRemoving`
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
