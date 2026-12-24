---
type: gesetz
status: aktuell
beweisstufe: C
bereich: assets
gesetz: 2
tags: [gesetz]
aliases: [Asphalt-Whitelist]
quelle: CLAUDE.md Abschnitt 2, tests/run_all.luau:165 und :578
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gesetz 2: rbxassetid nur in zwei Dateien

TL;DR: Nur AsphaltPbrAssets.luau und AsphaltAudioAssets.luau duerfen rbxassetid:// enthalten. Alles andere hat 0 Treffer.

## Text
`rbxassetid://` steht ausschliesslich in `src/shared/config/AsphaltPbrAssets.luau` und `src/shared/config/AsphaltAudioAssets.luau`. Sonst 0 Treffer (`RBXASSETID_HITS == 0`).

## Warum
Asset-IDs entstehen per Asphalt-Sync an einer Stelle. Streuen sie im Code, sind sie nicht mehr nachpruefbar (Stufe D).

## Pruefbefehl
- Test 3 (0 Treffer ausserhalb der Whitelist) und Test 10 (jede ID steht in `assets/asphalt_generated/asphalt.luau`; 24.12.2026: 518 Verweise gegen 511 Eintraege geprueft), Stufe C
- Release-Gate `RBXASSETID_HITS=0`
- Keine asphalt-Befehle und nie `ASPHALT_API_KEY` ausgeben (siehe [[Gesetz_11_Shell_und_Geheimnisse]])

## Fundstellen im Code
- `src/shared/config/AsphaltPbrAssets.luau`
- `src/shared/config/AsphaltAudioAssets.luau`
- Modelle laufen ueber [[AssetRegistry]] (Test 1: Register und FBX-Dateien 1:1, 188 zu 188)

## Bekannte Verstoesse und Luecken
Keine bekannt. Neue FBX, PNG oder OGG verlangen Asset-Sync, siehe [[Gesetz_12_Release_Gate]].

## Siehe auch
[[Gesetze_Uebersicht]], [[Gesetz_01_Strict]], [[Gesetz_12_Release_Gate]], [[Sounds]], [[Fallstricke]]
