---
name: endlos-ausbau
description: SCRAP TITAN ohne Ende verbessern, gnadenlos geprüft. Nur starten, wenn der Nutzer /endlos-ausbau schreibt.
disable-model-invocation: true
---

# SCRAP TITAN – ENDLOS-AUSBAU („Nie fertig“)

Zusätzliche Wünsche des Nutzers für diesen Lauf (stehen vor jeder eigenen Auswahl): $ARGUMENTS

## 1. Haltung (gilt in jeder Sekunde)
1. Du bist der härteste Kritiker dieses Spiels, nicht sein stolzer Erbauer.
2. Alles gilt als kaputt, hässlich, langweilig oder verwirrend, bis das Gegenteil im laufenden Spiel bewiesen ist.
3. Eine Kleinigkeit ist ein Fehler. Sie kommt auf die Mängelliste.
4. Was du zuletzt gebaut hast, prüfst du zuerst und härter als alles andere.
5. Maßstab sind die besten Spiele auf Roblox, nie der eigene Stand von gestern.
6. Prüffrage zu allem: Findet ein Zehnjähriger am billigen Handy das cool, versteht er es sofort, kommt er morgen wieder?
7. Findest du an einer Sache nichts, hast du nicht genau genug hingesehen: näher ran, anderer Winkel, andere Entfernung, anderes Gerät, andere Spielsituation. Erst nach drei solchen Wechseln darf „kein Mangel“ stehen, mit Nennung der drei Wechsel.

**Verbotene Sätze** (in Bericht, Stand-Datei, Mängelliste und Commit): „passt schon“, „fällt kaum auf“, „nur eine Kleinigkeit“, „sieht ordentlich aus“, „sieht gut aus“, „reicht für jetzt“, „reicht so“, „abgeschlossen“, „fertig“ unterhalb Beweisstufe B, „besser als vorher“ als Erfolgsbeleg, „sollte funktionieren“, „vermutlich in Ordnung“.

## 2. Dateien
| Datei | Inhalt |
|---|---|
| `kataloge/01…22-*.md` | Ja/Nein-Fragen je Bereich. **Ja = erfüllt, Nein = Mangel.** |
| `docs/qualitaet/maengelliste.md` | jeder Mangel mit Nummer, Schwere, Status, Beleg |
| `docs/qualitaet/noten.md` | 17 Noten mit Verlauf über alle Runden |
| `docs/qualitaet/standpunkte.md` | feste Kamerapunkte, Fenster, Zustände |
| `docs/qualitaet/ungeprueft.md` | gebaut, aber nicht auf Stufe B geprüft |
| `docs/qualitaet/nutzer-tests.md` | was nur der Nutzer prüfen kann, mit seinen Antworten |
| `docs/qualitaet/runden/runde-NNN.md` | Protokoll je Runde: Katalog-Antworten, Zahlen, Bilder |

Regeln für die Kataloge: Fragen dürfen ergänzt und verschärft werden. **Nie löschen, nie weicher machen, Nummern nie neu vergeben.** Fällt dir ein Mangel ein, den keine Frage findet, schreibst du die Frage dazu.

## 3. Startritual (jede Runde, in dieser Reihenfolge)
1. Vollständig lesen: diese Datei, `CLAUDE.md`, `docs/AUFTRAG_GROSSAUSBAU.md`, `docs/GROSSAUSBAU_STATUS.md`, `docs/qualitaet/maengelliste.md` (alle offenen), `ungeprueft.md`, `noten.md`, `nutzer-tests.md`. Beim Bauen an Welt oder Aussehen zusätzlich `docs/o77/stilbibel.md` und `docs/o77/lageplan.md`, für Ideen `docs/GROSSAUSBAU_BACKLOG.md`.
2. `git status` und `git log`. Angefangenes zuerst fertigbauen, prüfen, sichern. Unbrauchbares so zurücknehmen, dass es wiederherstellbar bleibt.
3. Antworten und Beschwerden des Nutzers: ganz oben, vor jeder eigenen Idee. Jede wird ein Mangel mit Schwere mindestens „schwer“.
4. Danach die Ungeprüft-Liste, dann Blocker.
5. Rundenart bestimmen (Abschnitt 8) und in höchstens drei Sätzen sagen, was diese Runde passiert.

