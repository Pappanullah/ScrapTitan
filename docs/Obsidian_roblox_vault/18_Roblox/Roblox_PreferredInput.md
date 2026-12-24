---
type: roblox
status: aktuell
beweisstufe: D
bereich: roblox
tags: [roblox, roblox/niedrig]
aliases: []
quelle: Roblox-Werkzeug get_best_practices (Stand 2026-12-15) und Roblox-Dokumentation; https://create.roblox.com/docs/input.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-01-15
---

# Roblox_PreferredInput

TL;DR: `UserInputService.PreferredInput` sagt, ob der Spieler vor allem Tastatur und Maus, Gamepad oder Touch nutzt, und aktualisiert sich beim Wechsel.

## Was es ist
`UserInputService.PreferredInput` sagt, ob der Spieler vor allem Tastatur und Maus, Gamepad oder Touch nutzt, und aktualisiert sich beim Wechsel.

## APIs
UserInputService.PreferredInput, Enum.PreferredInput.KeyboardAndMouse, Enum.PreferredInput.Gamepad, Enum.PreferredInput.Touch, InputAction.PreferredBinding, UserInputService:GetStringForKeyCode(), UserInputService:GetImageForKeyCode()

## Ersetzt (aelterer Weg)
`TouchEnabled`-Pruefungen, `LastInputType`-Umschalten, `KeyboardEnabled`/`GamepadEnabled` raten.

## Leitlinie von Roblox (zusammengefasst)
In einem LocalScript auf `PreferredInput` verzweigen und bei `GetPropertyChangedSignal("PreferredInput")` neu laufen lassen. Tastenbeschriftung ueber `GetStringForKeyCode` und `GetImageForKeyCode`.

Doku: https://create.roblox.com/docs/input.md

## Stand in SCRAP TITAN
- `PreferredInput` steht in 10 Dateien (16 Treffer), `TouchEnabled` kommt nicht vor (Stufe D). Das Spiel ist hier bereits nach Empfehlung gebaut.

## Bewertung fuer das Projekt
Erledigt.

## Siehe auch
[[Roblox_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Systeme_Uebersicht]], [[CutterController]], [[CutFeelV2]]
