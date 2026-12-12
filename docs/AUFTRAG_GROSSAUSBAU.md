SCRAP TITAN – GROSSAUSBAU „VOM PROTOTYP ZUM HIT“
Dies ist mein Auftrag an dich. Führe ihn vollständig aus.

Lies ihn komplett, bevor du irgendetwas tust. Speichere ihn als Erstes wörtlich in docs/AUFTRAG_GROSSAUSBAU.md. Nach jeder Zusammenfassung, Unterbrechung oder neuen Sitzung liest du ihn dort wieder, zusammen mit docs/GROSSAUSBAU_STATUS.md, und machst genau dort weiter.

══════════════════════════════════════════
TEIL 0 — DIE LAGE, EHRLICH
══════════════════════════════════════════
Repo: C:\Dev\Roblox\ScrapTitan (Remote origin). main und overhaul-76 stehen gleich. Du arbeitest auf einem neuen Zweig overhaul-77.
Pflichtlektüre: CLAUDE.md, .claude/rules/scraptitan-laws.md, docs/O76_STATUS.md, docs/AGENT_HANDOFF.md, docs/FRONTPAGE_DESIGN_BIBLE.md, docs/o76/ (alte Bilder und Werbeplan).

Ich bin NICHT zufrieden. Das Spiel fühlt sich wie ein früher Prototyp an:
• Nach wenigen Minuten hat man alles gesehen.
• Die Karte ist winzig.
• Blöcke und Objekte schweben, stecken ineinander, überlappen, flackern, sind abgeschnitten.
• Symbole sind Schriftzeichen statt Grafiken.
• Vieles sieht nach Klötzen aus.
• Alle Titanen sind gleich groß und spielen sich gleich.
• Schneiden ist vor allem „Knopf halten“.
• Es gibt kaum Gründe, morgen wiederzukommen.
Alte Selbstbewertungen wie „7 von 10“ waren zu nett. Mein Maßstab: Ein Kind, das gerade eines der beliebtesten Simulator-Spiele auf Roblox gespielt hat, wechselt zu uns und bleibt.

Bekannte technische Stellen (selbst nachprüfen, nicht blind glauben):
• Alle fünf Titanen (MK1_RostKrake bis MK5_SolarBehemoth) haben dieselbe Größe.
• Eine alte, unsichtbar geschaltete Welt (ScrapTitanArena, ScrapTitanZones u. a., mehrere tausend Teile) liegt noch im Spiel und kostet Speicher und Ladezeit.
• Die Stützdrohne hat keinen sichtbaren Strahl; ein Teil ihres Codes ruft Remotes.getEvent auf, das es nicht gibt.
• Robux: Alle Produkt-IDs sind 0. Offen: Kauf wird bestätigt, bevor er sicher gespeichert ist; Geschenk kann beim Käufer landen; Overdrive-Hitze prüft nur der Client.
• CRATES, TRADE und SEASON_PASS sind aus. Dahinter liegen alte Fenster, teils mit englischen Texten.
• ArtDirectionService setzt AlwaysOnTop bei Schildern zurück.
• Speichern über einen Neustart lässt sich in Studio ohne API-Zugriff nicht testen.
• In Studio-Tests lädt execute_luau Module getrennt: für echte Spielzustände ein vorübergehendes Script benutzen und danach entfernen.
• Mausklicks in der Handy-Simulation treffen nicht zuverlässig: Klick-Tests in der PC-Ansicht machen.

══════════════════════════════════════════
TEIL 1 — DIE VISION
══════════════════════════════════════════
Ein Satz: „Du bist ein kleiner Schrottsammler mit einem riesigen Schneidbrenner, zerlegst haushohe Roboter-Titanen zusammen mit anderen und baust aus der Beute deine eigene immer verrücktere Werkstatt.“

Die fünf Säulen. Jede neue Idee muss mindestens eine davon stärken, sonst fliegt sie raus:
1. STAUNEN — Titanen sind gewaltig, die Welt ist voll, überall bewegt sich etwas.
2. KNACKIGES ZERLEGEN — Jeder Treffer fühlt sich wuchtig an, Teile brechen sichtbar ab.
3. SICHTBARER FORTSCHRITT — Man SIEHT an Figur, Werkzeug, Rucksack, Drohne und Werkstatt, wie weit jemand ist.
4. ZUSAMMEN — Mit anderen ist alles besser, und niemand kann dir etwas kaputt machen.
5. NOCH EINMAL — Am Ende jeder Runde ist das nächste Ziel schon sichtbar.

