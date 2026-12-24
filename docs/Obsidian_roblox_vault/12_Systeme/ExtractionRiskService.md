---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/ExtractionRiskService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# ExtractionRiskService

TL;DR: Extraktions-Pods in vier Zonen (Rost-Schlucht, Glut-Giesserei, Reaktor, Titan-Friedhof) mit Cash-Risiko, Interaktion mit Rate-Limiter und Trove-Aufraeumen; KO-Verlust aus EconomyConfig.

## Datei
`src/server/services/ExtractionRiskService.luau` (675 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[ContextOfferService]]
- [[DuoChallengeService]]
- [[PlayerDataService]]
- [[SecurityAudit]]

## Genutzt von
- [[AdminTestService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ExtractionJackpotFx]] | sendet an alle Clients |
| [[KoLossOffer]] | sendet an Client |
| [[LootOrbBurst]] | sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `isAlive`, `isWithinDistance`, `PlayerRemoving`
- Erwaehnt in Lune-Test(s): 15

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