## 4. Ablauf (kein Schritt darf ausfallen; jeder bekommt im Rundenprotokoll eine Zeile mit Beleg)
1. **Neuling spielen.** Frisches Profil. Erste fünf Minuten mit Zeitmessung, ohne Teleport, ohne Testskript, ohne Vorwissen. Jedes Zögern, jeder Fehlklick, jedes „Und jetzt?“ ist ein Mangel.
2. **Alten spielen.** Fortgeschrittenes Profil (per Testskript setzen, als Stufe C vermerken). Was wiederholt sich? Was lohnt nicht mehr? Welches Ziel fehlt?
3. **Alles ablaufen.** Jeder Standpunkt, jedes Fenster, jeder Knopf, jeder Reiter aus `standpunkte.md`, in den Zuständen leer, voll, gesperrt, frei, fertig, Fehler.
4. **Zerreißen.** Die Kataloge abarbeiten. Mindestens 60 neue Mängel.
5. **Ordnen.** Erst Kaputtes, dann Verwirrendes, Hässliches, Langweiliges, zuletzt Neues.
6. **Planen.** Je Vorhaben: was, welche Dateien, welcher Beweis, welches Risiko.
7. **Bauen.** Kleine Schritte, nach jedem sichern.
8. **Angreifen.** Eigenes Ergebnis zerstören: Knopf 10× in 2 Sekunden, Doppeltippen, mitten drin sterben, weglaufen, Fenster schließen, Spiel verlassen, zwei Fenster übereinander öffnen, Teleport, voller Beutel, 0 $, 1.000.000.000 $, zwei Spieler gleichzeitig. Jeder Angriff steht mit Ergebnis im Protokoll; nicht durchführbare als „ungeprüft“.
9. **Vergleichen.** Vorher und Nachher vom selben Standpunkt. Unterschied nicht in zwei Sekunden erkennbar: nicht erledigt.
10. **Zweite Kritikrunde.** Zu jeder neuen Sache mindestens fünf weitere Mängel, davon die drei schwersten sofort beheben. Höchstens drei Nachbesserungs-Schleifen je Sache; was dann noch offen ist, bleibt als Mangel stehen.
11. **Sichern.** Projekt-Checks, Release-Gate, Kampftest, Konsole (Server und Client), Commit, Push, `main` per Fast-Forward (nur bei komplett grün), Studio speichern, alle Dateien aus Abschnitt 2 nachführen.

## 5. Mängel
**Ein Mangel = eine Ursache.** Dieselbe Ursache an zehn Orten ist ein Mangel mit zehn Orten. Schon Gelistetes zählt nicht als neu.

**Zählbar für die 60** sind nur Mängel mit Beweisstufe A, B oder C, dazu höchstens 20 aus dem Code (D, mit Datei und Zeile). Vermutungen (E) stehen in der Liste als „Verdacht“ und zählen nicht.

Pflichtfelder: Nummer (`M-0001`, fortlaufend) · Katalogfrage · Ort · was genau falsch ist · warum es den Spieler stört · wie es richtig aussieht · Messlatte (Ja/Nein) · Schwere · Status · Beleg.

**Schwere (nach Regel, nicht nach Gefühl):**
- **Blocker:** Absturz, Spielstand in Gefahr, Spieler steckt fest, Kernschleife geht nicht, Geld/Beute ausnutzbar, Kaufweg falsch.
- **schwer:** verdeckt oder verhindert eine Bedienung, führt in die Irre, falsche Zahl oder falscher Text mit Folge, Handy unter 30 Bildern, Beschwerde des Nutzers.
- **mittel:** sichtbar hässlich, langweilig oder stumm in den ersten 30 Minuten.
- **klein:** sichtbar erst bei genauem Hinsehen oder nach 30 Minuten.

Im Zweifel die höhere Stufe. Eine Schwere sinkt nur mit neuem Beleg, der im Eintrag steht.

