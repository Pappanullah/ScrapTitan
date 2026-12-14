# Prüfwerkzeuge

| Werkzeug | Aufruf | Meldet |
|---|---|---|
| `karte.py` | `python tools/pruefen/karte.py` | Module, Lade-Ringe, Fernleitungen, Spielstand-Felder nach `docs/karten/` |
| `anzeige.luau` | Inhalt in Studio im laufenden Spiel ausführen (Ansicht Client) | abgeschnittene und zu kleine Schrift, kleine Knöpfe, Überlappungen, verdeckte Fläche |

Grenzen von `anzeige.luau`: Gerätesimulation zählt nur für das Aussehen, nicht für Finger und
Leistung. „Verdeckt %“ zählt offene Fenster mit und ist darum nur ohne Fenster aussagekräftig.
