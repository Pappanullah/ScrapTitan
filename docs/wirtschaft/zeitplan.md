# Wirtschaft: Zeitplan und Zielkurve (Welle 0)

Stand: 15.12.2026. **Beweisstufe: D/E. Das sind Ziele und Rechnungen aus dem Code, keine Messung am laufenden Spiel.**
Die Messung kommt mit Welle 4 (Reiter MESSEN der Dev-Konsole, Geld pro Minute je Quelle). Offener Punkt U-04 (Einnahmen aller Geldquellen zusammen) ist damit noch nicht erledigt.

## Was heute im Code steht (gelesen, D)
- Schneider-Stärke: 16 Stufen, Kosten 0 bis 1.000.000 (`Upgrades.luau`); Tasche: nur 7 Stufen bis 4.000, weil ein ganzer Titan höchstens 271 kg wiegt.
- Zonen-Profile (`EconomyConfig.luau`): 6 alte Profile mit Geld-Faktor ×1,0 bis ×3,5.
- Wiedergeburt: Geld-Bonus bis ×6; Soft-Cap ab ×6, hartes Maximum ×18.
- Eine Geld-Kurve für die Tasche endet bei Stufe 7: danach gibt es **keine Geld-Senke mehr** außer Stärke/Tempo/Magnet. Das ist der Grund, warum Geld „leicht“ wirkt: bald ist alles Wichtige gekauft.

## Ziel-Spielzeit ohne Bezahlen (aktive Minuten)
| Meilenstein | Ziel |
|---|---|
| erste Aufwertung | 2 Min. |
| erster Boss (Rost-Krake) besiegt | 25 Min. |
| Zone 2 offen | 1 h |
| Zone 3 | 2,5 h |
| Zone 4 | 5 h |
| Zone 5 | 8 h |
| Zone 6 | 12 h |
| Zone 7 | 18 h |
| Zone 8 | 26 h |
| Zone 9 (Endzone) | 40 h |
| alle Wiedergeburts-Stufen, Sammlungen | 100 h+ |

## Zielkurve: Einkommen und Preise
Regel: **Preise wachsen schneller als Einkommen.** Je Zone steigt der Geld-Faktor um ca. ×1,3 bis ×1,4, die Preise der nächsten Ausrüstung um ca. ×2 bis ×2,5. So dauert jede Stufe etwas länger als die vorige, ohne harte Mauer.

Rechenbeispiel (Entwurf, Zahlen sind Startwerte zum Messen und Nachstellen):
| Zone | Geld-Faktor | Ziel Geld/Min | nächster großer Kauf | Dauer des Kaufs |
|---|---|---|---|---|
| 1 | ×1,0 | 150 | 1.500 | ca. 10 Min. |
| 2 | ×1,6 | 400 | 12.000 | ca. 30 Min. |
| 3 | ×2,2 | 800 | 40.000 | ca. 50 Min. |
| 4 | ×3,0 | 1.500 | 120.000 | ca. 80 Min. |
| 5 | ×4,2 | 3.000 | 400.000 | ca. 130 Min. |
| 6 | ×5,5 | 5.500 | 1.000.000 | ca. 180 Min. |
Diese Spalten sind **Entwurf (E)**. Sie werden in Welle 4 gegen die echte Messung gestellt und angepasst, nicht schöngerechnet.

## Währungen (Entwurf)
| Währung | Quelle | Senke | Grenze |
|---|---|---|---|
| Schrottgeld | Verkauf, Quests | Aufwertungen, Reisen, Reparatur | keine, aber Soft-Cap beim Geld-Faktor |
| Zahnräder | Zerlegen (Gegner, Titanen) | Handwerk, Verbessern | Tageslimit |
| Kern-Splitter | Titan-Kerne | Wiedergeburt, Kern-Talente | je Kern 1 |
| Zonen-Marken (je Zone) | Zonen-Aufträge, Boss | Zonen-Händler (Kosmetik, Rezepte) | Wochenlimit |
| Robux-Währung | Shop (Platzhalter, nicht gebaut) | Shop | von Roblox bestimmt |

## Geld-Senken (neu zu bauen, Welle 4)
Reparatur der Ausrüstung · Reisekosten (Schnellreise teuer, Weg zu Fuß gratis) · Handwerksgebühr · Dock-Unterhalt · Wiederbeleben (kleine Strafe) · Marktgebühr · Ausrüstung verbessern.

## Anti-Inflation
Abnehmender Ertrag bei gleicher Handlung hintereinander (z. B. ×0,9 je Wiederholung, Erholung nach 5 Min.), Bonus fürs Abwechseln (Schneiden, Jagen, Auftrag, Boss), Tageslimit auf passive Quellen.

## Wie bezahlen hier hilft (Zeit-Ersparnis, Entwurf)
Ein 2×-Geld-Boost über 30 Min. spart bei ca. 800 Geld/Min. rund 24.000 Geld = etwa 30 Min. Spielzeit in Zone 3. Die Anzeige im Shop rechnet das später aus dem **gemessenen** Geld/Min des Spielers selbst, nicht aus einem festen Wert.
Nichts ist ohne Bezahlen unmöglich; bezahlen verkürzt nur die Zeit.

## Prüfungen
Check 29 (`tests/run_all.luau`) stellt sicher, dass Zeit und Geld-Faktor je Zone steigen. Welle 4 ergänzt: Preise wachsen schneller als gemessenes Einkommen.
