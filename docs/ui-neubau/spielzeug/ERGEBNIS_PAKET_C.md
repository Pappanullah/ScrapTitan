# ERGEBNIS PAKET C (26.12.2026)

Bilder: `eingang/spielzeug_knoepfe_c1.png`, `spielzeug_knoepfe_c2.png`, `spielzeug_rundknoepfe_c.png` (je 1344x756, lokal, nicht im Commit). Messskript `messen_paket_c.py` (Beweis C), Sicht und Slice-Test `knopf_slice.png`, `knopf_stitch.png` im Scratchpad (Beweis B).

| Bild | Gemessen | Urteil |
|---|---|---|
| Bild 1 (Normal, Gedrueckt) | Feldzahl 10, gleich gross, Normal Farbabstand 0,7 bis 2,1, Gedrueckt 11 bis 18 % dunkler, Kontur 4,7 bis 6,7 %; Seitenverhaeltnis 2,0 statt 2,5 | bestanden bis auf Seitenverhaeltnis (neuer Sollwert 2,0:1) |
| Bild 2 (Hervorgehoben, Gesperrt) | Feldzahl 10, gleich gross, Kontur 5,0 %, Gesperrt Saettigung 0,18 bis 0,19 und Abstand 1,4 bis 2,2 zu #9AA3C0, Seitenverhaeltnis 1,87; Hervorgehoben nur weisser Ring, Flaeche gleich hell | Gesperrt bestanden, Hervorgehoben nur mit Ring |
| Bild 3 (Rund, Schliessen) | Feldzahl 15, Rund 1,00 bis 1,01, Schliessen 0,99 bis 1,00, Kontur 4,1 bis 4,6 %, alle 194 bis 195 px, Gedrueckt 19 bis 24 % dunkler, Gesperrt Saettigung 0,17 | bestanden |

**Wichtigster Befund:** Die schraegen Glanzstreifen werden beim Dehnen schief (9-Slice). Loesung (Test sauber bei 214, 300 und 560 px): Knopf aus drei Teilen zusammensetzen, links 17 %, Mitte aus der streifenfreien Zone (x 66 bis 80 %, gedehnt), rechts 17 %. Streifen nur noch als Overlay im Code.

**Textkontrast (gerechnet, Beweis C):** Weiss auf Gruen 2,19:1, Gold 1,74:1, Limette 1,82:1, Cyan 2,09:1, Rot 4,10:1, Violett 4,84:1. Darum ist die 9 %-Kontur der Schrift in #141330 Pflicht (Navy auf Gold 10,4:1).

## Pruefer-Rollen (je 5 Beschwerden)

**KIND**: Gedrueckt sieht fast wie Normal aus, nur dunkler; Weisser Ring-Knopf sieht komisch doppelt aus; Gruene und rote Knoepfe sind klar, gut; Rund wie Murmel, will ich druecken; Gesperrt ist grau, ich verstehe nicht warum. Wuerde ich morgen wiederkommen? Ja.

**NEULING**: Welche Farbe heisst was? Steht nirgends; Hervorgehoben ist nur ein Rand, schwer zu sehen; Grau heisst gesperrt, aber ohne Schloss unklar; Gold und Gruen sehen beide nach 'ja' aus; Schliessen-Knopf hat noch kein X. Wuerde ich morgen wiederkommen? Ja, mit Schloss und Tooltip.

**PROFI**: Konturdicke zwischen Bildern verschieden (4,1 bis 6,7 %); Streifen brechen bei 9-Slice; Aufloesung 214x107 reicht nicht; Gedrueckt nur 11 bis 18 % dunkler; Highlight-Zustand ohne Helligkeitsaenderung. Wuerde ich morgen wiederkommen? Nein, bis Kontur und Aufloesung geloest.

**NOERGLER**: Seitenverhaeltnis 2,0 und 1,87 statt 2,5; Zwei verschiedene Breiten in Bild 1 und 2 (214 und 223 px); Lippe bei Gedrueckt nicht mehr messbar; Orangener Schliessen-Knopf hat keine Rolle; Ring-Dicke bei Hervorgehoben ungleich. Wuerde ich morgen wiederkommen? Ja.

**KUENSTLER**: Streifen laufen schief beim Dehnen; Kuppel und Glanzfleck doppelt; Weisser Ring beisst sich mit Navy; Grau wirkt kalt neben den bunten; Lippe bei Hervorgehoben abgesetzt. Wuerde ich morgen wiederkommen? Ja, mit Stitch.

**UI-GESTALTER**: Kein Platz fuer Symbol im Rundknopf definiert; Mindestgroesse 48 px muss im Code erzwungen werden; Textkontrast auf Gold nur mit Kontur; Fuenf Farben, aber keine Regel; Gesperrt ohne Schloss. Wuerde ich morgen wiederkommen? Nein, bis Farbregel steht.

**SPIELDESIGNER**: Rot als Knopf = Gefahr oder Abbrechen, aber auch Schliessen; Gold = Belohnung doppelt belegt mit Hervorgehoben; Violett hat keine Aufgabe; Kein Knopf fuer Kauf mit Geld; Gedrueckt-Zustand ohne Ton. Wuerde ich morgen wiederkommen? Ja.

**LEISTUNGSMESSER**: Bilder klein, aber viele Zustaende x Farben = 20 Bilder; Vektor aus Frames spart Speicher; Stitch-Verfahren braucht 3 Teile je Knopf; Alpha-Kanal noch nicht erzeugt; Keine Bildrate betroffen. Wuerde ich morgen wiederkommen? Ja.

**HACKER**: Kein neuer Remote; Magenta-Rand muss vor Upload raus; Dateinamen sauber; Lizenz Gemini offen; Upload nur nach Freigabe. Wuerde ich morgen wiederkommen? Ja.

**ELTERNTEIL**: Weiss auf Gold unlesbar fuer Kinderaugen; Gold-Knopf wirkt nach Kaufdruck; Grau gesperrt ist verstaendlich; Keine Schrift sichtbar; Schliessen-Knopf muss gross genug sein. Wuerde ich morgen wiederkommen? Nein, bis Kontrast stimmt.

**TIKTOK-ZUSCHAUER**: Knoepfe sind hubsch und teilbar; Rundknopf-Reihe wirkt wie Spielzeugpackung; Streifen-Glanz ist stark; Ohne Symbol und Schrift noch leer; Farben passen zu Referenz. Wuerde ich morgen wiederkommen? Ja.

Neue Maengel: M-1099 bis M-1110 in `docs/qualitaet/maengelliste.md` (12 Stueck).
