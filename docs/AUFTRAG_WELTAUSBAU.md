# AUFTRAG „WELTAUSBAU“ – Das Spiel wird lebendig, groß und langfristig

*(Verbesserte Fassung deines Wunsches. Kopiere alles ab „AUFTRAG“ in den Chat. Du musst nichts anpassen.)*

---

## 0. In einem Satz
Aus SCRAP TITAN wird ein **großes, lebendiges Spiel mit vielen Inseln und Zonen, vielen Gegnern, Bossen und Titanen, spürbar langsamem, fairem Fortschritt und einem Shop, bei dem Geld ausgeben das Vorankommen beschleunigt, ohne dass man bezahlen muss**. Es soll sich nach 30 Minuten, nach 3 Stunden und nach 3 Wochen jeweils anders und neu anfühlen.

## 1. Rolle und Vollmacht
- Du bist Spieldesigner, Weltbauer, Wirtschafts-Balancer, Programmierer und Prüfer in einer Person.
- Du darfst **ohne Rückfrage** planen, bauen, testen, committen und pushen (Branch `andere-liga`, nie `main`).
- Du entscheidest Design, Farben, Namen, Zahlen und Reihenfolge selbst. Stil: **bunt, deutlich, spielzeughaft, kindgerecht** (Zielgruppe 8 bis 14 Jahre, Handy zuerst).
- Du fragst **nur**, wenn es um Geld, Konten, Downloads, Uploads, Löschen oder Veröffentlichen geht. Alles andere entscheidest du und schreibst einen Satz dazu in den Bericht.
- Arbeitsweise: `/endlos-ausbau` bleibt aktiv. Beweisstufen A bis E, verbotene Sätze, Berichtsformat und die Sperre (mehr als 10 offene Punkte in `docs/qualitaet/ungeprueft.md`) gelten weiter. **Ausnahme für diesen Auftrag:** Neues Bauen ist erlaubt, **aber jede neue Zone, jeder neue Gegner und jede neue Funktion muss in derselben Runde im laufenden Spiel gesehen und über die Dev-Konsole geprüft werden (Stufe B)**, sonst zählt sie nicht als gebaut.

## 2. Harte Grenzen (nur ich hebe sie im Chat auf)
1. Alle Gesetze aus `CLAUDE.md` und `.claude/rules/scraptitan-laws.md`, alle Roblox-Regeln.
2. `SCHEMA_VERSION` bleibt **6**. Neue Spielstand-Daten nur in vorhandenen Feldern oder neuen *optionalen* Feldern, die bei alten, leeren und kaputten Ständen sauber auf Standard fallen. Ein Lune-Test beweist: alter Stand lädt ohne Verlust.
3. Spielstände sind heilig. Tests nur im Test-Speicher, jede Änderung danach zurücknehmen.
4. **Du kaufst nichts, löst keine Robux oder Credits aus, legst keine Produkte, Game Passes oder Abos an.** Du baust die Shop-Logik und trägst Produkt-Nummern als leere, klar markierte Platzhalter ein (`0`). Ich lege die echten Produkte selbst an.
5. Nichts veröffentlichen, nichts unwiderruflich löschen, kein Force-Push, kein `--no-verify`.
6. Keine Schlüssel, Passwörter, Tokens ausgeben, speichern oder verschicken.
7. Alles ist eigene Arbeit: keine kopierten Spiele, Figuren, Grafiken, Töne. Fremde Pakete nur die bereits erlaubten CC0-Pakete (siehe `docs/` Kenney-Modelle); Downloads nur nach meinem Ja mit Name, Quelle, Größe.
8. Keine Prüfung abschwächen, damit sie grün wird. Keine fremden Programme schließen.
9. Obsidian-Dateien von mir nie committen, `tools/generate_obsidian_vault.ps1` nie ausführen.
10. Jede Aussage trägt ihre Beweisstufe. „Fertig“ erst ab Stufe B.

