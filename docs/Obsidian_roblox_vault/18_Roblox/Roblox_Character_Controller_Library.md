---
type: roblox
status: aktuell
beweisstufe: D
bereich: roblox
tags: [roblox, roblox/niedrig]
aliases: []
quelle: Roblox-Werkzeug get_best_practices (Stand 2026-12-15) und Roblox-Dokumentation; https://create.roblox.com/docs/characters/character-controller-library.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-01-15
---

# Roblox_Character_Controller_Library

TL;DR: Ein Luau-Charakter-Controller (`ControllerManager`) ersetzt die Humanoid-Bewegung mit einstellbaren Faehigkeiten (Laufen, Springen, Klettern, Schwimmen, Sitzen).

## Was es ist
Ein Luau-Charakter-Controller (`ControllerManager`) ersetzt die Humanoid-Bewegung mit einstellbaren Faehigkeiten (Laufen, Springen, Klettern, Schwimmen, Sitzen).

## APIs
AvatarAbilities.getAbilityConfigurationForCharacter(), AvatarAbilities.waitForAbilityManager(), AbilityManager:AddAbility(), ControllerManager, GroundController, AirController

## Ersetzt (aelterer Weg)
`Humanoid.WalkSpeed` und `JumpPower` anpassen, `Humanoid:ChangeState()`, Sprint- oder Dash-Skripte ueber UserInputService.

## Leitlinie von Roblox (zusammengefasst)
Nutzer waehlt Character Controller Library unter Avatar Settings, Movement. Feinabstimmung ueber Faehigkeits-Attribute. Eigene Faehigkeiten brauchen die Studio-Beta AvatarAbilities.

Doku: https://create.roblox.com/docs/characters/character-controller-library.md

## Stand in SCRAP TITAN
- `WalkSpeed` steht in 30 Dateien (59 Treffer), z. B. `SprintController`; `JumpPower` kommt nicht vor (Stufe D). Das Spiel steuert Tempo ueber Humanoid.

## Bewertung fuer das Projekt
Niedrig: es gibt keine Abschaltung; ein Wechsel waere ein grosser Eingriff in Sprint, Hoverboard, Rutschen.

## Siehe auch
[[Roblox_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Systeme_Uebersicht]], [[SprintController]], [[HoverboardController]]