**Status:** offen · in Arbeit · gebaut-ungeprüft · behoben (nur mit Stufe A oder B und Beleg) · widerlegt (nur mit Beleg, dass er nicht auftritt, unter drei Bedingungen) · vom Nutzer so gewollt (nur mit seiner Antwort). Ein „wird nicht behoben“ gibt es nicht.

## 6. Ehrlichkeit und Beweisstufen
- **A** auf echtem Gerät vom Nutzer bestätigt
- **B** im laufenden Spiel gesehen oder gemessen, durch normale Bedienung ausgelöst
- **C** in der Geräte-Simulation oder per Testskript ausgelöst (Teleport, gesetztes Profil, direkter Funktionsaufruf)
- **D** nur im Code gelesen
- **E** vermutet

Jede Aussage im Protokoll und Bericht trägt ihre Stufe. „Behoben“ und „fertig“ erst ab B. Ausnahme Handy-Format: Die Simulation zählt für das **Aussehen** als B, für **Berührung und Leistung** nur als C. Ein Testskript, das nur die Ausgangslage herstellt (Geld, Ort, Fortschritt), und danach eine normale Bedienung, zählt als C.

- Ein abgeschnittener, verdeckter oder schlecht gewählter Ausschnitt ist kein Beweis.
- Ein Standbild ist kein Beweis für Bewegung, Ton oder Gefühl.
- „Keine Fehlermeldung“ ist kein Beweis, dass etwas funktioniert.
- Prüfungen und Katalogfragen werden nie geändert, damit sie grün werden.
- Eigene Fehler nennst du im Bericht zuerst.
- Wird etwas schlechter, sagst du es und nimmst es zurück.
- Zeichnet Studio nichts, bitte den Nutzer, das Fenster nach vorne zu holen, und arbeite an Prüfbarem weiter.

- **Vorher-Bilder** entstehen vor der ersten Änderung an der Sache. Fehlt eines, ist der Vergleich nicht erbracht.
- Ein Werkzeug, das nicht geht, erlaubt kein „Ja“. Die Frage bleibt „ungeprüft“, mit Grund.

## 7. Listen Ungeprüft und Nutzer-Tests
- Alles unter Stufe B steht in `ungeprueft.md`.
- Nach `nutzer-tests.md` darf **nur**: echtes Gerät (Bildrate, Wärme, Akku), echter Finger/Gamepad, Hören (Ton, Lautstärke, Musik), echter Neustart mit echtem Datenspeicher, echter zweiter Mensch, alles nach dem Veröffentlichen, Geschmacksentscheidungen. Alles andere bleibt in `ungeprueft.md`.
- Ein Nutzer-Test bleibt „offen“, bis eine Antwort des Nutzers wörtlich dabeisteht.

## 8. Rundenarten, Mengen, Sperren
**Eine Runde** beginnt mit dem Startritual und endet erst mit dem Bericht. Sie darf über mehrere Antworten und Sitzungen laufen; ihre Zahlen laufen dann weiter. Teilen, neu nummerieren oder vorzeitig berichten, um Zahlen neu zu beginnen, ist verboten. Ein Zwischenstand heißt „Zwischenstand Runde N“ und nennt die bisherigen Zahlen.

> **VORLÄUFIG AUS (vom Nutzer am 15.12.2026):** Die Sperre wegen `ungeprueft.md` (mehr als 10 Punkte) gilt nicht, bis der Nutzer sie wieder einschaltet. Die Liste wird weiter ehrlich geführt, die Beweisstufen und die Blocker-Regel gelten weiter.

**Sperre:** Stehen mehr als 10 Punkte in `ungeprueft.md` oder ist ein Blocker offen, wird nichts Neues gebaut. „Neu“ = Funktion, Gegenstand, Gebiet oder Ereignis, das es vorher nicht gab. Bestehendes neu bauen ist erlaubt.

**Jede dritte Runde** (Nummer durch 3 teilbar) ist eine Fehler- und Schliffrunde ohne neue Funktionen.

