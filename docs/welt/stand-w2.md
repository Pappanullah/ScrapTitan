# Welle 2: Gegner (15.12.2026)
10 Arten in `EnemyConfig.luau`, 41 Gegner auf den zwei neuen Inseln, Verhalten in `EnemyService.luau`.

| Art | Zone | Verhalten |
|---|---|---|
| Sandflitzer | Wüste | schneller Nahkämpfer |
| Zahnrad-Käfer | Wüste | langsam, viel Leben |
| Sprungfeder | Wüste | springt an, danach benommen |
| Staubwirbel | Wüste | Sturmlauf mit roter Linie, danach Pause |
| Uhrwerk-Heiler | Wüste | heilt Gegner, greift nicht an |
| Schlammkriecher | Sümpfe | Schwarm zu dritt |
| Säurespucker | Sümpfe | Fernangriff mit rotem Kreis |
| Moor-Lauerer | Sümpfe | versteckt, Blasen verraten ihn |
| Giftblüte | Sümpfe | steht, Puls-Kreis |
| Schlamm-Dieb | Sümpfe | klaut ein Beutestück und flieht |

| Geprüft | Stufe |
|---|---|
| 41 Gegner entstehen, keine Fehler im Log | B |
| Sandflitzer per gedrücktem „CUT“-Knopf zerlegt: +$14, Beute im Beutel | B (PC), Gegner per Konsole gespawnt (C) |
| Gegner treffen den Spieler (Leben sank auf 52) | B |
| Selbsttest (entsteht, Schaden, Tod, Beute) im Rauchtest | C |
| Sümpfe-Gegner sichtbar | B (Bild) |
| Sturmlauf, Sprung, Spucke, Lauerer, Giftkreis, Heilung, Diebstahl einzeln gesehen | NICHT geprüft (D) |
| Handy-Ansicht und Bildrate mit 41 Gegnern | NICHT geprüft |
Offen: keine eigenen Gegner-Geräusche, keine Animationen (Teile starr), Gegner haben keine Boden-Kollision mit Dünen, kein Tod-Effekt, Balance ungemessen.