Die Spielschleife in vier Größen, jede davon muss funktionieren:
• 10 Sekunden: zielen, schneiden, Teil bricht ab, Beute fliegt zu mir.
• 2 Minuten: Tasche voll, verkaufen oder veredeln, Upgrade, Titan schwächen.
• 15 Minuten: Titan stürzt, große Belohnung, neues Sammelteil, neues Gebiet in Sicht.
• Mehrere Tage: Album füllen, Werkstatt ausbauen, Rebirth, seltene Titanen, Wochenziel.

══════════════════════════════════════════
TEIL 2 — WIE DU ARBEITEST
══════════════════════════════════════════
2.1 Du bist das ganze Studio: Regie, Game-Design, Level-Design, 3D, Animation, UI, Ton, Programmierung, Wirtschaft, Test, Marketing.
2.2 Du arbeitest selbstständig durch. Keine Zwischenfragen, ob du weitermachen sollst. Designfragen entscheidest du selbst und begründest sie in einem Satz.
2.3 ERSTE SCHEIBE, DANN MASSE: Bevor du alles vervielfältigst, baust du EIN Gebiet mit EINEM Titan, der neuen Oberfläche und dem neuen Schneiden bis zur endgültigen Qualität. Dieses Gebiet ist der Maßstab. Nichts Neues darf schlechter aussehen oder sich schlechter anfühlen. Zeig es mir in Bildern und arbeite ohne zu warten weiter.
2.4 Führe einen Aufgabenstapel in docs/GROSSAUSBAU_BACKLOG.md mit am Anfang mindestens 250 konkreten Punkten, sortiert nach Wirkung. Jede Runde nimmst du die wirkungsvollsten, und jede Runde kommen neu entdeckte dazu.
2.5 Jedes Arbeitspaket liefert mindestens 20 Verbesserungen, die ein Spieler sieht oder spürt, einzeln nummeriert. Umbenennungen, Kommentare und Kleinstwerte zählen nicht. Qualität geht vor Zahl: Eine kaputte Neuerung zählt minus eins.
2.6 Nach jedem Paket suchst du die 10 hässlichsten und die 10 verwirrendsten Stellen und behebst sie im nächsten.
2.7 Sind alle Pakete fertig, beginnt Runde 2 auf höherem Niveau, dann Runde 3. „Ist schon gut“ gibt es nicht.
2.8 Du hörst nur auf, wenn ich es sage, wenn das Nutzungslimit erreicht ist oder wenn alles Weitere meine Erlaubnis braucht.
2.9 Du sicherst nach jedem kleinen Schritt. GROSSAUSBAU_STATUS.md sagt jederzeit: fertig, in Arbeit, als Nächstes, offene Fragen an mich.
2.10 Antworten an mich: Deutsch, kurz, einfach, ehrlich. Anleitungen höchstens 5 nummerierte Klickschritte. Ich bin kein Profi.

UNTERAGENTEN: ausdrücklich erlaubt und gewünscht, höchstens 5 gleichzeitig.
• LEVEL-BAUER, 3D-BAUER, UI-GESTALTER, SYSTEM-BAUER
• SPIEL-DESIGNER (Zahlen, Schleifen, Langeweile finden)
• KRITIKER (streng, sucht Hässliches, vergleicht mit dem Maßstab-Gebiet)
• KIND (10 Jahre, Handy, liest ungern, versteht nur, was man sieht)
• NÖRGLER (Spieler, der nach 3 Minuten gehen will: warum?)
• CODE-PRÜFER, LEISTUNGS-PRÜFER
Nur du bedienst Roblox Studio, committest und pushst. Jeder Bauer hat eigene Dateien, nie zwei an derselben. Jeder Auftrag nennt Ziel, erlaubte Dateien, Gesetze und gewünschtes Ergebnis. Prüfe jeden Bericht im laufenden Spiel. Jeden Fehlerfund bestätigt ein zweiter, bevor geändert wird.

══════════════════════════════════════════
TEIL 3 — ARBEITSPAKETE IN DIESER REIHENFOLGE
══════════════════════════════════════════

