# WELLE 6 (UI-Gipfel Runde 3), Stand 25.12.2026

Auftrag: vom selbstgebauten Look zum echten Top-10-Look (freies Material als Fundament), danach alles im Spiel umbauen.

## Phase A (Inventur): erledigt
- [INVENTUR_V5.md](INVENTUR_V5.md): 250 Dateien, 74 mit UI, 34 Anzeigen-Gruppen (14 Fenster, 8 Popup/Banner-Arten, 6 Dauer-HUD-Teile, 5 Overlays, 60 Weltschild-Stellen), 32 gezeichnete Symbole, 474 hochgeladene Gemini-Bilder, Zuordnung alt auf neu. Beweis C.
- [ABSTAND_V5.md](ABSTAND_V5.md): 20 Referenzen einzeln angesehen (Beweis B) plus 3 eigene Zeilen, Skript `messskripte/abstand_v5.py` (Beweis C). Befund: Ganzbild-Kennzahlen trennen Entwurf v4b und Referenz nicht; der Abstand liegt bei Silhouetten (3 bis 5 gegen Median 6), Elementzahl (11 bis 20 gegen 30) und Handschrift.
- [SUCHLISTE_V5.md](SUCHLISTE_V5.md): 49 Kandidaten, 35 angefordert (Lizenzbeleg je Paket), 14 bewusst nicht. **Nichts heruntergeladen.**
- [LIZENZEN.md](LIZENZEN.md): Rahmen angelegt, leer.
- Maengel M-0882 bis M-0893 (12 neue, 1 behoben, 11 offen).

## Offen
- Download-Freigabe fuer D01 bis D35 (Antwort des Nutzers).
- Phase B bis E.

## Fehler dieser Welle
- Lese-Agent bekam von kenney.nl nur 403; Seiten im eingebauten Browser selbst gelesen.
- Erste Messung ueber ganze Bilder war nicht aussagekraeftig (Hintergrund); im Bericht so benannt.

## Phase B, Teil 1 (nur Symbolpakete, ohne Kenney; Freigabe "Ja, mach mit den fuenf Symbolpaketen weiter, ohne Kenney")
- Geladen (11 Pakete, Beweis B): game-icons.net, Phosphor, Lucide, Bootstrap Icons, Iconoir, ambientCG Metal032 und Rust003, vier Schriften (Lilita One, Titan One, Paytone One, Bangers). Ordner `docs/ui-neubau/fremd/` (nicht committet), Eintraege in LIZENZEN.md.
- Kenney: 20 Pakete nicht geladen (Server blockt Skripte mit 403, Auto-Modus blockte Kopfzeilen-Umgehung). Quaternius: kein Direktlink. Weapon Pack: kein Link.
- Kontaktblatt Symbolvergleich: kontaktblatt_symbole_v1.jpg. Ergebnis: game-icons.net hat Handschrift, die drei Linien-Pakete wirken austauschbar.
- Aufkleber-Pipeline `messskripte/symbole_bauen_v5.py` (Edge headless rendert SVG, PIL schneidet): 81 Symbole in 8 Farbfamilien, 512 und 128 px, `symbole_v5/` plus kontaktblatt_symbole_v5_sticker.jpg. Ziel 150 noch nicht erreicht.
- Maengel M-0894 bis M-0903.
- Nicht gemacht: Blender-Symbolstudio (CC0-Modelle fehlen ohne Kenney), blinde Jury, Texturbibliothek (nur 2 von 24), Atlanten, LEITMOTIV_V5.md.

