---
type: roblox
status: aktuell
beweisstufe: D
bereich: roblox
tags: [roblox, roblox/mittel]
aliases: []
quelle: Roblox-Werkzeug get_best_practices (Stand 2026-12-15) und Roblox-Dokumentation; https://create.roblox.com/docs/cloud-services/data-stores/right-to-be-forgotten.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-01-15
---

# Roblox_User_IDs_in_Keys

TL;DR: Fuer automatisches Loeschen auf Wunsch (RTBF) muessen Datenspeicher-Schluessel die UserId in einem festen Muster enthalten, z. B. `User_{UserId}`, und im Creator Hub registriert sein.

## Was es ist
Fuer automatisches Loeschen auf Wunsch (RTBF) muessen Datenspeicher-Schluessel die UserId in einem festen Muster enthalten, z. B. `User_{UserId}`, und im Creator Hub registriert sein. Dies ist eine Beta-Funktion: sie ist moeglicherweise in diesem Place nicht aktiv.

## APIs
Player.UserId, GlobalDataStore:SetAsync(), GlobalDataStore:UpdateAsync(), DataStoreKeyInfo:GetUserIds(), GlobalDataStore:IncrementAsync()

## Ersetzt (aelterer Weg)
Schluessel aus Namen oder Zufalls-IDs, ein gemeinsamer Schluessel fuer viele Spieler, Loeschen von Hand.

## Leitlinie von Roblox (zusammengefasst)
Schluessel als fester Praefix plus numerische UserId; `{player.UserId}` als `userIds`-Argument an `SetAsync` und als zweiten Rueckgabewert in `UpdateAsync`-Funktionen. Geloescht wird erst, wenn der Nutzer unter Creator Hub, Data Stores Manager, RTBF Deletion eine Vorlage anlegt.

Doku: https://create.roblox.com/docs/cloud-services/data-stores/right-to-be-forgotten.md

## Stand in SCRAP TITAN
- `DataService` benutzt Schluessel `"Player_" .. tostring(player.UserId)` (Zeile 371 und 419), also festen Praefix plus UserId. Die `userIds`-Argumente in `UpdateAsync` wurden nicht gefunden (Stufe D, Zeilen 430 und 473 nicht auf `userIds` untersucht).
- Das Schema bleibt eingefroren (`SCHEMA_VERSION = 6`, Gesetz 10); Schluesselnamen aendern waere ein Schema-Eingriff.

## Bewertung fuer das Projekt
Mittel (Recht). Der Schluessel `"Player_" .. tostring(player.UserId)` (`DataService.luau:371`) hat bereits festen Praefix plus UserId (Stufe D); offen ist die Registrierung im Creator Hub und das Mitgeben der UserIds. Beta, evtl. nicht aktiv.

## Siehe auch
[[Roblox_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Systeme_Uebersicht]], [[DataService]], [[Gesetz_10_Schema_Version]], [[Entscheidung_Speicher_Test]]
