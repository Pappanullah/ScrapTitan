# Abnahme Paket 03: die Bosse

Stand 19.12.2026. Beweisstufe: Bildurteil (Stufe D fürs Spiel: **nichts davon ist im Spiel**).
Geprüft: 12 Bilder in `docs/referenzen/eingang/`, jedes mit 4 Ansichten (vorn, links, hinten, schräg), 2720×1530.
Alle 12 haben den richtigen Stil (bunte Spielzeug-Blechfigur, dunkelblaue Nähte, helle graue Fläche), keine Schrift, keine Logos.
„Mit Regeln“ heißt: Die genannte Ansicht gewinnt oder die Regel ersetzt den Fehler im Bild.

| Bild | Urteil | Regel |
|---|---|---|
| Boss_RustKraken | mit Regeln | Vorderansicht gewinnt: Taucherglocke, zwei Messing-Augen, Gitter-Mund, Ventilrad, genau 6 Arme (je 2 Klauen/Anker links und rechts, 2 Tentakel vorne). Der rosa Tentakel-Streifen rechts in der Schrägansicht ist ein Bildfehler. In der linken Seitenansicht fehlt das zweite Auge: das Gesicht hat zwei. |
| Boss_BogMother | mit Regeln | Kessel-Bauch grün auf vier Rohr-Beinen, Deckel-Hut schief, Löffel in der linken Hand, Bullauge mit violettem Trank im Bauch. Die drei Eier gehören an den Rücken (Rückansicht und Seite), vorne keine Eier. |
| Boss_FrostForeman | angenommen | Alle vier Ansichten stimmen überein: Helm mit Lampe, Eisbart, Kristalle auf den Schultern, Klemmbrett am Gürtel, blaues Herzglas. |
| Boss_MagmaSmith | angenommen | Hammer in der linken Hand, Zange rechts, glühendes Ofengitter im Bauch, zwei Rohre am Rücken. Schweißermaske mit Filter. |
| Boss_StormAdmiral | mit Regeln | Rumpf ist ein längliches Boot (Seitenansicht gewinnt), Vorderansicht zeigt es schmal. Kapitänsmütze gelb, Segel hinten, je eine Kanone links und rechts, vier Propeller als Füße. |
| Boss_LeviathanBell | mit Regeln | Glocke mit Zähnen, zwei große Augen, Laterne oben, hinten Kette mit Anker, vorne zwei Flossenbeine. Die Zahl der Beine ist in den Ansichten nicht eindeutig: Regel: zwei Flossenbeine vorn, zwei kleinere hinten. |
| Boss_GridWarden | angenommen | Bildschirm-Kopf mit zwei rosa Augen, zwei Antennen, Schild links, Leuchtstab rechts, Kabel an Brust und Armen. |
| Boss_CoreSovereign | angenommen | Schwebende Figur ohne Beine: Krone, Kern-Medaillon, Umhang, Bohrer-Unterteil, losgelöste Hände. Schwebt über dem Boden (Schatten darunter). |
| Boss_SkyWhale | angenommen | Blauer Wal als Ballon mit Weidenkorb an Seilen, Schornstein oben, zwei Propeller seitlich. |
| Boss_GoldColossus | angenommen | Goldener Tresor-Koloss: Tresorrad vorne, Ringe an Armen, Münzschlitz auf dem Kopf. |
| Boss_SlagHeart | angenommen | Herzförmiger Kessel auf vier Rohr-Beinen, drei rauchende Rohre, Gitter-Mund, wütende Augen, glühende Risse. |
| Boss_Hafenkrabbe | angenommen | Kisten-Krabbe: eine große Goldklaue links, eine kleine rechts, Rohr und Korken oben, sechs Beine. |

## Allgemeine Regeln für alle Bosse
- Standardfigur steht auf dem Boden, Füße bei Höhe 0, Blick nach vorn (−Y in Blender).
- Teile, die sich später bewegen sollen (Arme, Augen, Klauen, Propeller, Hammer), sind eigene Gruppen.
- Trefferfläche und Lebenspunkte bleiben, wie in `BossConfig.luau`.
- Dreiecke je Boss höchstens 8000.

## Bekannte Schwächen der Vorlagen
- RustKraken: Rückansicht hat andere Tentakel-Windungen als die Vorderansicht.
- BogMother: Löffel erscheint auf der Rückansicht nicht, Hand dort leer.
- StormAdmiral: Breite in der Vorderansicht passt nicht zur Länge in der Seitenansicht.
- LeviathanBell: Bein-Zahl und Ankerlänge unterscheiden sich je Ansicht.
- SlagHeart: Bodenlinie läuft bei einer Ansicht durch die Füße.