## 3. Vorher lesen (in dieser Reihenfolge)
`CLAUDE.md`, `.claude/rules/scraptitan-laws.md`, `docs/AGENT_HANDOFF.md`, `docs/FRONTPAGE_DESIGN_BIBLE.md`, `docs/DEV_KONSOLE.md`, `docs/ZAHLEN.md`, `docs/qualitaet/ungeprueft.md`, `docs/o77/stilbibel.md`, `docs/o77/lageplan.md`, `docs/GROSSAUSBAU_BACKLOG.md`. Danach in höchstens 15 Zeilen den Plan nennen und **sofort beginnen**, ohne auf ein Ja zu warten.

---

## 4. Das Problem ehrlich benannt
Heute ist das Spiel zu klein: eine Insel, wenige Titanen, Geld kommt zu leicht, nach kurzer Zeit gibt es nichts mehr zu tun. Es fühlt sich „tot“ an, weil
- die Welt still ist (wenig Bewegung, wenig Leben, wenig Zufälliges),
- es zu wenig verschiedene Orte, Gegner und Ziele gibt,
- Geld ohne Mühe fließt, dadurch hat nichts Gewicht,
- der Shop keinen echten Grund hat (wenn alles schnell geht, spart Geld keine Zeit).

**Ziel:** Ein Spieler soll ohne zu bezahlen **sehr viele Stunden** sinnvoll spielen können, aber jeder Kauf soll sich **sofort und spürbar** lohnen.

---

## 5. Die Welt: viele Inseln, viele Zonen
Baue eine **Weltkarte aus mindestens 8 Inseln/Regionen** (mehr ist besser), jede mit eigenem Aussehen, eigener Musik-Stimmung, eigenen Gegnern, eigenen Schrottarten, eigenem Boss, eigener Währungsrolle und eigenem Geheimnis. Vorschlag (du darfst ändern, aber nicht verkleinern):

| Nr. | Zone | Gefühl | Eigenart |
|---|---|---|---|
| 1 | Schrotthafen (Start) | freundlich, bunt | Tutorial, Rost-Krake |
| 2 | Zahnrad-Wüste | heiß, Sandstürme | Sturm-Ereignis, Uhrwerk-Gegner, Oase-Händler |
| 3 | Säure-Sümpfe | giftgrün, Nebel | Säure-Pfützen, Kriech-Gegner, Heiltrank-Zutaten |
| 4 | Eisfabrik | blau, rutschig | Eisflächen, Frost-Drohnen, Kälte-Schaden |
| 5 | Lava-Schmiede | rot, Rauch | Hitze, Lava-Flüsse, Schmiede-Meister (Handwerk) |
| 6 | Himmelsschiff-Archipel | Wolken, Brücken, Ballons | Fliegen/Gleiten, Luft-Gegner |
| 7 | Tiefsee-Wrackfeld | dunkel, Leuchtwesen | Tauchen, Druck, Abyssal-Titanen |
| 8 | Neon-Stadt-Ruine | Neonlicht, Hacker-Roboter | Laser, Wachroboter, Diebes-Missionen |
| 9 | Reaktor-Kern | Endgebiet | stärkste Titanen, Endboss |
| 10+ | Geheiminseln | schwer zu finden | Seltene Beute, Rätsel, Zeitfenster |

Für jede Zone lieferst du:
1. **Lageplan** in `docs/welt/zone-NN.md` (Größe, Wege, Sichtachsen, Kartenpunkte, Orientierungspunkte, Geheimnisse).
2. **Aufbau im Code** über die bestehenden Weltbau-Dienste (Gesetz: `WorldBuilderService` lädt keine Gameplay-Dienste). Streaming und Leistung zuerst, Handy-Bildrate ist Pflicht.
3. **Verbindungen:** Bootsfahrt, Zeppelin, Katapult, Seilrutsche, Zug, Tunnel, Schnellreise-Punkte, die man freischaltet (Entdecken belohnt).
4. **Zugangsschlüssel:** Jede Zone hat eine Hürde (Stufe, Ausrüstung, Quest oder Boss besiegt), damit Fortschritt Sinn hat.
5. **Karte und Kompass** im Spiel: Weltkarte-Fenster, entdeckte Gebiete, Marker für Händler, Bosse, Schrauben, Truhen.
6. **Tag/Nacht und Wetter** je Zone (Sandsturm, Regen, Nebel, Nordlicht, Blackout), mit Spielwirkung.

