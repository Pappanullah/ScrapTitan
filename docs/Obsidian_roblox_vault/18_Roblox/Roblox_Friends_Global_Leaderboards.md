---
type: roblox
status: aktuell
beweisstufe: D
bereich: roblox
tags: [roblox, roblox/mittel]
aliases: []
quelle: Roblox-Werkzeug get_best_practices (Stand 2026-12-15) und Roblox-Dokumentation; https://create.roblox.com/docs/players/leaderboards.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-01-15
---

# Roblox_Friends_Global_Leaderboards

TL;DR: Die Roblox-Spielerliste kann Freunde- und Global-Tabs aus einem OrderedDataStore zeigen, den man im Creator Hub registriert, ohne eigene Oberflaeche.

## Was es ist
Die Roblox-Spielerliste kann Freunde- und Global-Tabs aus einem OrderedDataStore zeigen, den man im Creator Hub registriert, ohne eigene Oberflaeche.

## APIs
DataStoreService:GetOrderedDataStore(), GlobalDataStore:UpdateAsync(), GlobalDataStore:IncrementAsync(), Player:GetFriendsWhoPlayedAsync(), GlobalDataStore:BatchGetAsync(), OrderedDataStore:GetSortedAsync()

## Ersetzt (aelterer Weg)
Eigene globale Bestenlisten, einzelne `GetAsync` je Freund, `Players:GetFriendsAsync`-Seiten.

## Leitlinie von Roblox (zusammengefasst)
Pro Spieler eine Ganzzahl in einen OrderedDataStore (Schluessel UserId) schreiben, fuer alle Spieler mit Standardwert; `leaderstats` fuer den Tab Hier; im Creator Hub registrieren und Active leaderboard einschalten (nur veroeffentlichte Spiele).

Doku: https://create.roblox.com/docs/players/leaderboards.md

## Stand in SCRAP TITAN
- `LeaderboardService` und `RankStatService` benutzen `OrderedDataStore` und `leaderstats` (Stufe D). `RankStatService` schreibt die Titan-Anzahl in den Speicher `ScrapTitan_TitanRank_v1` (hoechstens alle 60 Sekunden je Spieler); die Registrierung im Creator Hub ist Sache des Nutzers (Anleitung `docs/ui-neubau/RANGLISTE.md`). Ob sie erfolgt ist: unbekannt.

## Bewertung fuer das Projekt
Umgesetzt; offen ist nur die Registrierung im Creator Hub.

## Siehe auch
[[Roblox_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Systeme_Uebersicht]], [[LeaderboardService]], [[RankStatService]]
