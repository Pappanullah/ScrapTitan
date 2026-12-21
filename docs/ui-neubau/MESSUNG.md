# UI-Neubau: Messung (Stand 21.12.2026)

Alle Werte aus Roblox Studio am PC (Stufe B fuer Studio, Stufe E fuer ein echtes Handy: dort nicht gemessen).

| Messung | Wert | Wie |
|---|---|---|
| Vorgeladene Bilder beim Start | 37 (Knoepfe, Titelbaender, Schliessen-Knopf, Shop-Karten, Toasts) | Attribut `UiPreloadCount` am Spieler |
| Dauer des Vorladens | 2159 ms, laeuft im Hintergrund nach dem Start, blockiert nichts | Attribut `UiPreloadMs` |
| Gui-Speicher gesamt (alles, nicht nur Bilder) | 53,4 MB | Stats, Tag Gui |
| Grafik-Textur-Speicher gesamt | 58,8 MB | Stats, Tag GraphicsTexture |
| Gesamtspeicher Studio-Client | 3032 MB (Studio-Overhead, nicht aussagekraeftig fuers Handy) | Stats |

Offen (nur am echten Handy messbar, steht in nutzer-tests.md): Bildrate mit offenem Fenster, Speicher nach 10 Minuten, Wärme.
Schaetzung aus der Upload-Liste: alle 470 Bilder zusammen etwa 29 MB entpackt, wenn alle gleichzeitig geladen waeren. Das passiert nicht, weil nur Benutzte geladen werden (Stufe D).