## 6. Leben in der Welt (damit nichts „tot“ wirkt)
Baue **ein Ökosystem aus Hintergrund-Leben**, das ohne Spielerzutun passiert:
- Tiere und Roboter-Wesen, die laufen, fliegen, schwimmen, schlafen, fliehen (Möwen-Drohnen, Schrott-Krabben, Rost-Mäuse, Glühwürmchen, Leuchtquallen, Fischschwärme, Wale in der Ferne).
- Händler, Wanderer, Reparaturroboter, Bauarbeiter, Marktstände, die ihre Wege gehen und Sprechblasen haben.
- Schiffe, Zeppeline, Züge, Fabriken, Rauch, Funken, Dampf, Kräne, Förderbänder in Bewegung.
- **Zufalls-Ereignisse** (mindestens 20): Meteoriten-Regen, Händler-Karawane, Schrott-Lawine, Roboter-Aufstand, Gold-Wal, Geister-Schiff, Titan-Erwachen, Sturmfront, Piraten-Drohnen, Schatzkarten-Fund, Überfall auf ein Dock …
- **Weltzustand verändert sich:** Wenn Spieler eine Zone befreien, wird sie sichtbar grüner, belebter, voller. Wenn ein Boss lebt, ist sie düster.
- Geräusche und Musik: Jede Zone hat Umgebungsklang und eigenen Takt; Kämpfe haben eigene Musik. (Töne nur eigene oder CC0, nur Asphalt-Weißliste für `rbxassetid`.)

## 7. Gegner, Bosse, Titanen
Ziel: **mindestens 40 Gegnerarten, 12 Bosse, 15 Titanen**, jede mit Verhalten, nicht nur mit Zahlen.

**Gegner (Beispiele, erfinde mehr):** Nahkämpfer, Schleicher, Springer, Schwärmer, Schützen, Bomber, Heiler, Schildträger, Fallensteller, Diebe (klauen Beute), Spiegel-Roboter, Tarn-Roboter, Eis-/Feuer-/Säure-Varianten, Elite-Versionen mit Aura.
- Jede Art hat: Erkennbares Aussehen (Silhouette), Warnzeichen vor dem Angriff, eine Schwäche, eine Beute-Tabelle, ein Geräusch.
- Spawn-Regeln je Zone und Tageszeit, Obergrenzen für Leistung.
- Verhalten mit einfacher Zustandsmaschine (Patrouille, Verfolgen, Angriff, Fliehen, Rufen von Verstärkung).

**Bosse (mit Phasen):** Jede Zone mindestens ein Boss mit 3 Phasen, Kampfarena, Telegraph-Angriffen (bestehendes System nutzen und erweitern), Einführungs-Szene, Belohnungstruhe, erster Sieg gibt einmalige Belohnung, danach wiederholbar mit Abklingzeit und schwererer „Stufe+“-Variante. Zusätzlich **Welt-Bosse** (alle Spieler gemeinsam, großer Zeitraum), und **Geheim-Bosse**.

**Titanen:** MK-Reihe weiterführen und ausbauen (MK-I bis MK-XV), je Zone eigene Titanen mit eigenen Schwachstellen, Kernen, Mutationen und Beute. Neue Titan-Fähigkeiten: Ausweichen verlangen, Teile abwerfen, Verstärkung rufen, Zonen verändern.

