---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/DevConsoleService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# DevConsoleService

TL;DR: Entwickler-Konsole (nur Besitzer): ein einziger Server-Eingang mit Aktionsliste. Jede Aktion: Besitzer-Pruefung, eigener Rate-Limiter, Typ- und Wertegrenzen, Rueckmeldung, Zuruecknehmen. Gilt nur fuer das EIGENE Profil des Besitzers. Nichts hier greift andere Spieler an.

## Datei
`src/server/services/DevConsoleService.luau` (1052 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[AnalyticsService]]
- [[BossService]]
- [[CarryService]]
- [[EnemyService]]
- [[PlayerDataService]]
- [[SecurityAudit]]
- [[TitanBossAttackService]]
- [[TitanSpawnerService]]
- [[WorldEventService]]
- [[ZoneTravelService]]

## Genutzt von
- [[AdminTestService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[DevConsoleAction]] | empfaengt vom Client |
| [[DevConsoleState]] | sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `logViolation`, `PlayerRemoving`
- Erwaehnt in Lune-Test(s): 28

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
