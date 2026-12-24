---
type: roblox
status: aktuell
beweisstufe: D
bereich: roblox
tags: [roblox, roblox/niedrig]
aliases: []
quelle: Roblox-Werkzeug get_best_practices (Stand 2026-12-15) und Roblox-Dokumentation; https://create.roblox.com/docs/input/input-action-system.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-01-15
---

# Roblox_Input_Action_System

TL;DR: `InputContext` und `InputAction` buendeln Tastatur-, Gamepad- und Touch-Bindings, ein Handler laeuft auf allen Geraeten. `ContextActionService` wird eingestellt.

## Was es ist
`InputContext` und `InputAction` buendeln Tastatur-, Gamepad- und Touch-Bindings, ein Handler laeuft auf allen Geraeten. `ContextActionService` wird eingestellt.

## APIs
InputContext, InputAction, InputBinding

## Ersetzt (aelterer Weg)
`ContextActionService:BindAction()`, `UserInputService.InputBegan` fuer Spielaktionen, Code je Geraet.

## Leitlinie von Roblox (zusammengefasst)
InputContexts in ReplicatedStorage, je InputAction ein Binding je Geraet; `Pressed` oder `StateChanged` im Client-Script. Der Nutzer stellt `Workspace.PlayerScriptsUseInputActionSystem` auf Enabled.

Doku: https://create.roblox.com/docs/input/input-action-system.md

## Stand in SCRAP TITAN
- `InputAction`, `InputContext`, `ContextActionService`, `BindAction` und `TouchEnabled` kommen im Code nicht vor (0 Treffer). `UserInputService` steht in 21 Dateien, `PreferredInput` in 10 (Stufe D).
- `Workspace.PlayerScriptsUseInputActionSystem` war per Skript nicht lesbar (unbekannt).

## Bewertung fuer das Projekt
Niedrig: `ContextActionService` wird nicht benutzt, es gibt nichts zu migrieren. Neue Eingaben koennten das neue System nutzen.

## Siehe auch
[[Roblox_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Systeme_Uebersicht]], [[CutterController]], [[SprintController]], [[Roblox_PreferredInput]]
