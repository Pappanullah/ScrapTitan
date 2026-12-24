---
type: rezept
status: aktuell
beweisstufe: D
bereich: werkzeuge
tags: [rezept]
aliases: []
quelle: src/server/services/CatapultService.luau:355-395; CLAUDE.md Gesetz 7
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Rezept_ProximityPrompt_Absichern

TL;DR: Jeder neue Prompt prueft Lebend-Zustand, Distanz und Rate-Limit auf dem Server, so wie der Ziel-Wechsel-Prompt in `CatapultService`.

## Wann
Bei jedem neuen `ProximityPrompt` (Gesetz 7).

## Voraussetzungen
`SecurityAudit` im Server-Dienst; als Vorbild `CatapultService.luau` (`CatapultCyclePrompt`).

## Schritte
1. Prompt anlegen (`ActionText`, `ObjectText`, `KeyboardKeyCode`, `MaxActivationDistance`) und `Triggered` verbinden.
2. Im Handler: `local alive = SecurityAudit.isAlive(player)`; ohne `alive` sofort `return`.
3. `SecurityAudit.isWithinDistance(player, pos, 16, "<Tag>")`; bei `false` `return`.
4. Limiter aus `SecurityAudit.createLimiter` mit `consume(player, 1)`; bei `false` `return`.
5. `Players.PlayerRemoving`: `limiter.clear(player)` und eigene Tabellen je Spieler leeren.

## Pruefung
Prompt aus grosser Entfernung oder als Toter ausloesen: nichts geschieht (Stufe C, wenn per Skript getestet).

## Verlinkte Skills
Gesetz 7 in [[Gesetze_Uebersicht]].

## Wenn es schiefgeht
Prompt laesst sich aus der Ferne ausnutzen: Entfernungspruefung fehlt oder ist groesser als 16.

## Siehe auch
[[Rezepte_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[CatapultService]], [[SecurityAudit]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