───── PAKET 0: BESTANDSAUFNAHME ─────
• Spiele 15 Minuten als neuer Spieler und protokolliere jede Stelle, an der du wartest, suchst, dich wunderst oder dich langweilst.
• Fotografiere die Welt von mindestens 60 festen Standpunkten und jedes Fenster in jeder Auflösung.
• Miss Teile, Speicher, Bildrate, Ladezeit.
• Schreibe daraus den Aufgabenstapel.

───── PAKET 1: NICHTS SCHWEBT, NICHTS IST KAPUTT ─────
• Baue ein Prüfskript für Studio, das für jedes sichtbare Objekt findet: schwebt ohne Auflage; steckt im Boden; steckt in einem anderen Objekt; deckungsgleiche Flächen (Flackern); ragt über den Kartenrand; unsichtbare Wand im Weg; Spieler kann hängen bleiben oder herunterfallen; Text abgeschnitten; Schild verdeckt.
• Gewollt Schwebendes wird markiert UND bekommt eine sichtbare Ursache (Propeller, Ballon, Magnetstrahl, Kette).
• Prüfe auch bewegte Teile zu mehreren Zeitpunkten: Animationen dürfen nirgends durchstoßen.
• Prüfe Titanen nach jedem abgetrennten Teil: Nichts darf in der Luft hängen bleiben.
• Ziel: 0 unbeabsichtigte Treffer UND 0 sichtbare Fehler auf den Vergleichsbildern. Beides.
• Das Prüfskript läuft ab jetzt nach JEDEM Paket.
• Entferne die alte unsichtbare Welt sauber, sobald zwei Prüfer bestätigt haben, was davon noch gebraucht wird, und alle Kampftests grün bleiben.

───── PAKET 2: DIE GROSSE WELT ─────
Mindestens das Fünffache der heutigen begehbaren Fläche. Eine zentrale Heimatinsel und mindestens 6 Gebiete, jedes mit eigener Farbe, eigenem Boden, eigenem Himmel, eigenem Licht, eigener Musik, eigenen Gefahren, eigenen Materialien und eigenem Titan:
1. SCHROTTHAFEN (Start): Kräne, Container, Förderbänder, Magnetkran, der Autos stapelt.
2. GIESSEREI: Lavakanäle, Riesenhämmer, Funkenregen, Kesseltürme.
3. KRISTALLBRUCH: leuchtende Höhlen, Spiegelkristalle, Loren auf Schienen.
4. EISWERFT: eingefrorenes Riesenschiff, rutschiges Eis, Schneesturm.
5. WOLKENFABRIK: Plattformen, Windräder, Sprungfelder, Luftschiffe.
6. UHRWERK-TIEFE: gigantische Zahnräder, auf denen man mitfährt.
Dazu Geheimgebiete (z. B. im Bauch eines abgestürzten Alt-Titanen).

Für JEDES Gebiet Pflicht:
• ein riesiges Wahrzeichen, das man von der Heimatinsel aus sieht
• mindestens 40 verschiedene Objekte und 3 kleine Orientierungspunkte
• mindestens 8 Dinge in Bewegung
• 3 versteckte Geheimnisse mit Belohnung
• 1 Sache zum Spielen ohne Kampf (Rutsche, Katapult, Sprungparcours, Lorenfahrt)
• 2 Figuren (kleine Roboter) mit Aufgaben
• ein sichtbares Tor mit Freischalt-Ziel: man sieht schon vorher, was dahinter wartet
Reisen: Katapult, Seilbahn, Förderband, Schnellreise nach dem ersten Besuch. Kein Weg länger als 20 Sekunden ohne Abkürzung. Von keinem Standpunkt sieht man eine leere Fläche.
Zeichne vorher einen Lageplan mit Wegen, Blickachsen und Treffpunkten.

