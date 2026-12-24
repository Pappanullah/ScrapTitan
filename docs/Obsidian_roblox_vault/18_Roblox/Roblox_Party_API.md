---
type: roblox
status: aktuell
beweisstufe: D
bereich: roblox
tags: [roblox, roblox/niedrig]
aliases: []
quelle: Roblox-Werkzeug get_best_practices (Stand 2026-12-15) und Roblox-Dokumentation; https://create.roblox.com/docs/reference/engine/classes/SocialService.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-01-15
---

# Roblox_Party_API

TL;DR: `Player.PartyId` zeigt dem Server, welche Spieler ueber Roblox-Party zusammen beigetreten sind; mit `SocialService` bleiben Gruppen zusammen (Team, Spawn, Server, Teleport).

## Was es ist
`Player.PartyId` zeigt dem Server, welche Spieler ueber Roblox-Party zusammen beigetreten sind; mit `SocialService` bleiben Gruppen zusammen (Team, Spawn, Server, Teleport).

## APIs
Player.PartyId, SocialService:GetPlayersByPartyId(), SocialService:GetPartyAsync(), TeleportService:TeleportAsync(), TeleportOptions.ReservedServerId

## Ersetzt (aelterer Weg)
Veraltetes `TeleportPartyAsync`, Gruppen nach Freundeslisten, einzelnes Teleportieren.

## Leitlinie von Roblox (zusammengefasst)
`PartyId` nur auf dem Server lesen (leer ausserhalb einer Party); Party in einem `TeleportAsync`-Aufruf mit allen Mitgliedern verschieben; im Party Simulator testen.

Doku: https://create.roblox.com/docs/reference/engine/classes/SocialService.md

## Stand in SCRAP TITAN
- `PartyId` und `SocialService` kommen im Code nicht vor (0 Treffer). Das Spiel hat eigenes Crew-System (`CrewService`, 3 Plaetze).

## Bewertung fuer das Projekt
Niedrig: waere fuer Koop (`CoopExtractionService`) ein Zusatz.

## Siehe auch
[[Roblox_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Systeme_Uebersicht]], [[CrewService]], [[CoopExtractionService]]
