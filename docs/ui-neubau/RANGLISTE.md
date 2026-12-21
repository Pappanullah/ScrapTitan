# Rangliste in der Spielerliste (M-0440)

1. Dienst: src/server/services/RankStatService.luau, gestartet in src/server/init.server.luau (nach LeaderboardService).
2. Zahl: besiegte Titanen (Spielstand-Feld titanCount, steigt nur). Keine neuen Felder, SCHEMA_VERSION bleibt 6.
3. Ordner leaderstats mit Zahl "Titans" fuer den Reiter Here; der Speicher heisst ScrapTitan_TitanRank_v1, Schluessel ist die Spieler-Nummer.
4. Schreiben hoechstens alle 60 Sekunden je Spieler und einmal beim Verlassen. In Studio wird nichts gespeichert.
5. Nutzer-Schritte (der Agent darf das nicht selbst tun):
6. Klick 1: create.roblox.com oeffnen, Dein Spiel waehlen, links "Datenspeicher" (Data Stores) anklicken.
7. Klick 2: Den Eintrag "ScrapTitan_TitanRank_v1" suchen (erscheint erst, nachdem das veroeffentlichte Spiel einmal Werte geschrieben hat) und anklicken.
8. Klick 3: Bei dem Speicher "Bestenliste aktivieren" (Active leaderboard) einschalten.
9. Klick 4: Speichern bestaetigen. Klick 5: Im Spiel Tab druecken und die Reiter Freunde / Global pruefen.
10. Hinweis: Die Reiter fuellen sich erst nach dem ersten Schreiben; das dauert bis zu einer Minute nach dem Beitritt.
