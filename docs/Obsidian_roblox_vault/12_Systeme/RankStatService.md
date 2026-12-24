---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/RankStatService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# RankStatService

TL;DR: Punktestand fuer die Roblox-Spielerliste (Reiter Here / Friends / Global). Zahl: besiegte Titanen (profile.titanCount), nur steigend, keine neuen Spielstand-Felder.

## Datei
`src/server/services/RankStatService.luau` (153 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[PlayerDataService]]

## Genutzt von
- [[Server_Init]]

## Wichtige Werte (Stufe D, Datei gelesen, von Hand ergaenzt nach Blindfrage 6)
- Speichername des OrderedDataStore: `ScrapTitan_TitanRank_v1` (`RankStatService.luau:12`), Schluessel ist die UserId als Text (`:97`).
- Schreibabstand: hoechstens alle 60 Sekunden je Spieler (`WRITE_INTERVAL = 60`, Zeile 14); beim Verlassen wird einmal erzwungen. Im Studio wird nichts gespeichert.
- Die Reiter Friends und Global brauchen im Creator Hub die Einstellung "Bestenliste aktivieren" (Anleitung `docs/ui-neubau/RANGLISTE.md`, Nutzer-Schritt). Hintergrund: [[Roblox_Friends_Global_Leaderboards]], Schwesterdienst [[LeaderboardService]].

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