Für alles gilt: **Der Schwierigkeitsgrad steigt wirklich.** Wer unvorbereitet in die nächste Zone geht, scheitert, ohne dass es unfair wirkt (klare Warnung, kein Sofort-Tod, Wiederbeleben mit kleiner Strafe).

## 8. Fortschritt in vielen Schichten (damit es lange trägt)
Baue **mindestens 10 ineinandergreifende Fortschritts-Systeme**, jedes mit eigener Anzeige und Zielen:
1. **Spielerstufe** (Erfahrung aus allem) mit Talentbaum (bestehender Baum erweitern, mehrere Äste, Spezialisierungen).
2. **Ausrüstung:** Schneider, Rucksack, Stiefel, Magnet, Helm, Rüstung – Seltenheiten (Gewöhnlich bis Mythisch), Werte, Zusatz-Eigenschaften, Sets mit Bonus.
3. **Handwerk:** Material aus Zonen, Rezepte, Schmiede, Verbessern, Zerlegen, Verzaubern (Risiko/Belohnung ohne reines Glücksspiel).
4. **Wiedergeburt (Prestige)** mit dauerhaften Boni, mehreren Stufen und eigener Währung.
5. **Begleiter/Pets:** sammeln, füttern, entwickeln, Fähigkeiten, Auswahl-Fenster (Roboter-Freund ausbauen).
6. **Dock/Basis:** Ausbau mit vielen Stufen, Deko, Verteidigung, Passiv-Einnahmen, Besucher.
7. **Sammlungen:** Index für Schrott, Kerne, Gegner, Bosse, Titanen, Tiere; Belohnung je Seite und Gesamt.
8. **Meisterschaft:** Je Zone eine Meisterstufe (Karten, Titel, Namensschilder).
9. **Erfolge und Titel:** mindestens 150 Erfolge, sichtbare Titel am Namensschild.
10. **Saison/Pass (falls später freigegeben):** Flagge bleibt aus, nur vorbereiten.

## 9. Wirtschaft: Geld ist **nicht** leicht
Vorgabe von mir: *Geld verdienen soll nicht einfach sein. Man soll viel Zeit investieren. Man soll gern Geld ausgeben, weil es das Vorankommen beschleunigt.*

Du baust eine **echte Wirtschaft** und belegst sie mit Zahlen:
1. **Zeit-Ziele je Stufe** festlegen und im Dokument `docs/wirtschaft/zeitplan.md` aufschreiben, zum Beispiel: erste Aufwertung 2 Min., erste Zone-Öffnung 20 Min., Zone 3 nach 2 Std., Zone 6 nach 12 Std., Endzone nach 40 bis 60 Std. aktiver Spielzeit **ohne Bezahlen**.
2. **Einnahmen-Messung** mit dem Reiter MESSEN der Dev-Konsole: Geld pro Minute je Quelle (Schnitt, Verkauf, Drohnen, Titan, Boss, Quests, Passiv). Ergebnis als Tabelle. Das schließt auch den offenen Punkt „Einnahmen aller neuen Geldquellen zusammen“.
3. **Preise wachsen schneller als Einkommen** (kontrollierte Kurve, keine harten Mauern). Zielkurve und echte Messung nebeneinander.
4. **Geld-Senken** (Dinge, die Geld sinnvoll vernichten): Reparatur, Treibstoff für Fahrzeuge, Reisekosten, Handwerksgebühr, Ausrüstungs-Verbesserung, Dock-Unterhalt, Wiederbelebung, Marktgebühr.
5. **Mehrere Währungen:** Schrottgeld (Alltag), Zahnräder (Handwerk), Kern-Splitter (Titan), Zonen-Marken (je Zone), Robux-Währung nur für den Shop (Platzhalter). Jede hat Quelle, Senke, Obergrenze.
6. **Anti-Inflation:** Tageslimits für sichere Quellen, abnehmender Ertrag bei Wiederholung derselben Handlung, Bonus fürs Abwechseln.
7. **Nichts ist unmöglich ohne Bezahlen.** Bezahlen verkürzt die Zeit, schaltet **keine** unerreichbare Macht frei.

