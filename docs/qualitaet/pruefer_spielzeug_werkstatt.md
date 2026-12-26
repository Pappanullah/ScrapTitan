# Pruefer-Rollen: Werkstatt im Spielzeug-Stil (26.12.2026)

Grundlage: Fotos `docs/neubau-360/fotos/werkstatt*_toy_*.jpg`, Messwerte aus dem Studio-Testlauf.
Messwerte: PC 70 Bilder/s, Handy-Simulation 69 Bilder/s, 561 Knoten (PC) und 549 (Handy), Kaufknoepfe am Handy
45 Punkte hoch, Rauchtest 40 bestanden / 0 Fehler. Konsole: nur die schon bekannte Meldung zu Ton-ID 203785492 (3x).
Rauchtest vor der letzten kleinen Aenderung (Preistext einzeilig) gemessen.

## KIND
1. Am Handy sehe ich nur Klinge und Guertel, den Rest muss ich suchen.
2. Ich weiss nicht, wo ich Wuestenstahl herbekomme.
3. Blaue Knoepfe sehen aus, als koennte ich sie druecken und bekaeme etwas.
4. Die kleinen Zahlen neben Zahnrad und Barren muss ich zweimal lesen.
5. Beim Kaufen ruettelt nichts an meiner Figur, ich sehe die neue Saege nicht.
Wiederkommen: Ja, die Bilder zeigen sofort, was was ist.

## NEULING
1. "Common" und "Rare": ich weiss nicht, was nach Rare kommt.
2. "9/40" erklaert sich nicht: habe ich 9 oder brauche ich 9?
3. Warum ist der Set-Bonus erst zu sehen, wenn ich ihn schon habe?
4. Kein Tipp, welches Teil zuerst lohnt.
5. "Boss Shards": welcher Boss?
Wiederkommen: Ja, der Vorher-Nachher-Wert hilft.

## PROFI
1. Kein Kauf ueber mehrere Stufen.
2. Keine Uebersicht "was bringt alles zusammen".
3. Materialschilder antippen zeigt nichts.
4. Sortieren nach "kaufbar" fehlt.
5. Die goldene MAX-Platte reagiert auf Druck (federt), tut aber nichts.
Wiederkommen: Ja, H oeffnet sofort.

## NOERGLER
1. Die Meldung bei fehlendem Material liegt ueber der Titan-Leiste.
2. Sechs gleich aussehende blaue Karten, die Teilfarbe ist nur ein kleines Feld.
3. Am Handy verdeckt der gelbe Pfeil die unteren Karten.
4. HUD scheint hinter dem Fenster durch.
5. Die Meldung erscheint auf Englisch in zwei Zeilen und ist dunkel.
Wiederkommen: Nein, solange ich nicht weiss, wo es Material gibt.

## KUENSTLER
1. Die Karten haben kein Muster, nur Verlauf.
2. Die Stufenpunkte sind winzig gegen die grossen Kaufknoepfe.
3. Das Werkzeugkasten-Motiv im Hintergrund ist durch die Karten ganz verdeckt.
4. Die Materialschilder wirken wie Eingabefelder.
5. Der Kopfstreifen ist auf Orange kaum zu sehen.
Wiederkommen: Ja, die Farben je Teil sind klar.

## UI-GESTALTER
1. Materialnamen am Handy bei etwa 13 Punkten, Vorgabe 14.
2. Seltenheitsname und Stufe 0 stehen an derselben Stelle mit verschiedener Bedeutung.
3. Zutaten-Zeilen stehen links unten, der Blick geht zuerst zum Preis.
4. Zweite Kartenreihe am Handy nur angeschnitten.
5. Geld-Feld oben ist kein Knopf, sieht aber wie einer aus.
Wiederkommen: Ja.

## SPIELDESIGNER
1. Der naechste Schritt (welches Material fehlt wo) fuehrt nicht in die Welt.
2. Set-Bonus als Anreiz bleibt bis Stufe 2 unsichtbar.
3. Kein Jubel beim Aufstieg der Seltenheit, nur Konfetti wie bei jedem Kauf.
4. Die Figur zeigt im Fenster keine Ausruestung.
5. Boss-Splitter sind selten, das Fenster sagt nicht wie selten.
Wiederkommen: Ja, wenn ein Ziel angezeigt wird.

## LEISTUNGSMESSER
1. 561 Knoten am PC, 55 mehr als der Shop.
2. Jeder Zustandswechsel baut die Knopf-Haut neu (nur bei Farbwechsel).
3. Konfetti: 14 Teile je Karte, bei sechs gleichzeitigen Aenderungen 84 (im Spiel kauft man eins).
4. Verlaeufe: je Karte fuenf Stueck.
5. Bildrate nicht auf echtem Handy gemessen.
Wiederkommen: Ja, 69 bis 70 Bilder/s.

## HACKER
1. Das Fenster sendet nur "upgrade" und die Teil-Kennung; der Server prueft Material und Geld selbst (gelesen in GearService).
2. Schnelles Antippen sendet viele Anfragen; die Bremse liegt nur auf dem Server, im Fenster gibt es keine.
3. Der goldene Knopf sendet nichts (geprueft im Code).
4. Keine neue Schnittstelle zum Server.
5. Angezeigte Werte stammen aus GearState, nicht aus dem Client.
Wiederkommen: Nein, nichts zu holen.

## ELTERNTEIL
1. Keine Robux-Angebote in der Werkstatt, gut.
2. "Defeat enemies and bosses" treibt in den Kampf.
3. Preise bis $500K wirken wie viel Grinden.
4. Seltenheitsnamen erinnern an Gluecksspiel, hier wird aber nichts gewuerfelt, das steht nirgends.
5. Rote Zahlen koennen Druck machen.
Wiederkommen: Ja, kein Kaufdruck.

## TIKTOK-ZUSCHAUER
1. Zu viele Zahlen auf einen Blick.
2. Der Kauf ist in einer halben Sekunde vorbei.
3. Keine Verwandlung der Ausruestung zu sehen.
4. Mythisch sieht fast aus wie Selten, nur anderer Text.
5. Ohne Ton wirkt es still.
Wiederkommen: Nein, noch nicht teilenswert.

## Folge

Neue Maengel M-1247 bis M-1258 in `docs/qualitaet/maengelliste.md`. Die Handy-Karten, die Material-Fundorte und der
sichtbare Set-Bonus sind die naechsten Verbesserungen an der Werkstatt.
