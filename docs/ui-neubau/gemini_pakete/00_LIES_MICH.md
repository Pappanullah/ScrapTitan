# Gemini-Pakete fuer das UI (Stand 25.12.2026)

Ziel: Gemini malt Entwuerfe im EINEN Stil "Candy Scrap Cartoon" (Stil A mit runden Ecken, Palette aus unserem Figma-Kit). Ich baue die freigegebenen Entwuerfe danach sauber in Figma und in Roblox nach. Gemini-Bilder gehen NIE ungeprueft ins Spiel; hochgeladen wird nur nach Deinem Satz "Upload jetzt <Dateiname>".

## Was die guten Kauf-Pakete (docs/ui-referenzen) anders machen als unser Kit (Analyse von 16 Paketen)
1. **Heller Karten auf dunklem Tablett.** Aussenrahmen in der Farbe des Fensters, darin ein DUNKLES Tablett, darin leuchtend bunte Karten (009, 001, 013). Unsere Karten sind dunkelblau auf Blau: wirkt matt. Das ist der groesste Unterschied.
2. **Karten haben Verlauf, diagonalen Glasstreifen und helle Innenkante**, nicht nur eine Flaeche (009, 001, 004).
3. **Musterflaechen** (Noppen, Rauten, Streifen) in Titelband und Kartenruecken bei etwa 6 bis 10 Prozent Kontrast. Bei uns: Zahnraeder, Sechskantschrauben, Riffelblech, Warnstreifen.
4. **Icons sind dicke Spielzeug-Objekte** mit 3 bis 4 Flaechen, einem Glanzstreifen, einem Glanzpunkt und dicker dunkler Kontur (012). Unsere Icons sind flacher und duenner.
5. **Schrift: weiss, sehr fett, dicke dunkle Kontur**, Preise im Knopf mit Waehrungssymbol (009).
6. **Knopf: Limettengruen, volle Kartenbreite**, oben heller, unten dunkler Rand; Premium immer lila getrennt (001, 003).
7. **Seltenheit = Farbe + Form** (Eckmarke), nie nur Farbe (004, 003).
8. **Belohnungen werden inszeniert**: Strahlenkranz, Funken, Muenzen, Konfetti (003, 007).
9. **Aktiver Reiter groesser und heller**, inaktiver flach dunkel (015, 009).
Fehler der Kauf-Pakete, die wir NICHT uebernehmen: Kleintext unter 14 px, Fake-Zeitdruck, Regenbogenraender die flimmern, zu viele Kacheln im HUD, rotes "LOCKED" das wie ein Fehler aussieht.

## Ablauf (Reihenfolge einhalten)
1. Paket 01 (Stil-Lock) an Gemini schicken. Ergebnis ansehen. Gefaellt es: bei Gemini mit "approved" markieren und auf Deinem Rechner speichern, z. B. als `docs/ui-neubau/gemini_ergebnisse/01_stil_lock.png`.
2. Pakete 02 bis 08 (Symbole), 09 bis 16 (Rahmen, Karten, Knoepfe, Leisten, Effekte): in dieser Reihenfolge. Das Stil-Lock-Bild immer mit anhaengen.
3. Pakete 17 bis 20 (ganze Bildschirme als Konzept) zuletzt.
4. Jedes Ergebnis in `docs/ui-neubau/gemini_ergebnisse/` speichern (Name: Paketnummer + Name) und mir sagen: "Paket NN ist da". Ich pruefe Bild fuer Bild (elf Pruefer-Rollen), baue es in Figma als Vektor nach und zeige Dir Vorher/Nachher. Fertig ist es erst, wenn Du es als schoen bestaetigst.

## Wichtig zu wissen (ehrlich)
- Ein Bild je Antwort. Gemini zeichnet 6 Teile pro Bild viel sauberer als 24. Deshalb sind es 20 Pakete mit je hoechstens 6 Teilen.
- Pro Paket hoechstens 6 Anhaenge (Gemini-Grenze fuer gute Ergebnisse). Die Anhangsliste steht in jeder Datei.
- Reines Magenta als Hintergrund klappt nicht immer exakt. Wenn nicht: Nachbesserungsprompt (steht unten in jeder Datei) oder mir das Bild geben, ich keye es.
- Buchstaben im Bild sind der haeufigste Fehler. Bei Bildern mit Text (nur Konzeptbilder 17 bis 20) schreibe ich die Woerter exakt vor.

## Dateien
- [01 Stil-Lock: 6 Hauptsymbole (das Gesetz fuer alles andere)](01_stil-lock.md)
- [02 Symbole Werkzeug 1](02_icons-werkzeug-1.md)
- [03 Symbole Shop und Belohnung](03_icons-shop-1.md)
- [04 Symbole Status und Aktionen](04_icons-status-1.md)
- [05 Symbole Welt](05_icons-welt-1.md)
- [06 Symbole Titan](06_icons-titan-1.md)
- [07 Symbole Menue](07_icons-menue-1.md)
- [08 Symbole Menue 2](08_icons-menue-2.md)
- [09 Fenster-Rahmen: Hauptfenster und 2 Farbvarianten](09_fenster-1.md)
- [10 Karten-Rahmen: 6 Seltenheitsstufen](10_karten-1.md)
- [11 Knoepfe Teil 1: Gruen, Orange, Cyan mit je 3 Zustaenden](11_knoepfe-1.md)
- [12 Knoepfe Teil 2: Rot, Lila, Grau mit je 3 Zustaenden](12_knoepfe-2.md)
- [13 Steuerelemente: Schliessen-Knopf, Reiter, Schalter, Regler, Haken](13_steuerung-1.md)
- [14 Leisten und Anzeigen](14_leisten-1.md)
- [15 Abzeichen, Punkte und Banner](15_abzeichen-1.md)
- [16 Effekte: Strahlen, Funken, Muenzen, Konfetti](16_effekte-1.md)
- [17 Konzeptbild: HUD Handy quer (750x381)](17_screen-hud-handy.md)
- [18 Konzeptbild: Shop Handy quer](18_screen-shop-handy.md)
- [19 Konzeptbild: Shop PC (16:9)](19_screen-shop-pc.md)
- [20 Konzeptbild: Seltener Fund und Belohnung](20_screen-fund.md)