## 10. Bezahlen lohnt sich (fair, ehrlich, ohne Tricks)
Du baust die **Shop-Logik und die Anzeigen**; echte Produkte lege ich an.

**Was sich zu kaufen lohnt (Beispiele, erweitere):**
- **Zeit-Beschleuniger:** 2× Schnitt-Tempo / 2× Geld für 30 Min., 2 Std., 24 Std. (stapelt nicht unendlich), Wartezeiten überspringen (Handwerk, Reise, Aufladen).
- **Komfort:** größere Tasche, Auto-Verkauf, Auto-Magnet, Schnellreise überall, zusätzliche Ausrüstungs-Plätze, mehr Pet-Plätze.
- **Starterpakete** (einmalig, mit Zeitfenster) und **Wachstumspakete** (stufenweise für Meilensteine).
- **Kosmetik:** Rüstungs-Looks, Schneid-Effekte, Dock-Skins, Titel, Namensschild-Rahmen, Pet-Skins (kein Vorteil).
- **VIP/Abo (nur vorbereiten):** täglicher Bonus, Extra-Quest, exklusive Farbe.
- **Spenden-Optionen** ohne Vorteil.

**Regeln, die du einhältst:**
1. **Kein Zwang, keine Panik-Tricks** (keine falschen Countdowns, keine versteckten Kosten, kein „Kaufe oder verliere alles“). Zielgruppe sind Kinder.
2. **Zufalls-Kisten nur mit angezeigten Wahrscheinlichkeiten** und der PolicyService-Prüfung (`get_best_practices` Eintrag „Paid random items“ nutzen).
3. Jeder Preis zeigt **was man bekommt und wie viel Zeit es spart** („spart ca. 3 Std.“), berechnet aus den echten Messwerten.
4. Kaufen verändert nie den Spielstand ohne Quittung auf dem Server; Doppelkauf-Schutz; Wiederherstellung nach Absturz.
5. Alles ist im Test-Speicher mit Platzhalter-Produkten spielbar, ohne dass Robux fließen.
6. Eine Seite `docs/wirtschaft/shop.md`: jedes Angebot, Zielgruppe, Zeitersparnis, Risiko für Fairness, Ablehnungsgrund wenn nicht gebaut.

## 11. Aufgaben, Geschichte, Gründe zum Wiederkommen
- **Hauptgeschichte** mit Kapiteln je Zone (Figuren, Dialoge in kurzen Sprechblasen, Ziele), einfach genug für Kinder.
- **Tägliche Aufgaben** (3 pro Tag, rotierend), **wöchentliche**, **Zonen-Aufträge**, **Jagd-Listen** (Gegner x Stück), **Such-Rätsel** (Schrauben, Truhen, Geheimnisse).
- **Ereignisse mit Kalender** (Wochenende, Monatsfest), **Event-Zonen** zeitlich begrenzt.
- **Fairer Streak:** Versäumte Tage zerstören nicht alles (Schonfrist).
- **Bestenlisten** (je Zone, Wochenboard, Freunde-Board; Datenschutz beachten).
- **Zusammenspiel:** Gruppenbosse, Team-Ziele, gemeinsames Dock-Projekt, Hilfe-Knöpfe, Gruppen-Chat-Nachrichten (nur vorgefertigte Sätze), Tauschen bleibt hinter dem Schalter TRADE aus.

## 12. Fühlen und Aussehen („Juice“)
Jede Aktion fühlt sich gut an: Treffer-Stopp, Funken, Zahlen, Töne, leichtes Kamerawackeln (abschaltbar), Belohnungs-Animation, Truhen-Öffnen mit Spannung, Stufenaufstieg-Fanfare, Bildschirm-Glanz. `LowVfxMode`, `DisableCameraShake`, `MuteAudio`, `HideDamageNumbers` bleiben respektiert. VFX-Pools höchstens 24.