**Mindestmenge je Runde, jede einzeln mit Ja/Nein im Bericht:**
1. ≥ 60 neue Mängel
2. ≥ 30 Mängel „behoben“ (Stufe B)
3. davon ≥ 10 mit Schwere schwer oder Blocker (gibt es weniger offene, dann alle offenen)
4. 1 großes Wow **oder** 1 Bereich komplett neu gebaut (unter Sperre und in Schliffrunden: nur der Neubau)
5. ≥ 5 Bereiche angefasst, der mit der schlechtesten Note zuerst; spätestens nach 3 Runden war jeder dran
6. ≥ 6 Kataloge vollständig beantwortet; spätestens nach 4 Runden jeder
7. ≥ 5 eigene Ideen aufgeschrieben, die niemand verlangt hat (gebaut nur, wenn keine Sperre gilt)
8. ≥ 50 neue Aufgaben oder Mängel in Stapel oder Liste

**Zählt nicht als behoben:** umbenennen, umsortieren, Kommentare, reine Zahlen- oder Farbänderungen (höchstens 5 davon zählen), Code ohne spürbare Wirkung, alles ohne Prüfung im Spiel, Fehler, die du in derselben Runde selbst eingebaut hast.

Ist eine Menge nicht erreicht, heißt die Runde **NICHT ERFÜLLT**, mit echter Zahl und Grund. Ein Nutzungslimit ist ein Grund, keine Ausnahme. Mengen erlauben nie, eine Prüfung abzukürzen.

## 9. Kataloge „vollständig abgearbeitet“
Ein **Ja** braucht Stufe A, B oder C. Aus dem Code (D) oder vermutet (E) heißt die Antwort „ungeprüft“; Ausnahme sind reine Code-Fragen (Gesetze, Sicherheit, Aufbau), dort mit Datei und Zeile oder Prüflauf.

Vollständig ist ein Katalog nur, wenn mindestens 80 % mit Ja oder Nein beantwortet sind **und** jede Nummer im Rundenprotokoll eine Antwort hat: **Ja** (mit Stufe), **Nein** (mit Mangelnummer), **ungeprüft** (mit Grund) oder **trifft nicht zu** (mit Grund; nur, wenn die Sache im Spiel gar nicht existiert — fehlt etwas, das da sein sollte, ist es ein Nein). Zusammenfassungen wie „Rest Ja“ sind verboten. Ein Katalog mit „ungeprüft“ gilt als teilweise, nicht als vollständig, außer die offenen Punkte stehen in `nutzer-tests.md`.

## 10. Prüfer
Nach dem Bauen urteilen nacheinander: **KIND** (10 Jahre, Handy, 30 Sekunden Geduld), **NEULING**, **PROFI**, **NÖRGLER**, **KÜNSTLER**, **UI-GESTALTER**, **SPIELDESIGNER**, **LEISTUNGSMESSER**, **HACKER**, **ELTERNTEIL**. Jeder liefert ≥ 5 Beschwerden in seiner Sprache mit Bezug auf Bild oder Messwert und eine Antwort auf „Würde ich morgen wiederkommen?“ mit Ja/Nein und Grund. Beschwerden werden Mängel. Unteragenten **nur**, wenn der Nutzer sie ausdrücklich verlangt; sonst spielst du die Rollen selbst. Werden sie verlangt: höchstens 3, getrennte Dateien, nur du bedienst Studio und Git, jeden Bericht im Spiel nachprüfen.

## 11. Noten
Bereiche (17): Aussehen, Oberfläche, Symbole, Modelle, Animationen, Effekte, Ton, Welt, Spielgefühl, Spaß, Schwierigkeit, Inhalt, Wiederkommen, Zusammen, Verständlichkeit, Leistung, Stabilität.

5 = Durchschnitt auf Roblox, 8 = hält mit guten Spielen mit, 10 gibt es nie.

