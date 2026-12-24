---
type: roblox
status: aktuell
beweisstufe: D
bereich: roblox
tags: [roblox, roblox/mittel]
aliases: []
quelle: Roblox-Werkzeug get_best_practices (Stand 2026-12-15) und Roblox-Dokumentation; https://create.roblox.com/docs/reference/engine/classes/Player.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-01-15
---

# Roblox_Player_Presence

TL;DR: Mobile-Spieler koennen beim Laden einen Video-Werbespot sehen; `PlayerAdded` feuert lange vor dem Spielstart. `Player.Presence == Connected` zeigt, dass das Geraet bereit ist.

## Was es ist
Mobile-Spieler koennen beim Laden einen Video-Werbespot sehen; `PlayerAdded` feuert lange vor dem Spielstart. `Player.Presence == Connected` zeigt, dass das Geraet bereit ist.

## APIs
Player.Presence, Enum.PlayerPresence.Loading, Enum.PlayerPresence.Connected, Instance:GetPropertyChangedSignal(), Players.CharacterAutoLoads, Player:LoadCharacterAsync()

## Ersetzt (aelterer Weg)
Runden, Zeitgeber oder Tutorials auf `Players.PlayerAdded` starten; ein Client-Remote bei `game:IsLoaded()`; Spawn-Unverwundbarkeit zum Ueberbruecken.

## Leitlinie von Roblox (zusammengefasst)
Auf dem Server Spiel erst starten, wenn `player.Presence == Connected` (zuerst pruefen, sonst auf `GetPropertyChangedSignal("Presence")` warten). Bis dahin neutral halten, ohne Unverwundbarkeit. Die Eigenschaft wartet nicht auf Assets oder Streaming. Der erste Charakter kann spaeter kommen: auf beides warten oder `CharacterAutoLoads` ausschalten.

Doku: https://create.roblox.com/docs/reference/engine/classes/Player.md

## Stand in SCRAP TITAN
- Im Code kommt `Presence` nirgends vor (0 Treffer in `src/`, Stufe D). `PlayerDataService` und andere starten auf `Players.PlayerAdded`.
- Im Studio-Edit-Modus gemessen: `Players.CharacterAutoLoads = true`, `Workspace.StreamingEnabled = true` (Stufe B). `SpawnGuardController` faengt Durchfallen durch noch nicht geladenen Boden ab.

## Bewertung fuer das Projekt
Mittel: Der Start der ersten 60 Sekunden (Tutorial, Startpaket) sollte am Handy nicht hinter einem Werbespot ablaufen. Erst messen, ob es auftritt (Player Emulator, Show Preroll Ad).

## Siehe auch
[[Roblox_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Systeme_Uebersicht]], [[PlayerDataService]], [[TutorialService]], [[SpawnGuardController]]
