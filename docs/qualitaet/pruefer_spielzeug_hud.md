# Pruefer-Rollen: Spielzeug-HUD im Spiel (26.12.2026)

Grundlage: Fotos `docs/neubau-360/fotos/hud_toy_nachher_*.jpg` und Messwerte aus dem Studio-Testlauf.
Messwerte: PC 99,4 Bilder/s (schlechtestes Bild 13,5 ms), Handy-Simulation 73 Bilder/s (21,5 ms),
Rauchtest 40 bestanden / 0 Fehler, Knoepfe am Handy 58x58, Zahnrad 50x50, Schneiden 100x100.

## KIND
1. Karte, Gear und Buch haben andere Bilder als im Entwurf, sehen aelter aus.
2. Auf dem Zahnrad oben ist ein Schraubenschluessel, ich erkenne nicht, dass das Einstellungen sind.
3. "Bonus 4:47" mit Geschenk: ich tippe drauf und nichts passiert.
4. Am Handy steht neben dem Rucksack nur "0/230 kg", was ist das.
5. Die fliegenden Muenzen laufen ueber die Knoepfe, kurz sehe ich GEAR nicht.
Wiederkommen: Ja, die Knoepfe sind bunt und der grosse rote Knopf macht Spass.

## NEULING
1. Kein Hinweis, dass ich zum Titan laufen soll, ausser dem Ziel "Buy now".
2. "Buy now: Bag" klingt, als muesste ich sofort bezahlen.
3. Die rote 2 auf MEHR erklaert nicht, was neu ist.
4. Der Balken oben (orange, voll) sagt nicht, dass er das Leben des Titans ist.
5. "falls in 3:46" verstehe ich nicht: faellt er von allein um?
Wiederkommen: Ja, der naechste Schritt steht immer unten.

## PROFI
1. Keine Anzeige, wie viel mir bis zum naechsten Kauf fehlt, wenn der Balken nicht voll ist.
2. Kein Einkommen pro Sekunde im HUD.
3. Schneiden hat keinen Ring, der Dauer oder Staerke zeigt.
4. Geldzahl "$24B" ohne Nachkommastelle.
5. Am PC sind die Kacheln MAP, GEAR, BOOK ohne Tastenplakette, obwohl M und H gehen.
Wiederkommen: Ja, die Ecken sind jetzt ruhig und lesbar.

## NOERGLER
1. Die Muenze zeigt einen Schraubenschluessel statt Geld.
2. Fenster (Shop, Karte) sehen noch ganz anders aus als das HUD.
3. Der rote Zaehler verdeckt am Handy einen Teil des Plus.
4. Die Plakette "DEV" liegt am PC halb unter dem Zahnrad (nur Entwickler sehen sie).
5. Kacheln am PC sind sichtbar kleiner als SHOP und MEHR.
Wiederkommen: Nein, solange Fenster und HUD zwei Stile sind.

## KUENSTLER
1. Zwei Bildstile gemischt: glatte Sticker (Rucksack, Saege) und kantige Studs-Bilder (Korb, Karte, Kiste).
2. Lebensbalken orange, Plakette rot, Schneiden rot: Rot bedeutet hier dreierlei.
3. Die Bonus-Pille ist rechts fast leer.
4. Der Glanzstreifen auf dem gruenen Balken wirkt flach, ohne Muster.
5. Das Plus ist reinweiss und hat weniger Tiefe als die anderen Symbole.
Wiederkommen: Ja, die Navy-Kontur haelt alles zusammen.

## UI-GESTALTER
1. Am PC drei Groessen nebeneinander: Menueknopf 204x84, Kachel 90x90, Zahnrad 52x52.
2. Titeltext fuellt die Platte fast bis an den Rand.
3. Am Handy liegt die Knopfreihe im unsichtbaren Feld des Lauf-Sticks (Knoepfe haben Vorrang).
4. Kein Einblenden beim Start, das HUD ist einfach da.
5. Gesperrte oder leere Zustaende der Knoepfe sind nicht gestaltet.
Wiederkommen: Ja, klare Ecken, Mitte frei.

## SPIELDESIGNER
1. Das Ziel pulsiert bei Kaufbarkeit, aber der SHOP-Knopf nicht.
2. Der Bonus-Zaehler gibt keinen Grund zu bleiben, solange sein Inhalt unsichtbar ist.
3. Kein Fortschritt zum naechsten Titan-Level sichtbar.
4. Volle Tasche wird nur farblich und als Text gemeldet, kein Wackeln.
5. Nach dem Kauf fehlt eine Belohnungs-Bewegung am HUD selbst.
Wiederkommen: Ja, der Kreislauf schneiden, sammeln, kaufen ist sichtbar.

## LEISTUNGSMESSER
1. 4734 Elemente unter PlayerGui insgesamt (mit alten, versteckten Fenstern).
2. Dauerhafte Puls-Tweens auch, wenn das Ziel unsichtbar ist.
3. Handy-Simulation 73 Bilder/s gegen 99 am PC.
4. Jeder Knopf hat eigene Verlaeufe und Glanzflaechen, keine wiederverwendeten Bilder.
5. Atlanten noch nicht hochgeladen, Symbole laden aus vielen Einzelbildern.
Wiederkommen: Ja, Vorgaben (60/30) sind eingehalten.

## HACKER
1. Keine neuen Remotes; nur Darstellung (Datei gelesen).
2. TOY_UI ist eine Client-Flagge, ein Cheater kann das HUD umschalten (ohne Spielvorteil).
3. DEV-Knopf ist sichtbar fuer den Besitzer; der Rauchtest belegt die Ablehnung fuer Fremde.
4. Gespiegelte Texte: wer button.Text setzt, aendert die Anzeige (nur lokal).
5. Kein Rate-Limit noetig, da keine Serveraufrufe dazukamen.
Wiederkommen: Ja.

## ELTERNTEIL
1. "Buy now ... $1,750" sieht nach echtem Geld aus.
2. Die Muenzen und "+$193" feiern Geld sehr laut.
3. "Bonus 4:47" baut eine Uhr auf, die zum Warten verleitet.
4. Keine Trennung zwischen Spielgeld und Robux im HUD erkennbar.
5. Schrift der Titan-Leiste am Handy ist klein.
Wiederkommen: Ja, kein Kaufdruck mit echtem Geld im HUD.

## TIKTOK-ZUSCHAUER
1. Muenzflug ist gut, aber kurz und klein.
2. Kein Effekt am Geldbetrag beim Ankommen ausser einem leichten Wippen.
3. Der Schneide-Knopf dreht die Saege nur beim Halten.
4. Titan-Leiste zeigt beim Fallen kein Drama.
5. Standbild sieht wie viele Simulator-Spiele aus, die Krake ist das Merkmal.
Wiederkommen: Ja fuer den Titan, nicht wegen des HUD.
