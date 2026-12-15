# Entwickler-Konsole (DEV)

Ein Fenster im Spiel, mit dem nur du (der Besitzer) dein eigenes Profil und später auch Welt und Anzeige einstellen kannst. Alles läuft über Knöpfe, du musst keine Chat-Befehle kennen.

## So öffnest du sie (höchstens 5 Schritte)
1. Starte das Spiel in Studio (grüner Pfeil).
2. Drücke die Taste `F9` **oder** tippe links in der Mitte auf den gelben Knopf `⚙ DEV` **oder** schreibe im Chat `/dev`.
3. Oben siehst du einen **roten Streifen**: „TEST-SPEICHER“. Dann ist dein echter Spielstand sicher.
4. Tippe einen Reiter an und drücke einen Knopf. Unten steht, was passiert ist.
5. Falsch gedrückt? Tippe unten rechts auf **Zurücknehmen**.

## Wer darf sie benutzen?
- Im Studio: jeder, der dort testet.
- Live im Spiel: nur du, der Besitzer des Spiels (`game.CreatorId`), oder UserIds, die du selbst in `CREATOR_USER_IDS` in [DevConsoleService.luau](../src/server/services/DevConsoleService.luau) einträgst.
- Alle anderen Spieler bekommen die Konsole nicht: der Server baut ihnen nichts auf, und jeder Versuch wird im Log als `NotOwner` vermerkt.

## Sicherheit (vom Server erzwungen)
- Der Client schickt nur einen Namen („cash_add“) und eine Zahl. Der **Server** prüft Besitzer, Typ, Wertebereich und Tempo (Rate-Limiter) und führt erst dann aus.
- Live ist standardmäßig **gesperrt**: Du musst in den Einstellungen zweimal tippen (mindestens 3 Sekunden Abstand). Dann ist es 2 Minuten frei.
- Jede Änderung merkt sich vorher den Stand (bis zu 20 Schritte) → **Zurücknehmen**.
- Nichts davon betrifft andere Spieler.

## Reiter (Stand)
| Reiter | Inhalt | Stand |
|---|---|---|
| PROFIL | Geld, Talentpunkte, Neustarts, Talente an/aus, Ausbauten, Goldschrauben, Tagesgeschenk, Tutorial, frisches Profil, Stand sichern/zurückholen | fertig |
| LOG | Verlauf aller Aktionen zum Markieren und Kopieren | fertig |
| EINST. | Besitzer-Hinweis, LIVE freigeben/sperren | fertig |
| WELT | Titan MK1-MK5 holen, Kern freilegen, Beutel voll mit Kern / leeren, 4 Ereignisse starten, 3 Angriffszeichen (ohne Schaden), Hinbeamen (Dock, Grube, Schmiede, Katapult, Drohnen-Schmiede, 10 Schrauben), Unverwundbar, Leben voll, Tempo | fertig (Aussehen und Wirkung im Spiel gesehen) |
| ANZEIGE | 9 Fenster direkt öffnen (Konsole schließt sich), Schalter Weniger Effekte / Kein Kamerawackeln / Ton aus / Schadenszahlen aus (nur diese Sitzung, nichts wird gespeichert), Touch-Prüfer (zählt sichtbare Knöpfe unter 48 px und abgeschnittene Texte, Liste im LOG) | fertig am PC; Handy nur Aussehen |
| MESSEN | Bilder pro Sekunde (10/30/60 s: mittel, schlechtester Moment, 1 % schlecht), Zählung Partikel/Lichter/Sounds, Speicher, Ping, Geld pro Minute (1 oder 5 Min, nur Zuwachs); Ergebnis steht im Feld und im LOG | fertig am PC |
| PRÜFEN | Rauchtest-Knopf („38 PASS, 0 FAIL“), Sicherheits-Selbsttest, Server- und Client-Fehler zählen, Tipp-Angriff (30 Schnellschüsse), Fuzzer (Unsinn an alle Schnittstellen, nur Studio + Test-Speicher, Stand wird vorher gesichert und danach zurückgeholt) | fertig am PC |
| (offen) | siehe [ideen-dev-konsole.md](qualitaet/ideen-dev-konsole.md) und `docs/qualitaet/ungeprueft.md` | folgt |

## Technik
- Server: [DevConsoleService.luau](../src/server/services/DevConsoleService.luau) (Aktionsliste, `selfTest`)
- Client: [DevConsoleController.luau](../src/client/controllers/DevConsoleController.luau) (baut sich nur nach Freigabe vom Server), [DevConsoleWindow.luau](../src/client/ui/hud/DevConsoleWindow.luau)
- Remotes: `DevConsoleAction` (Client → Server), `DevConsoleState` (Server → Client)
- Der Rauchtest (`/smoketest`) führt `selfTest` aus: Nicht-Besitzer, kaputte Eingaben, LIVE-Sperre, Rate-Limiter, Zurücknehmen.