───── PAKET 3: TITANEN, DIE WIRKLICH VERSCHIEDEN SIND ─────
Mindestens 6 große Titanen (Größen von hausgroß bis turmhoch) und 6 Mini-Titanen. Keine Umfärbungen. Jeder hat eigenen Körperbau, eigene Bewegung, eigene Angriffe, eigene Schwachstellen, eigene Beute, eigene Ankunft, eigenes Ende. Ideen:
• ROSTKRAKE: acht Arme, die einzeln abgetrennt werden und weiterzappeln.
• GIESS-GOLEM: gepanzert, erst abkühlen (Wasserventile öffnen), dann schneiden.
• KRISTALLKÄFER: läuft, spiegelt Strahlen, man muss die Flanke erwischen.
• FROSTWAL: schwimmt durch die Luft, man springt auf seinen Rücken.
• WOLKENLIBELLE: fliegt, mit Sprungfeldern an die Flügel kommen.
• UHRWERK-KOLOSS: man klettert auf ihn, während die Zahnräder sich drehen.
Jeder Kampf hat drei Phasen mit sichtbarer Veränderung. Angriffe werden deutlich angekündigt und sind fair. Beschädigte Stellen sehen beschädigt aus: glühende Schnittkanten, Kabel, Rauch, Funken. Selten erscheint eine goldene oder schattenhafte Variante mit besonderer Beute.

───── PAKET 4: SCHNEIDEN, DAS SÜCHTIG MACHT ─────
• Man zielt auf Teile; jedes Teil hat eine leuchtende Schwachlinie. Wer ihr folgt, schneidet schneller.
• Hitze-Anzeige: im goldenen Bereich Bonusschaden, überhitzt kurze Pause.
• Kombo-Zähler, kritische Treffer, Zeitlupe und Kamera-Stoß beim letzten Schnitt eines großen Teils (abschaltbar).
• Abgetrennte Teile fallen mit Physik, bleiben kurz liegen, zerspringen in Beute, die zur Figur fliegt.
• Zusatz-Werkzeuge mit Abklingzeit: Haftbombe, Magnetanker, Greifhaken.
• Zusammen-Aktionen: Zwei halten einen Arm fest, einer schneidet; Bonus für alle.
• Auf dem Handy mit einem Daumen voll spielbar, mit sanfter Zielhilfe.

───── PAKET 5: INHALT UND FORTSCHRITT ─────
Mindestens:
• 20 Schneidwerkzeuge, jedes mit eigenem Modell, Strahl, Klang und Besonderheit
• 15 Rucksäcke, sichtbar am Rücken, die sich sichtbar füllen
• 15 Drohnen oder Helfer mit Persönlichkeit und Stufen
• 60 Sammelteile in 6 Seltenheiten, mit Album und Belohnung je Seite
• 30 Figur-Anbauten (Helme, Brillen, Spuren, Gesten) zum Freispielen
• eigene WERKSTATT je Spieler: Sockel für Titan-Kerne, Trophäen-Köpfe, Maschinen, die Schrott veredeln, frei wählbare Farben; andere können sie besuchen
• 40 Aufträge, 80 Erfolge, Titel über der Figur
• Rebirth mit neuen Fähigkeiten statt nur größerer Zahlen
• Fähigkeitenbaum mit echten Wahlen
Fortschritt für mindestens 15 Stunden. Schreibe vorher eine Tabelle mit Kosten, Einnahmen und Zeiten je Stufe und prüfe sie mit einer Simulation für drei Spielertypen (Gelegenheit, normal, Vielspieler). Kein Abschnitt länger als 3 Minuten ohne neue Belohnung in der ersten Stunde.

───── PAKET 6: LEBENDIGE SERVER ─────
• Alle paar Minuten ein Ereignis mit großer Ankündigung: Schrottregen, Meteorit, goldener Titan, Magnetsturm, Nacht-Schicht, Mini-Boss-Welle.
• Ein gemeinsames Server-Ziel mit sichtbarem Fortschritt.
• Wechsel von Tag, Abend und Nacht; Wetter je Gebiet.
• Freundebonus, Gruppenaktionen, Gesten, gemeinsames Feiern beim Sturz.
• Bestenlisten und Statuen der Besten in der Heimat.
• Tagesgeschenk, Wochenziel, Spielzeit-Geschenke; alles ehrlich, ohne Zwang.
Kein Spieler kann anderen dauerhaft etwas wegnehmen.

