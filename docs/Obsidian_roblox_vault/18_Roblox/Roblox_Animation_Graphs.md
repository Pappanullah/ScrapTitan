---
type: roblox
status: aktuell
beweisstufe: D
bereich: roblox
tags: [roblox, roblox/mittel]
aliases: []
quelle: Roblox-Werkzeug get_best_practices (Stand 2026-12-15) und Roblox-Dokumentation; https://create.roblox.com/docs/animation/graph-editor.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-01-15
---

# Roblox_Animation_Graphs

TL;DR: Ein Animationsgraph ist ein Asset, das Clips mischt und umschaltet; Skripte setzen nur Parameter mit `AnimationTrack:SetParameter`.

## Was es ist
Ein Animationsgraph ist ein Asset, das Clips mischt und umschaltet; Skripte setzen nur Parameter mit `AnimationTrack:SetParameter`.

## APIs
AnimationTrack:SetParameter(), Animator:LoadAnimation(), AnimationTrack:GetParameterDefaults(), AnimationNodeDefinition, Enum.AnimationNodeType.StateMachineNode, Enum.AnimationNodeType.Blend1DNode

## Ersetzt (aelterer Weg)
Spuren mit `AdjustWeight` mischen, Animate-Skripte aendern, Zustandsmaschinen in Skripten.

## Leitlinie von Roblox (zusammengefasst)
Auch ohne fertigen Graphen Skripte so schreiben, dass sie `track:SetParameter(name, wert)` benutzen, hoechstens 16 Zahlen- oder Wahrheitsparameter. Den Graphen baut der Nutzer im Graph Editor (Avatar-Tab).

Doku: https://create.roblox.com/docs/animation/graph-editor.md

## Stand in SCRAP TITAN
- `SetParameter` und `AdjustWeight` kommen im Code nicht vor (0 Treffer). Gegner-Animationen laufen ueber eigene Clips (`EnemyAnimController`, Schalter `ENEMY_ANIMATIONS` aus, siehe [[Schalter_Atlas]]).

## Bewertung fuer das Projekt
Mittel: Kandidat fuer die Gegner-Animation, falls die eigene Clip-Kette zu teuer fuer Handys bleibt.

## Siehe auch
[[Roblox_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Systeme_Uebersicht]], [[EnemyAnimController]], [[Schalter_Atlas]]