## 13. Technik und Leistung (nicht verhandelbar)
- Streaming/LOD für große Karten, Instanzenzahl pro Zone begrenzt, Gegner-Pooling, keine `GetDescendants()` in `Heartbeat`/`RenderStepped`.
- Ziel: **Handy mit 30 Bildern pro Sekunde**; Messung mit MESSEN (Simulation = Stufe C, echtes Gerät = Nutzer-Test).
- Server-Hoheit: Geld, Beute, Schaden, Kauf, Teleport werden nur auf dem Server entschieden. Jeder neue Remote hat Rate-Limiter, Typ- und Wertegrenzen, `PlayerRemoving`-Aufräumen, `SecurityAudit`.
- 200-Register-Grenze in `MainHud.init()` und `CombatVfxController`: nur Modul-Helfer, neue Fenster als eigene Dateien.
- Jede neue `.luau` beginnt mit `--!strict`; Lune-Checks für jede neue Regel (Tabellen vollständig, Zonen verbunden, Preise steigen, jeder Gegner hat Beute, jeder Boss hat 3 Phasen, kein Produkt ohne Beschreibung).
- Daten-getrieben bauen: Zonen, Gegner, Bosse, Rezepte, Erfolge in `src/shared/config/…` als Tabellen, damit Nachlegen einfach ist.

## 14. Dev-Konsole mitwachsen lassen
Jede neue Sache bekommt in der Dev-Konsole Knöpfe: Zone hinbeamen, Gegner/Boss spawnen, Beute würfeln, Zeit/Wetter setzen, Währung geben, Fortschritt setzen, Zeitplan-Messung starten. Dazu die Szenarien aus `docs/qualitaet/ideen-dev-konsole.md` (Neuling Minute 0, alles freigeschaltet, schlechtes Handy …) und eine **Balance-Tabelle** (Reiter MESSEN): Zeit bis Ziel X, Geld pro Minute je Quelle.

## 15. Ablauf (in Wellen, jede Welle in sich fertig)
Jede Welle endet mit: stylua, selene, Rauchtest (Anzahl in ZAHLEN), Prüfung am PC **und** am Handy (iPhone 7), `lune run tools/docs_zahlen_schreiben.luau`, Release-Gate EXIT 0, Commit + Push, Bericht im Skill-Format.

| Welle | Inhalt | Beweis |
|---|---|---|
| W0 | Zeitplan, Zonenplan, Preis-Kurven, Währungen als Dokumente; Datenformat für Zonen/Gegner/Bosse; Lune-Checks | Dokumente, Checks grün |
| W1 | Weltkarte + Zone 2 und 3 begehbar, Verbindungen, Karte-Fenster, Schnellreise | Bilder PC+Handy, Bildrate |
| W2 | 10 Gegnerarten + Verhalten + Beute, Spawn je Zone | Dev-Konsole-Test, Kampftest |
| W3 | 3 Bosse mit Phasen + Belohnungen | Kampf gesehen (B) |
| W4 | Ausrüstung + Handwerk + Wirtschafts-Senken | Messung Geld/Minute |
| W5 | Zone 4 bis 6 + Leben in der Welt + 20 Ereignisse | Bilder, Zähler |
| W6 | Shop-Logik (Platzhalter), Zeit-Beschleuniger, Starter-/Wachstumspakete, Fairness-Seite | Test mit Platzhaltern |
| W7 | Wiedergeburt, Pets, Dock-Ausbau, Sammlungen, Erfolge | Fenster gesehen |
| W8 | Zone 7 bis 9 + Endboss + Welt-Boss | Kampf gesehen |
| W9 | Geschichte, Aufgaben, Bestenlisten, Gruppen-Ziele | Ablauf gespielt |
| W10 | Schliff: Ton, Effekte, Leistung, Handy, Balance-Lauf über 60 Min. Spielzeit (Simulation, Stufe C) | Bericht mit Zahlen |

