# Phase 6: Oberfläche – Stand 15.12.2026

## Gemessen im laufenden Spiel (Studio, Viewport 1314x415, Stufe C: Fenster über Test-Schalter `QAOpenModal` geöffnet)
Vorher (11 Fenster): Saison-Pass 63 Texte mit 13 px, Tausch & Team 2 Texte mit 13 px; alle anderen Fenster 0. Kein sichtbarer Knopf unter 48 px (Spiel-Grundzustand und alle Fenster).
Nachher: überall 0 Texte unter 14 px, nichts abgeschnitten (TextFits), Pass und Tausch geprüft.
Änderung: `SeasonPassModal.luau` (7 Stellen) und `TradeModal.luau` (4 Stellen) von 11-13 auf 14.

## Abgleich mit Figma
Das echte Spiel ist heller und bunter als der dunkle Figma-Stil: Shop, Mehr-Menü, Geschenk sind helle Fenster mit bunten Kacheln (`WindowKit`). HUD und Geschenk entsprechen Variante A. Der Saison-Pass ist dunkel und schlicht und passt nicht dazu.

## Offen
- Saison-Pass optisch an Shop/Geschenk angleichen (Farben, Kacheln).
- Klick auf Kachel im Mehr-Menü per simulierter Maus öffnete das Fenster nicht (Menü schloss sich, Fenster blieb zu); per Test-Schalter öffnen alle Fenster. Ursache offen, Stufe E, auf echtem Gerät prüfen.
- Rest der Entwürfe (Sieg, Niederlage, Ladebildschirm, Tutorial u. a.), Symbole, Werbung.
