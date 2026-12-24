---
type: rezept
status: aktuell
beweisstufe: B
bereich: werkzeuge
tags: [rezept]
aliases: []
quelle: .claude/skills/vorher-nachher-foto/SKILL.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Rezept_Vorher_Nachher_Foto

TL;DR: Gleicher Standpunkt, gleiche Kamera, PC und Handy-Simulation: so wird eine sichtbare Aenderung belegt.

## Wann
Bei jedem sichtbaren Paket, das Vorher-Foto VOR der ersten Aenderung.

## Voraussetzungen
Studio im Play-Modus; Ablage `docs/neubau-360/fotos`.

## Schritte
1. Dateiname nach Schema `<thema>_vorher|nachher_<pc|handy>.jpg`.
2. Pro Aufruf EINE `RenderStepped`-Verbindung, die `CameraType = Scriptable` und `CFrame.lookAt` setzt; Verbindung in `_G.__cam` merken und vor dem naechsten Foto trennen; am Ende `CameraType` zurueck auf Custom.
3. Ziel halten: `GetBoundingBox` des Modells. Gegner nicht in Schnittreichweite stellen (Auto-Schnitt zerlegt sie): 30 Studs Abstand.
4. Handy: `StudioDeviceSimulatorService:SetDeviceAsync("iphone_17_pro")` und `SetOrientationAsync(LandscapeLeft)` VOR Play; am Ende `StopSimulationAsync()`.
5. Kopie aus dem `tool-results`-Ordner (`mcp-Roblox_Studio-blob-*.jpg`) mit `cp` in den Fotoordner.

## Pruefung
Ein Foto belegt nur das Aussehen. Bewegung nur mit Messwerten (Positionen ueber Zeit) belegen.

## Verlinkte Skills
Skill `vorher-nachher-foto`.

## Wenn es schiefgeht
Bild schwarz: die alte Kamera-Verbindung nicht getrennt (`_G.__cam`).

## Siehe auch
[[Rezepte_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Rezept_Studio_Pruefung]], [[Rezept_Wow_Erster_Blick]], [[Fehlerklasse_Studio]]
