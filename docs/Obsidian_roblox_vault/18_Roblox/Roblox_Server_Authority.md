---
type: roblox
status: aktuell
beweisstufe: D
bereich: roblox
tags: [roblox, roblox/mittel]
aliases: []
quelle: Roblox-Werkzeug get_best_practices (Stand 2026-12-15) und Roblox-Dokumentation; https://create.roblox.com/docs/projects/server-authority.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-01-15
---

# Roblox_Server_Authority

TL;DR: Der Server fuehrt das Spiel verbindlich aus, Clients sagen voraus und rollen bei Fehlern zurueck. Verhindert Tempo- und Flughacks ohne eigenes Anti-Cheat.

## Was es ist
Der Server fuehrt das Spiel verbindlich aus, Clients sagen voraus und rollen bei Fehlern zurueck. Verhindert Tempo- und Flughacks ohne eigenes Anti-Cheat.

## APIs
Workspace.AuthorityMode, RunService:BindToSimulation(), InputAction:GetState(), Instance:SetAttribute(), Animator:GetTrackByAnimationId(), Player:GetCameraState(), RunService:SetPredictionMode(), RunService.PostSimulation

## Ersetzt (aelterer Weg)
`SetNetworkOwner()` als Schutz, serverseitige Tempo- und Teleport-Pruefungen, Spielschleifen auf Heartbeat oder RenderStepped, UserInputService in der Spielsimulation.

## Leitlinie von Roblox (zusammengefasst)
Der Nutzer stellt `Workspace.AuthorityMode` auf Server. Spielcode gehoert in ein ModuleScript in ReplicatedStorage, das Script und LocalScript beide laden, gebunden mit `BindToSimulation`. Zustand in Attributen, Effekte in RenderStepped.

Doku: https://create.roblox.com/docs/projects/server-authority.md

## Stand in SCRAP TITAN
- Im Studio-Edit-Modus gemessen: `Workspace.AuthorityMode = Automatic` (Stufe B). Kein `BindToSimulation` im Code.
- `SetNetworkOwner(nil)` steht einmal in `TitanSpawnerService` (Teile geschnittener Titanen gehoeren dem Server, kein Anti-Cheat-Einsatz).
- Eigene Schutzschicht: `SecurityAudit` mit Entfernungs- und Lebend-Pruefung, Gesetz 7.

## Bewertung fuer das Projekt
Mittel: grosser Umbau, nur sinnvoll, wenn Hacks zum Problem werden. Der Skill `rbx-server-authority` beschreibt das Vorgehen.

## Siehe auch
[[Roblox_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Systeme_Uebersicht]], [[SecurityAudit]], [[TitanSpawnerService]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
