---
type: roblox
status: aktuell
beweisstufe: D
bereich: roblox
tags: [roblox, roblox/niedrig]
aliases: []
quelle: Roblox-Werkzeug get_best_practices (Stand 2026-12-15) und Roblox-Dokumentation; https://create.roblox.com/docs/reference/engine/classes/Camera.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-01-15
---

# Roblox_Orthographic_Camera

TL;DR: Beta: `Camera.ProjectionType = Orthographic` entfernt die Perspektive fuer 2D, Isometrie und Draufsicht. Veroeffentlichte Spiele koennen es noch nicht benutzen.

## Was es ist
Beta: `Camera.ProjectionType = Orthographic` entfernt die Perspektive fuer 2D, Isometrie und Draufsicht. Veroeffentlichte Spiele koennen es noch nicht benutzen. Dies ist eine Beta-Funktion: sie ist moeglicherweise in diesem Place nicht aktiv.

## APIs
Camera.ProjectionType, Camera.OrthographicSize, Camera.OrthographicMode, Camera.ViewStretch

## Ersetzt (aelterer Weg)
Sichtfeld 1 mit weit entferntem Kamerastandpunkt; Zoom per Entfernung.

## Leitlinie von Roblox (zusammengefasst)
Beta-Funktion im Studio einschalten (File, Beta Features). Zoom ueber `OrthographicSize`. In einem Client-Skript setzen. Veroeffentlichte Spiele koennen sie noch nicht nutzen.

Doku: https://create.roblox.com/docs/reference/engine/classes/Camera.md

## Stand in SCRAP TITAN
- `ProjectionType` kommt im Code nicht vor (0 Treffer). SCRAP TITAN ist ein 3D-Spiel in Perspektive.

## Bewertung fuer das Projekt
Nicht relevant.

## Siehe auch
[[Roblox_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Systeme_Uebersicht]], `CameraController`
