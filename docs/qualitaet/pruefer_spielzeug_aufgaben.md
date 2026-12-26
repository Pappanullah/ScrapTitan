# Pruefer-Rollen: Aufgaben im Spielzeug-Stil (26.12.2026)

Grundlage: Fotos `docs/neubau-360/fotos/aufgaben_toy_*.jpg`, Messwerte aus dem Studio-Testlauf.
Messwerte: PC 71 Bilder/s, Handy-Simulation 77 Bilder/s, 171 Knoten, kein Knopf unter 44 Punkten
(kleinster 45), Rauchtest 40 bestanden / 0 Fehler. Konsole: nur die schon bekannte Meldung zur ID
203785492 (3x). Abholen wurde mit dem echten Server geprueft: 8 Muenzen fliegen zum Geld-Schild, Knopf
wird "Fertig", roter Punkt verschwindet. Ton nicht angehoert, kein echtes Handy.

## KIND
1. "Open" verstehe ich nicht, ich tippe drauf und es wackelt nur.
2. Ich will einen Knopf, der mich zum Saegen bringt.
3. Am Handy ist das Geld unter dem Balken klein.
4. Die Schrauben-Kreise sind alle gleich, wo soll ich suchen?
5. Beim Abholen will ich noch mehr Konfetti.
Wiederkommen: Ja, die Muenzen, die hochfliegen, machen Spass.

## NEULING
1. Ich weiss nicht, wann es neue Aufgaben gibt.
2. "Hunt" sagt mir erst nach dem Oeffnen, dass es um Schrauben geht.
3. Wo bekomme ich einen Code her?
4. "Talent points": wofuer sind die?
5. Ob "Beat 1 titan" auch zaehlt, wenn andere mithelfen, steht nirgends.
Wiederkommen: Ja, drei klare Ziele mit Geld daneben.

## PROFI
1. Kein "Alle abholen".
2. Keine Tasten fuer die vier Reiter.
3. Tagesbelohnungen ($150 bis $350) sind spaet im Spiel wertlos klein.
4. Keine Serie fuer mehrere Tage hintereinander.
5. Keine Anzeige, welche Aufgabe fast fertig ist, ohne das Fenster zu oeffnen.
Wiederkommen: Nein, nur wegen dieser Betraege nicht.

## NOERGLER
1. Die Meldung legt sich ueber den Titan-Balken.
2. "Fertig" sieht aus wie ein Knopf.
3. In der Woche ist unten viel Luft.
4. Blaue "Offen"-Knoepfe auf blauer Karte heben sich wenig ab.
5. Am Handy endet das Fenster ganz knapp ueber dem Rand.
Wiederkommen: Ja, aber die Meldung nervt.

## KUENSTLER
1. Blau auf Blau: Karte und Knopf sind fast derselbe Ton.
2. Der Glanzfleck auf der grossen Karte sieht wie ein leeres Feld aus (Suche, Code).
3. Die Code-Karte ist sehr schlicht, kein Muster.
4. Die Schraube ist im Stil anders gezeichnet als die uebrigen Symbole.
5. Der goldene Schein hinter "Abholen" ist auf Gruen kaum zu sehen.
Wiederkommen: Ja, Krake, Saege und Muenzen passen zusammen.

## UI-GESTALTER
1. Heute zeigt Kopf, Name, Balken, Geld, Knopf: fuenf Ebenen je Karte.
2. Der Zustand "Laeuft" sieht wie "Offen" aus, nur das Wort aendert sich.
3. Reiter und Knoepfe haben dieselbe Form und Farbe.
4. Die leeren Felder der Suche sehen antippbar aus.
5. Das Geld-Schild oben braucht man hier kaum.
Wiederkommen: Ja, ein Blick reicht fuer den Stand.

## SPIELDESIGNER
1. Kein Weg vom Ziel zur Handlung (naechster Schritt fehlt im Fenster).
2. Wochenziel 10 Titanen zeigt keine Zwischenbelohnung.
3. Belohnungen wachsen nicht mit dem Fortschritt.
4. Nach dem Abholen aller Aufgaben gibt es nichts mehr zu tun und keinen Hinweis auf morgen.
5. Die Schraubensuche verraet keine Richtung, die meisten geben auf.
Wiederkommen: Ja, solange der rote Punkt etwas verspricht.

## LEISTUNGSMESSER
1. 171 Knoten, auch die drei unsichtbaren Seiten sind immer gebaut.
2. Der pulsierende Schein laeuft als Dauer-Tween, auch wenn er unsichtbar ist.
3. Jeder Betrag wird bei jedem Statuswechsel neu geschrieben.
4. Konfetti und Muenzen entstehen neu statt aus einem Vorrat.
5. Kein Messwert auf echtem Handy.
Wiederkommen: Ja, 71 und 77 Bilder/s reichen.

## HACKER
1. Keine neue Server-Schnittstelle; `ClaimQuest` hat Rate-Limit 4 je 2 s und prueft Fortschritt selbst.
2. Der Client schickt weiter nur die Aufgaben-ID, keine Betraege.
3. Das Attribut "Ready" am Knopf ist nur Anzeige (Wackeln), der Server entscheidet.
4. `RedeemCode` ist unveraendert, Laenge und Limit prueft weiter der Server.
5. Wer schnell tippt, sieht mehrfach die Meldung "noch nicht geschafft" (nur laestig).
Wiederkommen: Nein, hier ist nichts zu holen.

## ELTERNTEIL
1. Kein Kauf im Fenster, gut; aber der rote Punkt draengt zum Oeffnen.
2. "Ends today" macht Druck beim Wochenziel.
3. Codes aus dem Netz: mein Kind sucht danach auf fremden Seiten.
4. Kleine Schrift am Handy bei Talent-Punkten.
5. Keine Erklaerung, was "Skill points" sind.
Wiederkommen: Ja fuer das Kind, unbedenklich.

## TIKTOK-ZUSCHAUER
1. Das Fenster allein ist kein Clip.
2. Die Muenzen fliegen nur eine halbe Sekunde.
3. Kein grosses "+$2,500" in der Mitte.
4. Keine Truhe oder Ueberraschung am Wochenende.
5. Die Krake koennte beim Abholen zappeln.
Wiederkommen: Nein, ohne groesseren Belohnungs-Moment nicht geteilt.