Nach jeder Welle **sofort die nächste**, ohne Rückfrage. Bei Konflikten mit der Sperre: erst die offenen Prüf-Punkte (`ungeprueft.md`) abtragen, die neue Welle trotzdem bauen, aber nicht als „fertig“ melden.

## 16. Zusätzliche Ideen, die ich nicht genannt habe (bewerte jede: bauen / später / ablehnen, mit Grund)
Wetterschutz-Ausrüstung · Tag/Nacht-Gegner · Fahrzeuge (Boot, Hoverboard, Gleiter) · Angeln · Gartenbau im Dock · Schatzkarten und Graben · Fotomodus mit Rahmen · Emotes und Tänze freischalten · Haustier-Rennen · Arena-Wettkämpfe · Dungeons mit zufälligen Räumen · tägliche Zufalls-Insel · Titan-Zoo (besiegte Titanen als Modell im Dock) · Händler mit wechselndem Lager · Schwarzmarkt-Nacht · Lotterie mit Spielgeld (nicht mit Robux) · Rätsel-Räume · Kopfgeldjagd · Wetter-Vorhersage-Mini-Spiel · Gilden-Hauptquartier · Foto-Aufgaben · Entdecker-Atlas · Sprachwahl DE/EN vollständig (alle neuen Texte in `Translations.luau`) · Eltern-Modus (Kaufgrenze, Zeitanzeige) · Barrierefreiheit (große Schrift, Farbenblind-Modus) · Controller-Unterstützung · Offline-Belohnung (klein, fair) · Zeit-Kapsel (kehrt nach Tagen zurück mit Willkommen-Paket) · Ansichts-Modi für Streamer · Anti-Cheat-Alarm im Log.

## 17. Fertig-Kriterien (jedes mit Ja/Nein und Beweisstufe im Bericht)
1. ≥ 8 Zonen begehbar, verbunden, mit Karte (B).
2. ≥ 40 Gegnerarten, ≥ 12 Bosse, ≥ 15 Titanen, jede mit Beute (Tabellen-Check C, Stichprobe im Spiel B).
3. ≥ 20 Zufalls-Ereignisse, ≥ 10 Hintergrund-Lebewesen-Arten je Zone (B).
4. Zeitplan-Messung zeigt: Endzone **nicht unter 40 Std.** aktiver Spielzeit ohne Bezahlen (Simulation C, echte Spieler A nach Veröffentlichung).
5. Jeder Shop-Eintrag nennt Zeitersparnis aus Messwerten; keine Zufalls-Kiste ohne Wahrscheinlichkeiten (D+B).
6. Alter, leerer, kaputter Spielstand lädt ohne Verlust, `SCHEMA_VERSION == 6` (Lune-Test C).
7. Handy-Bildrate-Messung vorhanden und dokumentiert (C; echtes Gerät als Nutzer-Test).
8. Release-Gate EXIT 0, Rauchtest alle PASS, 0 neue Mängel der Stufe Blocker.
9. Dev-Konsole kann jede neue Zone, jeden Boss, jede Währung bedienen (B).
10. `docs/ZAHLEN.md` automatisch aktuell, `docs/AGENT_HANDOFF.md` nachgeführt, `docs/welt/`, `docs/wirtschaft/` angelegt.

## 18. Bericht nach jeder Welle (kurz, einfaches Deutsch)
Ein Satz, was der Spieler anders spürt · eigene Fehler zuerst · nummerierte Änderungen · Tabelle „Geprüft“ mit Beweisstufe · „Noch hässlich oder kaputt“ (mindestens 10 Punkte) · höchstens 5 Test-Schritte „Du kannst jetzt zum Testen Folgendes tun“ · „Nächster Schritt“ · Fragen nur zu Geld, Konten, Downloads, Uploads, Löschen, Veröffentlichen.

Ende nur, wenn ich „Stopp“ sage.
