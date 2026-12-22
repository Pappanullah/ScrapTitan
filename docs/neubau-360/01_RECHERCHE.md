# Recherche (Stand 22.12.2026)

## Was ausgewertet ist
| Quelle | Umfang | Stand |
|---|---|---|
| `docs/research/erkenntnisse.md`, `videos.md` (154 TikTok-Videos, nur Untertitel) | gelesen | Kernpunkte unten |
| `docs/ui-referenzen` (16 UI-Pakete: Studs UI, Steal an Egg, Anime UI, Pet-Simulator-Menues, Simulator Frame Set, Retention-Rewards-Suite, Bright Simulator UI Kit, Ladebild-GUI, Timer-Overlays u. a.) | Namen und INDEX gelesen, Bilder noch NICHT einzeln angesehen | offen |
| Gemini-Referenzen `04_ergebnisse/roh/musterspiel` (94 Bilder) | 13 angesehen (HUD 018/025/026/027/028, Ladebild 030, Titanen 071/092/094, Boss-Werkstatt/Karte/Geschenk frueher) | 81 offen |
| Internet (Top-Roblox-Spiele) | NICHT gemacht | offen |
| Figma-Entwuerfe | NICHT gemacht | offen |
| Blender / 3D-Erzeuger | NICHT genutzt, Kosten brauchen Dein Ja | offen |

## Aus den TikTok-Notizen (belegt in `docs/research/erkenntnisse.md`)
- Die ersten 60 Sekunden entscheiden; ohne Text verstehen, Pfeile und Leuchten.
- Jede Aktion braucht sichtbare und hoerbare Antwort.
- Schnell und frueh belohnen.
- Effekte in Schichten (Kern, Funken, Rauch, Ring).
- Klang ist der haeufigste Schwachpunkt.
- Handy-Groessen einzeln testen.

## Aus den Referenzbildern (Gemini), selbst angesehen
- HUD (028/018): Geld und Rucksack in EINEM Messingrahmen mit Muenz- und Rucksackbild; MAP/GEAR/BOOK als quadratische Symbol-Kacheln; runder Schnitt-Knopf (magenta, mit Schere) und runder Sprung-Knopf; Bonus als eingerahmter Kasten; Zahnrad oben rechts.
- Level-Up (026): Banner-Schleife mit Krone, Konfetti, Lichtsaeule, Belohnungs-Karte mit Zahnrad-Rahmen.
- Ansage (027): breite dunkle Tafel mit Messingrahmen, Figur links, grosse gelbe Schrift, Zeit-Marke darunter.
- Titanen (071): 20 Roboter-Riesen, von klein bis gross, jeder mit eigener Farbe und Silhouette.
- Schwachstellen (092): beschriftete leuchtende Kerne an Brust, Schulter, Knie, Ruecken, Hinweistafel "Cut here for bonus".
- Schadensstufen (094): 100/75/50/25/0 Prozent mit Rost, Rauch, offener Klappe, Explosion.

## Entscheidungen daraus
1. Angriffe muessen sichtbare Wucht haben: Geschosse, Schlaege, Wellen. (Begonnen: Geschoss im Bogen.)
2. HUD braucht EIN Haupt-Element (der runde Schnitt-Knopf) und ruhige Nebenkacheln.
3. Titanen brauchen Gelenke und leuchtende Kerne statt Haufen aus Quadern.

## Offen: ohne Dein Ja nichts Kostenpflichtiges
- 3D-Erzeuger (`generate_3d`): kann Geld oder Credits kosten.
- Plugin- oder Programm-Installationen: nur mit Name, Quelle, Groesse.

## Video-Ablauf fuer alle 3D-Modelle (Demonic_Moons_02, gesehen am 22.12.2026)
Quelle: https://vm.tiktok.com/ZN8VGs4em/. Ich habe die Bilder des 47-Sekunden-Videos angesehen (Ton nicht). Ablauf: 1) Claude schreibt einen Referenzbogen-Prompt fuer EIN Wesen (CREATURE, CROWN, JEWELRY), 2) ein Bild-KI zeichnet den Bogen aus mehreren Winkeln, 3) 3D-Erzeugung liefert ein viel zu schweres Modell (im Video 1.620.384 Dreiecke), 4) in Blender auf 5.000 Dreiecke verkleinern, 5) fuer Symmetrie spiegeln, 6) Rigg und Animation (Brüllen), 7) Claude, Bild-KI, 3D-Erzeuger, Blender und Roblox werden verbunden, 8) am Ende: alle Schritte in einen Skill giessen. Das ist umgesetzt als Skill `.claude/skills/modell-pipeline/SKILL.md`.

Stand der Werkzeuge: Blender 5.3 verbunden (Addon-Version 2.7, veraltet). Bild-Erzeugung und 3D-Erzeugung sind im Blender-Seitenfeld noch AUS: Aufruf ergab "Image generation is turned off" und "No 3D generator is enabled". Verkleinern geprueft an einem vorhandenen Modell (Boss_GoldColossus_huelle: 193.764 auf 5.000 Dreiecke, Form erhalten, Modifier danach wieder entfernt).
