---
type: roblox
status: aktuell
beweisstufe: D
bereich: roblox
tags: [roblox, roblox/niedrig]
aliases: []
quelle: Roblox-Werkzeug get_best_practices (Stand 2026-12-15) und Roblox-Dokumentation; https://create.roblox.com/docs/parts/custom-terrain-materials.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-01-15
---

# Roblox_Custom_Terrain_Materials

TL;DR: Gelaende hat 62 Material-Slots mit Basismaterial, optionaler Variante und Tint, setzbar mit `Terrain:SetMaterialSlot`. Funktioniert in veroeffentlichten Spielen.

## Was es ist
Gelaende hat 62 Material-Slots mit Basismaterial, optionaler Variante und Tint, setzbar mit `Terrain:SetMaterialSlot`. Funktioniert in veroeffentlichten Spielen.

## APIs
Terrain:SetMaterialSlot(), Terrain:GetMaterialSlot(), Terrain:ResetMaterialSlot(), Terrain:ReadVoxelChannels(), Terrain:WriteVoxelChannels(), MaterialVariant

## Ersetzt (aelterer Weg)
`MaterialService:SetBaseMaterialOverride()` und `Terrain:SetMaterialColor()` fuer einzelne Gebiete.

## Leitlinie von Roblox (zusammengefasst)
Jedes Gebiet oder jede Schattierung bekommt einen eigenen Slot (Slots 2 bis 22 sind Standard). Fuellfunktionen malen keine Slots; im Raster Indizes lesen, setzen, schreiben.

Doku: https://create.roblox.com/docs/parts/custom-terrain-materials.md

## Stand in SCRAP TITAN
- `SetMaterialSlot`, `SetMaterialColor` und `SetBaseMaterialOverride` kommen im Code nicht vor (0 Treffer). Die Welt wird aus Teilen gebaut (`WorldBuilderService`), nicht aus Gelaende.

## Bewertung fuer das Projekt
Niedrig; relevant, falls Zonen Gelaende bekommen sollen (Bilderbuch-Optik).

## Siehe auch
[[Roblox_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Systeme_Uebersicht]], [[WorldBuilderService]], [[Zonen_Uebersicht]]