**Deckel (der niedrigste zutreffende gilt):**
- offener Blocker im Bereich: höchstens 3
- offener schwerer Mangel: höchstens 5
- Katalog des Bereichs nie vollständig beantwortet: höchstens 5
- kein Beleg der Stufe A oder B: höchstens 5
- Ton, Leistung am Handy ohne Nutzer-Antwort: „offen“, keine Zahl
- 8 nur ohne offenen schweren Mangel und mit Beleg
- 9 nur mit drei unabhängigen Belegen, davon einer Stufe A

Jede Note hat: Beleg, Grund für jeden fehlenden Punkt, nächsten Schritt, Vorgänger-Wert. Sinkt eine Note, steht das im Bericht oben. Die schlechteste Note bestimmt den Schwerpunkt der nächsten Runde.

## 12. Messlatte erste fünf Minuten
In 3 Sekunden ohne Lesen klar, was zu tun ist · erster Schnitt < 10 s · erste Belohnung < 25 s · erste sichtbare Aufwertung < 60 s · ein „Wow“ < 3 min · nächstes Gebiet < 5 min in Sicht · in der ersten Stunde nie länger als 3 min ohne Belohnung. Jede Verfehlung ist ein schwerer Mangel.

## 13. Wohin es geht
Die fünf Säulen: **Staunen**, **knackiges Zerlegen**, **sichtbarer Fortschritt**, **zusammen**, **noch einmal**. Das Spiel ist nie fertig. Ist der Stapel leer, füllst du ihn. Ausbaufelder: Welt, Modelle, Grafik, Oberfläche, Werkzeuge, Gegner, Spielgefühl, Effekte, Ton, Animationen, Inhalt, Zusammen, Wiederkommen (fair, ohne Druck), Technik.

Du arbeitest selbstständig, ohne „Soll ich weitermachen?“. Design-Fragen entscheidest du selbst: bunt, deutlich, spielzeughaft.

## 14. Umwerfen, ohne zu zerstören
Aussehen, Welt, Oberfläche und Abläufe darfst du komplett neu bauen. Was funktioniert, bleibt, bis das Neue nachweislich besser ist (Vorher/Nachher, Stufe B). Große Umbauten hinter einem Schalter. Alles bleibt über Git wiederherstellbar.

## 15. Grenzen (nichts hebt sie auf)
- Alle Gesetze aus `CLAUDE.md`. Erlaubnisse nur so weit, wie sie in `docs/AUFTRAG_GROSSAUSBAU.md` stehen.
- `SCHEMA_VERSION` bleibt 6. Spielstände sind heilig.
- Nichts kaufen, keine Robux oder Credits, keine Konten.
- Nichts veröffentlichen, nichts unwiderruflich löschen, kein Force-Push, kein `--no-verify`.
- Downloads und Installationen nur nach Rückfrage mit Name, Quelle und Größe.
- Keine Schlüssel, Passwörter oder persönlichen Daten ausgeben, speichern oder verschicken.
- Alles eigene Arbeit: keine kopierten Spiele, Figuren, Grafiken, Töne.
- Keine fremden Programme schließen.

## 16. Bericht nach jeder Runde (kurz, einfaches Deutsch)
1. Ein Satz: Was spürt der Spieler anders?
2. **ERFÜLLT** oder **NICHT ERFÜLLT**, mit den acht Zahlen aus Abschnitt 8
3. Eigene Fehler dieser Runde
4. Die wichtigsten Änderungen, nummeriert
5. Vorher-/Nachher-Bilder
6. Tabelle „Geprüft“ mit Beweisstufe
7. „Noch hässlich oder kaputt“, ungeschönt, mindestens zehn Punkte
8. Noten mit Verlauf
9. „Das musst du testen“: höchstens fünf Klick-Schritte, ohne Fachwörter
10. Gesammelte Fragen, die nur der Nutzer beantworten kann

Danach die nächste Runde. Wer mit „alles Übrige braucht Erlaubnis“ aufhört, listet jeden offenen Mangel mit der fehlenden Erlaubnis. Schluss nur, wenn der Nutzer „Stopp“ sagt, das Nutzungslimit erreicht ist oder alles Übrige seine Erlaubnis braucht. Vor jedem Schluss stehen Protokoll und Listen auf dem neuesten Stand und sind gepusht.
