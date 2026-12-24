---
type: rezept
status: aktuell
beweisstufe: B
bereich: werkzeuge
tags: [rezept]
aliases: []
quelle: .claude/skills/studio-pruefung/SKILL.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Rezept_Studio_Pruefung

TL;DR: Jede Aenderung am Spiel wird im laufenden Studio gesehen oder gemessen und mit Beweisstufe belegt, nie mit 'sieht gut aus'.

## Wann
Nach jeder Aenderung an `src/`, bevor sie als fertig gemeldet wird.

## Voraussetzungen
Studio mit Rojo-Verbindung; [[Rezept_Smoketest]] vorher bestanden.

## Schritte
1. Titanen erzeugen per Chat: `/spawntitan mk1` bis `mk5`.
2. Schnitt ausloesen: `user_keyboard_input` (Client) `keyDown` E, 3000 ms warten, `keyUp`; Titan-Leben, Tasche und Serie im Bild ablesen.
3. Bilder: `screen_capture` mit `camera_position` und `look_at_position` (fester Standpunkt).
4. Fenster oeffnen: LocalPlayer-Attribut `QAOpenModal` auf Shop, Index, Quests, Social, Skills, Daily, Settings, Pass, Style oder DroneFusion setzen. Kaeufe nicht per Mausklick, sondern ueber die Remotes testen.
5. Bildrate: auf dem Client 5 Sekunden `RenderStepped` sammeln (Mittel und 95-Prozent-Wert). Das ist ein PC-Wert, kein Handy-Wert.
6. Angriff auf Remotes: jede `RemoteEvent` mit NaN, unendlich, -1, 2^53, 5000 Zeichen, Tabellen und Instanzen feuern; danach Server-Fehler 0 und Geld unveraendert.
7. Ergebnis mit Beweisstufe aufschreiben (A Nutzer-Geraet, B im Spiel gesehen, C Skript, D Code gelesen, E Vermutung).

## Pruefung
Das Studio-Fenster ist klein (1314 x 415): Handy-Format belegt nur das Aussehen (B), nicht die Leistung (C).

## Verlinkte Skills
Skill `studio-pruefung`.

## Wenn es schiefgeht
Foto schwarz: alte Kamera-Verbindung zeigt auf zerstoerte Modelle, siehe [[Rezept_Vorher_Nachher_Foto]]. Studio-Speicher ist nur Arbeitsspeicher (Fallback), Spielstaende im Studio gehen nicht in echte Daten.

## Siehe auch
[[Rezepte_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Rezept_Smoketest]], [[Rezept_Vorher_Nachher_Foto]], [[Entscheidung_Speicher_Test]], [[Remotes_Uebersicht]]
