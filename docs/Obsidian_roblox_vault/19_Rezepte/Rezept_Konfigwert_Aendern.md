---
type: rezept
status: aktuell
beweisstufe: D
bereich: werkzeuge
tags: [rezept]
aliases: []
quelle: CLAUDE.md Abschnitt 3; docs/Obsidian_roblox_vault/14_Konfig
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Rezept_Konfigwert_Aendern

TL;DR: Konfigwerte stehen in `src/shared/config/`; nach der Aenderung Doku-Zahlen neu erzeugen und die Pruefungen laufen lassen.

## Wann
Beim Ausbalancieren von Gegnern, Zonen, Preisen oder Zeiten.

## Voraussetzungen
Konfig-Atlas [[Konfig_Uebersicht]] zeigt Datei und Zeile.

## Schritte
1. Wert in der Konfigdatei aendern (Zeile aus dem Atlas).
2. `lune run tools/docs_zahlen_schreiben.luau` (Zahlen der Doku), `lune run tests/run_all.luau`.
3. Schlaegt eine Pruefung an, weil sie auf den alten Wert prueft: Pruefung auf den neuen Wert anpassen und dem Nutzer nennen (nie lockern, damit sie gruen wird).
4. Im Studio den Effekt messen ([[Rezept_Studio_Pruefung]]).
5. Vault-Notiz im Atlas auf den neuen Wert bringen, `geprueft_am` setzen.

## Pruefung
Pruefungen gruen, Wirkung im Spiel gemessen (Stufe B).

## Verlinkte Skills
Skill `release-pruefung`.

## Wenn es schiefgeht
Zwei Zonenlisten (EconomyConfig und WorldConfig) weichen ab: erst klaeren, welche gilt ([[Vorfall_Zwei_Zonenlisten]]).

## Siehe auch
[[Rezepte_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Konfig_Uebersicht]], [[Vorfall_Zwei_Zonenlisten]], [[Rezept_Release_Gate]], [[Rezept_Studio_Pruefung]]
