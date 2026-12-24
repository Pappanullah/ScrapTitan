---
type: roblox
status: aktuell
beweisstufe: D
bereich: roblox
tags: [roblox, roblox/niedrig]
aliases: []
quelle: Roblox-Werkzeug get_best_practices (Stand 2026-12-15) und Roblox-Dokumentation; https://create.roblox.com/docs/parts/procedural-models.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-01-15
---

# Roblox_Procedural_Models

TL;DR: Ein `ProceduralModel` baut seine Teile neu, wenn Groesse oder Attribute sich aendern, im Studio und im laufenden Spiel.

## Was es ist
Ein `ProceduralModel` baut seine Teile neu, wenn Groesse oder Attribute sich aendern, im Studio und im laufenden Spiel.

## APIs
ProceduralModel, ProceduralModel.Generator, ProceduralModel.Size, ProceduralModel.GenerationError, ProceduralModel:WaitForGenerationAsync(), ProceduralModel:ForceGeneration()

## Ersetzt (aelterer Weg)
Einmalige Schleifen, die Teile setzen; Neuaufbau je Groesse; Skripte, die bei Attributaenderung neu bauen.

## Leitlinie von Roblox (zusammengefasst)
Neues ProceduralModel ohne Vorlage, `Size` setzen, `Generator` auf ein ModuleScript mit `Attributes` und `OnGenerate(params, targetContainer)`. Teile nur an `targetContainer` haengen, in Schleifen `params:Pause()`, `GenerationError` pruefen.

Doku: https://create.roblox.com/docs/parts/procedural-models.md

## Stand in SCRAP TITAN
- `ProceduralModel` steht in `DockService` (4 Treffer, Stufe D). Der Rest der Welt wird in `WorldBuilderService` per Code gebaut.

## Bewertung fuer das Projekt
Niedrig.

## Siehe auch
[[Roblox_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Systeme_Uebersicht]], [[DockService]], [[WorldBuilderService]]
