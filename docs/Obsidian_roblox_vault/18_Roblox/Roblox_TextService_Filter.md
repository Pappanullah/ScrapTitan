---
type: roblox
status: aktuell
beweisstufe: D
bereich: roblox
tags: [roblox, roblox/niedrig]
aliases: []
quelle: Roblox-Werkzeug get_best_practices (Stand 2026-12-15) und Roblox-Dokumentation; https://create.roblox.com/docs/ui/text-filtering.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-01-15
---

# Roblox_TextService_Filter

TL;DR: Text, den Spieler schreiben und andere sehen (Schilder, Haustier-Namen, Titel), muss serverseitig mit TextService gefiltert werden, hoechstens eine Eingabe pro Spieler und Minute.

## Was es ist
Text, den Spieler schreiben und andere sehen (Schilder, Haustier-Namen, Titel), muss serverseitig mit TextService gefiltert werden, hoechstens eine Eingabe pro Spieler und Minute.

## APIs
TextService:FilterStringAsync(), TextFilterResult:GetNonChatStringForBroadcastAsync(), TextFilterResult:GetNonChatStringForUserAsync(), TextChatService

## Ersetzt (aelterer Weg)
Ungefilterter Spielertext; unbegrenzte Namens-Aenderungen; `GetChatForUserAsync`.

## Leitlinie von Roblox (zusammengefasst)
Auf dem Server `FilterStringAsync(text, player.UserId)` in `pcall`; bei Fehler nichts anzeigen; gespeicherten Text beim Beitritt neu filtern; eine Eingabe pro 60 s erzwingen. Eigener fester Text braucht keinen Filter.

Doku: https://create.roblox.com/docs/ui/text-filtering.md

## Stand in SCRAP TITAN
- `TextService` kommt im Code nicht vor (0 Treffer). TextBoxen gibt es in `QuestWindow` (Code-Eingabe), `DevConsoleWindow` (nur Besitzer) und `LanguageController` (Uebersetzung). Spieler-Text, den andere sehen, wurde nicht gefunden (Stufe D, nur Suche nach `TextBox`).

## Bewertung fuer das Projekt
Niedrig, solange es keine Spieler-Namen oder -Schilder gibt. Wird so etwas gebaut (Haustier-Namen, Team-Namen), ist der Filter Pflicht.

## Siehe auch
[[Roblox_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Systeme_Uebersicht]], [[QuestService]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