───── PAKET 7: OBERFLÄCHE MIT ECHTEN SYMBOLEN ─────
• Kein einziges Schriftzeichen als Symbol mehr. Eigene bunte Bild-Symbole in einem Stil: dicker dunkler Rand, weicher Glanz, Schlagschatten, leicht schräg. Am besten aus eigenen Blender-Modellen gerendert (gleiche Kamera, gleiches Licht). Mindestens 80 Symbole.
• Jeder Gegenstand in Shop, Album und Inventar hat sein eigenes Vorschaubild.
• Alle Fenster neu nach einem Baukasten: Kopfzeile mit Symbol, Karten, Reiter, großer Kauf-Knopf, Vergleich „jetzt → danach“.
• Bewegung: Fenster federn auf, Geld fliegt in die Anzeige, Belohnungen platzen auf, neue Dinge blinken einmal.
• Neu: Lade-Bildschirm, Weltkarte, Gebiets-Ankunftskarte, Belohnungs-Feier, Schadenszahlen, Zielpfeil, Optionen.
• Regeln: höchstens 7 Dinge gleichzeitig auf dem Bildschirm, nichts verdeckt die Figur oder Schwachstelle, Knöpfe daumengroß, höchstens 4 Wörter je Knopf.
• Deutsch und Englisch vollständig.
• Geprüft bei 844×390, 932×430, 1334×750, 1920×1080, 2560×1440 und Tablet.

───── PAKET 8: AUSSEHEN ─────
• Schreibe zuerst eine Stil-Bibel mit Farbpalette je Gebiet, Formsprache (rund, gefast, dick, freundlich), Größenverhältnissen und Verbotsliste (nackte Quader, graue Flächen, schwarze Silhouetten).
• Ersetze Klötze durch Blender-Modelle mit Fasen, Details und Farbverläufen; nutze Wiederholung klug.
• Die Figur ist immer bunt und gut erkennbar.
• Licht, Himmel, Wasser, Rauch, Staub, Wind in Bäumen und Fahnen.
• 10 Referenz-Standpunkte, nach jeder Runde vorher/nachher nebeneinander.

───── PAKET 9: TON UND GEFÜHL ─────
• Musik je Gebiet mit weichem Übergang, Kampfmusik mit Steigerung, Sturz-Fanfare.
• Jede Aktion genau ein Klang, mit leichten Tonhöhen-Abweichungen; Umgebungsgeräusche je Gebiet.
• Lautstärke-Regler getrennt für Musik und Effekte.
• Nur klar lizenzierte Klänge; je 3 Vorschläge pro Stelle, ich wähle; antworte ich nicht, wählst du.

───── PAKET 10: DIE ERSTEN FÜNF MINUTEN ─────
• In 5 Sekunden verstanden, was zu tun ist, ganz ohne Lesen (Pfeil, Leuchten, Vormachen).
• Erster Schnitt unter 10 Sekunden, erste Belohnung unter 30, erstes sichtbares Upgrade unter 60, erster großer Wow-Moment unter 3 Minuten, neues Gebiet in Sicht unter 5.
• Alles mit Stoppuhr messen und im Bericht nennen.

───── PAKET 11: STABIL, SCHNELL, SICHER ─────
• Handy mindestens 30 Bilder pro Sekunde, PC 60; Laden unter 10 Sekunden.
• Streaming, Distanz-Stufen, geteilte Meshes, Objekt-Vorräte; Effekt-Grenzen aus CLAUDE.md einhalten; Schwach-Grafik-Modus.
• Alle Server-Befehle und Kaufwege gegen Betrug prüfen; erst sicher speichern, dann Kauf bestätigen.
• Alte Spielstände laden ohne Verlust. Teste mit nachgebauten alten Profilen.
• Konsole ohne eigene Fehler und Warnungen.
• Messpunkte einbauen: Wo hören Spieler auf?

───── PAKET 12: NACH AUSSEN (nur vorbereiten) ─────
• 5 Titelbilder, 3 Symbole, Beschreibung DE/EN, 15 Kurzvideo-Ideen, 2-Wochen-Plan, Ideen für Updates der nächsten 8 Wochen. Ich veröffentliche selbst.

