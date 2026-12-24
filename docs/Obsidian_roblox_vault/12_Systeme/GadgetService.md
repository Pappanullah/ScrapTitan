---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/GadgetService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# GadgetService

TL;DR: Gadgets: Kauf- und Nutzungs-Remotes mit Limitern und Cooldowns je Spieler; Greifhaken per Raycast und Impuls sowie ein EMP-Gadget (nur Signatur gesehen).

## Datei
`src/server/services/GadgetService.luau` (387 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[AnalyticsService]]
- [[CarryService]]
- [[DockDefenseService]]
- [[PlayerDataService]]
- [[SecurityAudit]]

## Genutzt von
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[BuyGadget]] | empfaengt vom Client |
| [[GadgetVfx]] | sendet an alle Clients |
| [[UseGadget]] | empfaengt vom Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `isAlive`, `logViolation`, `PlayerRemoving`
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
