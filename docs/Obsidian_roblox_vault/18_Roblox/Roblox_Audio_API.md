---
type: roblox
status: aktuell
beweisstufe: D
bereich: roblox
tags: [roblox, roblox/niedrig]
aliases: []
quelle: Roblox-Werkzeug get_best_practices (Stand 2026-12-15) und Roblox-Dokumentation; https://create.roblox.com/docs/audio/objects.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-01-15
---

# Roblox_Audio_API

TL;DR: Modulares Audio: `AudioPlayer` ueber `Wire` zu `AudioEmitter` (3D), `AudioDeviceOutput` (2D) und Effekten; ein `AudioListener` hoert 3D-Audio.

## Was es ist
Modulares Audio: `AudioPlayer` ueber `Wire` zu `AudioEmitter` (3D), `AudioDeviceOutput` (2D) und Effekten; ein `AudioListener` hoert 3D-Audio.

## APIs
AudioPlayer, Wire, AudioEmitter, AudioListener, AudioDeviceOutput, AudioDeviceInput, SoundService.DefaultListenerLocation

## Ersetzt (aelterer Weg)
`Sound`, `SoundGroup`, `SoundEffect`, `RollOffMinDistance`/`RollOffMaxDistance`, doppelte Sounds je Lautsprecher.

## Leitlinie von Roblox (zusammengefasst)
Neues Audio ueber AudioPlayer (Eigenschaft `Asset`) verdrahten; fuer 3D `SoundService.DefaultListenerLocation` setzen. `Sound` ist nicht veraltet, funktionierender Code bleibt, bekommt aber keine akustische Simulation.

Doku: https://create.roblox.com/docs/audio/objects.md

## Stand in SCRAP TITAN
- `AudioPlayer` kommt nicht vor (0 Treffer); `AudioEngineController` benutzt `SoundGroup` (11 Treffer, Stufe D). Asset-IDs liegen nur in `AsphaltAudioAssets` (Gesetz 2).

## Bewertung fuer das Projekt
Niedrig: `Sound` bleibt gueltig; Umstieg nur bei neuem Audio-Bedarf.

## Siehe auch
[[Roblox_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Systeme_Uebersicht]], [[AudioEngineController]], [[Gesetz_02_Asphalt_Whitelist]], [[Sounds]]