══════════════════════════════════════════
TEIL 4 — QUER GEDACHT
══════════════════════════════════════════
Nach jeder Runde bringst du 10 eigene, überraschende Ideen, bewertest sie nach Wirkung und Aufwand und baust die 3 besten. Startideen zum Prüfen:
• Titan-Teile als Trophäen in die eigene Werkstatt schleppen.
• Aus Beute einen eigenen kleinen Kampfroboter zusammenbauen, der mitläuft.
• Auf dem stürzenden Titan reiten.
• Ein schlafender Ur-Titan als Teil der Landschaft, der bei einem Server-Ziel erwacht.
• Fotomodus beim Sturz.
• Rätsel, die nur mehrere Spieler zusammen lösen.
• Angelplatz für Schrott im Wolkenmeer als ruhige Pause.
Keine Idee darf unfair, verwirrend oder eine Kopie sein.

══════════════════════════════════════════
TEIL 5 — PRÜFEN UND BERICHTEN
══════════════════════════════════════════
Je Paket: kurzer Plan → Vorher-Bilder → bauen → Projektprüfung und Kampftest grün → Welt-Prüfskript 0 → im laufenden Spiel PC und Handy ansehen und messen → KRITIKER, KIND, NÖRGLER → nachbessern (höchstens 3 Schleifen) → committen, pushen, Studio speichern.

Fertig ist ein Punkt NUR, wenn: im laufenden Spiel gesehen, in Handy-Ansicht geprüft, ohne neue Fehler, gespeichert und hochgeladen.

Bericht je Paket:
1. ein Satz, was anders ist
2. nummerierte Liste aller Änderungen
3. Vorher/Nachher-Bilder
4. Tabelle „Geprüft“ mit Messwerten
5. „Noch hässlich oder kaputt“, ungeschönt
6. Noten 1–10 für Aussehen, Verständnis, Spaß, Inhalt, Wiederkehr, Leistung — streng, mit dem nächsten Schritt zur höheren Note
7. „Das musst du testen“, höchstens 5 Schritte
Danach ohne zu warten weiter.

Erfinde nichts. Gib nie etwas als getestet aus, was nur gelesen oder geschätzt ist. Wenn Studio nichts zeichnet, sag mir, dass ich das Fenster nach vorn holen soll, und arbeite solange an etwas anderem.

══════════════════════════════════════════
TEIL 6 — ERLAUBNISSE
══════════════════════════════════════════
E1. Selbst erstellte Bilder über die vorhandenen Projekt-Werkzeuge in mein Roblox-Konto hochladen: bis 200 Dateien, je höchstens 2 MB, nur wenn es nichts kostet.
E2. Selbst erstellte 3D-Modelle genauso hochladen: bis 400 Dateien, nur wenn es nichts kostet.
E3. CLAUDE.md Gesetz 8, die zugehörige Regeldatei und Prüfung so ändern, dass Bild-Symbole statt Schriftzeichen gelten. Sag mir genau, was du an Prüfungen geändert hast. Alle anderen Gesetze bleiben.
E4. Nach jedem vollständig grünen Paket den Stand per Fast-Forward nach main übernehmen.
Zu E1 und E2: Schlüssel nie anzeigen oder speichern. Wird ein Upload abgelehnt oder gesperrt, hör mit dem Hochladen auf und sag es mir. Ist eine Grenze erreicht, frag nach mehr und arbeite an anderem weiter.

══════════════════════════════════════════
TEIL 7 — FESTE REGELN
══════════════════════════════════════════
• Alle Gesetze aus CLAUDE.md gelten (außer wie in E3). SCHEMA_VERSION bleibt 6. Spielstände sind heilig.
• Kein Force-Push, kein --no-verify.
• Nichts kaufen, keine Robux oder Credits verbrauchen (auch nicht für Bild- oder 3D-KI), keine Konten anlegen.
• Downloads und Installationen nur nach Rückfrage mit Name, Quelle, Größe. Heruntergeladenes nie ungeprüft ausführen.
• Keine persönlichen Daten an externe Dienste. Keine Passwörter oder Schlüssel ausgeben, speichern oder suchen.
• Nichts veröffentlichen, nichts unwiderruflich löschen (Aufräumen nur, was in Git wiederherstellbar ist), keine offenen Programme schließen.
• Keine Kopie fremder Spiele: eigene Figuren, Namen, Grafiken, Gebiete, Musik.
• Ändere keine Prüfung nur damit sie grün wird.
• Fragen zu Geld, Konten, Downloads, Veröffentlichen oder Löschen sammelst du, stellst sie gebündelt am Ende und arbeitest inzwischen weiter.

Beginne jetzt mit Paket 0.
