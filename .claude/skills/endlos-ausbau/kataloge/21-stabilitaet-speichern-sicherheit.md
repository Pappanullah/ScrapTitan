# Katalog 21: Stabilität, Speichern, Sicherheit (Kürzel ST)
Ja = erfüllt, Nein = Mangel.


## Konsole
- ST-01 Gibt es keine eigenen Fehler auf dem Server?
- ST-02 Gibt es keine eigenen Fehler auf dem Client?
- ST-03 Gibt es keine eigenen Warnungen auf dem Server?
- ST-04 Gibt es keine eigenen Warnungen auf dem Client?
- ST-05 Ist jeder ausgeblendete fremde Fehler benannt und begründet?
- ST-06 Gibt es keine „Infinite yield“-Warnungen?
- ST-07 Gibt es keine Testausgaben im Normalbetrieb?

## Prüfungen
- ST-08 Zeigt selene 0 Fehler, 0 Warnungen?
- ST-09 Ist stylua sauber bei geänderten Dateien?
- ST-10 Ist das Release-Gate grün?
- ST-11 Ist der Kampftest grün?
- ST-12 Ist Zeile 1 jeder Datei `--!strict`?
- ST-13 Wurde keine Prüfung geändert, damit sie grün wird?

## Speichern
- ST-14 Lädt ein neuer Spielstand?
- ST-15 Lädt ein alter Spielstand ohne neue Felder?
- ST-16 Lädt ein kaputter Spielstand ohne Absturz und ohne Überschreiben?
- ST-17 Wird nie geschrieben, wenn das Lesen scheiterte?
- ST-18 Überlebt Geld einen Neustart?
- ST-19 Überleben Aufwertungen einen Neustart?
- ST-20 Überleben Gegenstände und Sammlung einen Neustart?
- ST-21 Überleben Aufgaben- und Tagesstände einen Neustart?
- ST-22 Überleben Geheimnis-Funde einen Neustart?
- ST-23 Überleben Einstellungen einen Neustart?
- ST-24 Wird beim Verlassen gespeichert?
- ST-25 Wird beim Serverende gespeichert?
- ST-26 Ist ein doppelter Server-Zugriff gesperrt?
- ST-27 Ist `SCHEMA_VERSION` gleich 6?
- ST-28 Ist nichts gespeichert, was DataStores nicht können (Color3, Instanzen)?

## Mitten drin
- ST-29 Gibt Tod beim Schneiden keinen Fehler und hängt nichts?
- ST-30 Gilt dasselbe für Tod beim Verkaufen?
- ST-31 Gilt dasselbe für Tod beim Reisen?
- ST-32 Gilt dasselbe für Tod bei offenem Fenster?
- ST-33 Läuft der Server ohne Fehler, wenn man beim Schneiden verlässt?
- ST-34 Läuft er ohne Fehler beim Verlassen während eines Ereignisses?
- ST-35 Läuft er ohne Fehler beim Verlassen während eines Kaufs?
- ST-36 Ist Teleport während einer Aktion fehlerfrei?
- ST-37 Ist ein Titan-Wechsel während einer Aktion fehlerfrei?
- ST-38 Entstehen bei zweimaligem schnellem Wiedereinsteigen keine doppelten Anzeigen oder Verbindungen?

## Sicherheit
- ST-39 Prüft der Server jede Aktion, die Geld gibt?
- ST-40 Prüft er jede Aktion, die Beute gibt?
- ST-41 Ist jedes Remote vom Client begrenzt (Rate-Limiter)?
- ST-42 Prüft jedes Remote die Typen seiner Werte?
- ST-43 Werden NaN, unendlich und negative Zahlen abgewiesen?
- ST-44 Prüft der Server Abstand, wo Nähe nötig ist?
- ST-45 Prüft er, ob der Spieler lebt?
- ST-46 Hat jeder ProximityPrompt SecurityAudit, Limiter, Abstandsprüfung und Cleanup?
- ST-47 Entscheidet nie der Client über Preise oder Belohnungen?
- ST-48 Kann man keine Belohnung zweimal anfordern?
- ST-49 Sind Admin- und Testfunktionen für Spieler unerreichbar?
- ST-50 Sind keine Schlüssel oder Geheimnisse im Code oder in Protokollen?
- ST-51 Sind Robux-Käufe idempotent (Beleg nur einmal gutgeschrieben)?
- ST-52 Wird ein Kauf erst bestätigt, wenn er gespeichert ist?

## Technik
- ST-53 Gibt es keine zirkulären Verweise zwischen Modulen?
- ST-54 Hat jede Verbindung je Spieler ein Cleanup bei Austritt?
- ST-55 Hat jede Endlos-Schleife Schutz gegen Fehler (ein Fehler beendet sie nicht)?
- ST-56 Läuft ein Dienst weiter, wenn ein Modell fehlt?
- ST-57 Funktioniert der Start auch, wenn DataStore nicht erreichbar ist?
- ST-58 Stimmt der Stand in Studio mit dem im Repo überein?
- ST-59 Ist alles committet und gepusht?
- ST-60 Ist der Ort in Studio gespeichert (Versionsnummer notiert)?
- ST-61 Gibt es keine Handänderungen in Studio, die im Repo fehlen?
- ST-62 Lässt sich der vorige Stand per Git wiederherstellen?
