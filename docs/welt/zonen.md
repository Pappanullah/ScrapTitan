# Weltplan: 10 Zonen (Welle 0)

Stand: 15.12.2026. Quelle der Wahrheit für die Daten: `src/shared/config/WorldConfig.luau` (Check 29 in `tests/run_all.luau` prüft sie).
**Beweisstufe: D (nur Entwurf und Daten, nichts davon ist gebaut oder im Spiel gesehen).**

## Karte (Verbindungen)
```
 Geheiminseln ──Boot── Schrotthafen ──Boot── Zahnrad-Wüste ──Tunnel── Lava-Schmiede ──Zug── Neon-Stadt ──Tunnel── Reaktor-Kern
                          │                    │                                              │  ▲                    │
                        Fußweg                Zug                                          Seilrutsche              Tunnel
                          └──── Säure-Sümpfe ──┘                                              │  │                    │
                                     │Seilrutsche                                              ▼  │                    │
                                Eisfabrik ──Zeppelin── Himmelsschiff-Archipel ──Katapult── Tiefsee-Wrackfeld ────────┘
```
Der Hafen bleibt der Knoten. Es gibt zwei Wege nach vorn (Wüste oder Sümpfe), damit der Spieler wählt und die Welt nicht wie ein Schlauch wirkt.

## Tabelle
| Nr | Zone | Hürde | Spielzeit bis hier | Geld-Faktor | Boss | Zonen-Marke |
|---|---|---|---|---|---|---|
| 1 | Schrotthafen | keine | 0 h | ×1,0 | Rost-Krake | HarborMark |
| 2 | Zahnrad-Wüste | Boss Rost-Krake, Stufe 5 | 1 h | ×1,6 | Uhrwerk-Sphinx | GearMark |
| 3 | Säure-Sümpfe | Stufe 8 | 2,5 h | ×2,2 | Moor-Mutter | SwampMark |
| 4 | Eisfabrik | Boss Moor-Mutter, Stufe 12 | 5 h | ×3,0 | Frost-Vorarbeiter | IceMark |
| 5 | Lava-Schmiede | Gegenstand Hitzeschild, Stufe 15 | 8 h | ×4,2 | Magma-Schmied | ForgeMark |
| 6 | Himmelsschiff-Archipel | Stufe 20 | 12 h | ×5,5 | Sturm-Admiral | SkyMark |
| 7 | Tiefsee-Wrackfeld | Gegenstand Tauchanzug, Stufe 25 | 18 h | ×7,5 | Leviathan-Glocke | AbyssMark |
| 8 | Neon-Stadt-Ruine | Auftrag Neon-Schlüssel, Stufe 30 | 26 h | ×10 | Gitter-Wächter | NeonMark |
| 9 | Reaktor-Kern | Boss Gitter-Wächter, Stufe 40 | 40 h | ×14 | Kern-Herrscher | CoreMark |
| 10 | Geheiminseln | Auftrag Schatzkarte, Stufe 15 | ab 6 h | ×3,5 | Gold-Wal | SecretMark |

Die Spielzeit-Werte sind **Ziele**, keine Messung (siehe `docs/wirtschaft/zeitplan.md`).

## Was jede Zone braucht (Pflicht je Zone, später je Welle abzuhaken)
Eigenes Aussehen und Licht · eigene Wetter-Liste · mindestens 4 Gegnerarten · 10 Lebewesen-Arten · 1 Boss mit 3 Phasen · 1 Geheimnis · Schnellreise-Punkt (wird beim ersten Besuch frei) · Marker auf der Karte · eigene Zonen-Marke (Währung) · Zonen-Aufträge.

## Zonen im Einzelnen (Kurzentwurf)
1. **Schrotthafen.** Es gibt ihn schon (Dock, Schmiede, Hafen, Gießerei). Wird belebt: mehr Wesen, Händler, Hafenbetrieb. Boss: Rost-Krake (MK1).
2. **Zahnrad-Wüste.** Dünen mit riesigen Zahnrädern, Uhrwerk-Ruinen. Sandsturm schränkt die Sicht ein und beschleunigt Gegner-Spawns. Oase-Händler nur bei Sturm sichtbar.
3. **Säure-Sümpfe.** Grünes Wasser, Nebel, Stege. Säure-Pfützen schaden langsam; Heiltrank-Zutaten wachsen nur hier. Bestehende Säure-Funktion (ACID_RISE) bleibt aus, bis sie hier eingebaut wird.
4. **Eisfabrik.** Rutschige Eisflächen, Förderbänder. Kälte-Anzeige: ohne Wärme-Ausrüstung sinkt das Tempo.
5. **Lava-Schmiede.** Lava-Flüsse, Hitze-Anzeige. Zugang nur mit Hitzeschild. Hier steht die große Schmiede für Handwerk (Welle 4).
6. **Himmelsschiff-Archipel.** Inseln auf Wolken, Brücken, Ballons, Gleiter. Erste Zone mit Höhe und Fallen-Gefahr (kein Sofort-Tod, Wiederbeleben am Brückenanfang).
7. **Tiefsee-Wrackfeld.** Dunkel, Leuchtwesen, Druck-Anzeige. Zugang nur mit Tauchanzug. Abyssal-Titanen.
8. **Neon-Stadt-Ruine.** Neon, Regen, Laser, Wachroboter. Diebe klauen Beute (Spieler muss sie jagen).
9. **Reaktor-Kern.** Endgebiet. Strahlungs-Pulse im Takt, stärkste Titanen, Endboss mit Einführungs-Szene.
10. **Geheiminseln.** Jeden Tag andere Zufalls-Insel mit seltener Beute; Zugang über Schatzkarte.

## Reihenfolge des Baus
Welle 1: Weltkarte + Zonen 2 und 3. Welle 5: Zonen 4 bis 6. Welle 8: Zonen 7 bis 9. Geheiminseln ab Welle 5. Siehe `docs/AUFTRAG_WELTAUSBAU.md` Abschnitt 15.

## Offene Entscheidungen (Claude entscheidet, falls nichts anderes gesagt wird)
- Ob die Zonen als eine große Karte (Streaming) oder als getrennte Plätze mit Teleport gebaut werden. Vorschlag: **eine Karte mit Streaming**, weil Schnellreise per Boot/Zeppelin dann echte Wege hat. Das wird in Welle 1 an der Handy-Bildrate gemessen (Stufe C) und bei Bedarf geändert.
