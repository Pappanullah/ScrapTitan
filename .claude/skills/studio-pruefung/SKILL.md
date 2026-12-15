---
name: studio-pruefung
description: Aenderungen im laufenden Spiel (Roblox Studio) pruefen und messen: Play starten, Rauchtest, Fehler lesen, Bildrate messen, Server-Schnittstellen angreifen, Bilder aufnehmen. Nach jeder Aenderung an src/ benutzen.
---

# Studio-Pruefung (Stufe B/C, nie "sieht gut aus")

1. `list_roblox_studios` (die ID wechselt je Sitzung), dann `start_stop_play` mit `is_start: true`. Nach der Pruefung wieder stoppen (nur was du gestartet hast).
2. Rauchtest: Client `TextChatService.TextChannels.RBXGeneral:SendAsync("/smoketest")`, 20 s warten. Server: `LogService:GetLogHistory()` zaehlen: `SMOKE_PASS` (zuletzt 37) und kein `SMOKE_FAIL`, dazu Fehler (`MessageError`) zaehlen: muss 0 sein.
3. Titanen: Chat `/spawntitan mk1`..`mk5`. NIE ein Dienst-Modul per `require` im Execute laden und dort Dinge ausfuehren (laedt eine zweite Kopie, erzeugt z. B. einen zweiten `ActiveTitan`).
4. Schnitt: `user_keyboard_input` (Client) `keyDown` E, 3000 ms warten, `keyUp`. Titan-Leben, Tasche, Serie im Bild ablesen.
5. Bilder: `screen_capture` mit `camera_position` und `look_at_position` (fester Standpunkt, z. B. 0/22/40 nach 0/13/0). Studio-Fenster ist klein (1314x415): Handy-Format ist nur Aussehen = B, Leistung = C.
6. Fenster oeffnen: LocalPlayer-Attribut `QAOpenModal` auf Shop/Index/Quests/Social/Skills/Daily/Settings/Pass/Style/DroneFusion setzen. Klicks per `user_mouse_input` auf Knoepfe gehen oft nicht; Kaeufe stattdessen ueber die Remote (`BuyUpgrade:FireServer("CarryCapacity")`).
7. Bildrate: auf dem Client 5 s `RenderStepped` sammeln (Mittel, 95-%-Wert). Das ist ein PC-Wert, kein Handy-Wert.
8. Angriff: alle `RemoteEvent`s mit NaN, unendlich, -1, 2^53, 5000 Zeichen, Tabellen, Instanzen feuern; danach Server-Fehler = 0 und Geld unveraendert (ausser erlaubte Aufrufe ohne Argument).
9. Studio-Speicher ist nur Arbeitsspeicher (Fallback); trotzdem `/givecash` und Aehnliches nur zum Testen.
10. Ergebnis immer mit Beweisstufe schreiben (A Nutzer-Geraet, B Spiel gesehen, C Skript/Simulation, D Code, E Vermutung).
