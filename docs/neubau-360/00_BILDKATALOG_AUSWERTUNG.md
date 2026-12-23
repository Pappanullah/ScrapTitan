# Auswertung der 313 Bilder (23.12.2026)

## Methode und Beweisstufe
- Sieben Sonnet-Agenten sahen je 45 Bilder einzeln an (Nr 1 bis 313, keine Luecke, keine Doppelte, keine Hash-Dublette; Datei `01a_DATEILISTE_musterspiel_313.md`).
- Ich habe je Gruppe 10 Bilder nachgesehen (70 Bilder, auf Kontaktboegen 2 mal 5, verkleinert): 69 von 70 Aussagen bestaetigt. Abweichung: Nr 311, der Agent meldete eine Mickey-Mouse-Hand, ich sehe nur klassische weisse Zeichentrick-Handschuhe (Eintrag korrigiert, bleibt Hinweis). Ausserdem habe ich die 8 Sound-Blaetter 216 bis 223 von Gemini-Fehler auf unbrauchbar umgestellt (Gemini kann keinen Ton, das Blatt ist reiner Text). Keine Gruppe musste neu gesehen werden (Grenze: mehr als 1 von 10). Zusatz: Die acht Gegner-Modellboegen 271 bis 278 habe ich einzeln am vollen Bild gesehen (die Pakete 01 bis 08 haengen daran): 7 von 8 Agenten-Urteilen bestaetigt; 271 hatte der Agent als fehlerfrei gemeldet, der Zahnrad-Kaefer ist aber kein Kaefer (jetzt mit Korrektur, Beschreibung unten); 278 (zwei fast gleiche Golems) bestaetigt.
- Beweisstufe: D (Bild gelesen). Auf den verkleinerten Kontaktboegen sind sehr kleine Schriften nicht pruefbar; die Agenten sahen die Bilder in voller Aufloesung.

## (c) Zahlen
| Was | Zahl |
|---|---|
| Bilder gesamt | 313 |
| brauchbar | 89 |
| mit Korrektur | 208 (davon nur wegen Text: 123) |
| Gemini-Fehler | 8 |
| unbrauchbar | 8 |
| Bilder 1 bis 270 mit Text im Bild | 258 von 270 |
| Bilder 271 bis 313 mit Text im Bild | 0 von 43 |
| Bilder 271 bis 313: brauchbar / mit Korrektur | 32 / 11 |
| Qualitaet 5 / 4 / 3 | 105 / 179 / 29 |

Haeufigste Fehlerarten (ein Bild kann mehrere haben):

| Fehlerart | Bilder |
|---|---|
| Text oder Zahlen im Bild | 201 |
| Ansichten oder Teile unstimmig | 30 |
| abgeschnitten, verdeckt, Layout | 27 |
| Figur oder Stufe uneinheitlich | 22 |
| Sprache oder Namen falsch | 15 |
| Sonstiges | 11 |
| fremde Figur | 1 |

**Warum ist Text die haeufigste Fehlerart? Ursache steht im Prompt, nicht im Bild.** Die Prompts fuer Bild 1 bis 270 (`docs/ui-neubau/GEMINI/MUSTERSPIEL_ETAPPE_01` bis `07`) verlangen Text ausdruecklich, zum Beispiel `bold clean labels "Front", "Side", "Back"` (Etappe 03, Zeile 27) und `the text "Rust Brute - 62%"` (Zeile 213); die sieben Dateien enthalten zusammen 304 Zeilen mit text, label oder caption. Gemini hat also nur getan, was verlangt war. Die Auftraege 271 bis 313 (`gemini_auftraege/01` bis `43`) verlangen keinen Text: Ergebnis 0 von 43 Bildern mit Text. Die zweithaeufigste Ursache sind Prompts mit drei Ansichten oder Stufen in einem Bild ohne feste Teileliste (Beine, Arme, Augen): Gemini zeichnet pro Ansicht eine etwas andere Figur.

## (a) Gemini-Fehler, sortiert nach Schwere
Stufe 1: unbrauchbar und Gemini-Fehler, Stufe 2: fremde Figur oder erkennbarer Anklang, Stufe 3: inhaltliche Maengel ohne reinen Textfehler.

| Schwere | Nr | Datei | Fehlerart | Fehler |
|---|---|---|---|---|
| 1 | 216 | REF_SND_216_Menue_Laden_EN.png | Text oder Zahlen im Bild, Sprache oder Namen falsch | Datenblatt statt Bildvorlage: Gemini kann keinen Ton, das Blatt besteht fast nur aus Text; Das Bild besteht fast nur aus Text und Zahlen, Titel deutsch und Zeilen englisch gemischt. |
| 1 | 217 | REF_SND_217_Insel_EN.png | Text oder Zahlen im Bild, Sprache oder Namen falsch | Datenblatt statt Bildvorlage: Gemini kann keinen Ton, das Blatt besteht fast nur aus Text; Viel Text und Zahlen, Mute option bricht auf zwei Zeilen um, Titel deutsch und Zeilen englisch. |
| 1 | 218 | REF_SND_218_Giesserei_EN.png | Text oder Zahlen im Bild, Sprache oder Namen falsch | Datenblatt statt Bildvorlage: Gemini kann keinen Ton, das Blatt besteht fast nur aus Text; Das Bild besteht fast nur aus Text und Zahlen, Titel deutsch und Zeilen englisch gemischt. |
| 1 | 219 | REF_SND_219_Boss_EN.png | Text oder Zahlen im Bild, Sprache oder Namen falsch | Datenblatt statt Bildvorlage: Gemini kann keinen Ton, das Blatt besteht fast nur aus Text; Das Bild besteht fast nur aus Text und Zahlen, Titel deutsch und Zeilen englisch gemischt. |
| 1 | 220 | REF_SND_220_Sieg_EN.png | Text oder Zahlen im Bild, Sprache oder Namen falsch | Datenblatt statt Bildvorlage: Gemini kann keinen Ton, das Blatt besteht fast nur aus Text; Das Bild besteht fast nur aus Text und Zahlen, Titel deutsch und Zeilen englisch gemischt. |
| 1 | 221 | REF_SND_221_UI_EN.png | Text oder Zahlen im Bild, Sprache oder Namen falsch | Datenblatt statt Bildvorlage: Gemini kann keinen Ton, das Blatt besteht fast nur aus Text; Das Bild besteht fast nur aus Text und Zahlen, Titel deutsch und Zeilen englisch gemischt. |
| 1 | 222 | REF_SND_222_Schritte_EN.png | Text oder Zahlen im Bild, Sprache oder Namen falsch | Datenblatt statt Bildvorlage: Gemini kann keinen Ton, das Blatt besteht fast nur aus Text; Das Bild besteht fast nur aus Text und Zahlen, Titel deutsch und Zeilen englisch gemischt. |
| 1 | 223 | REF_SND_223_Schnitt_EN.png | Text oder Zahlen im Bild, Sprache oder Namen falsch | Datenblatt statt Bildvorlage: Gemini kann keinen Ton, das Blatt besteht fast nur aus Text; Das Bild besteht fast nur aus Text und Zahlen, Titel deutsch und Zeilen englisch gemischt. |
| 2 | 012 | REF_ART_012_Schrottinsel_Wetter.png | Text oder Zahlen im Bild | Wetter-Beschriftungen und das Schild zeigt verzerrten Kauderwelsch-Text. |
| 2 | 020 | REF_UI_020_Erste5min_03_ErsterSchnitt_EN.png | Sonstiges | Zeigt das Buch statt des ersten Schnitts; die Szene fehlt. |
| 2 | 029 | REF_UI_029_HUD_Ruhe_Tablet_PC_EN.png | Text oder Zahlen im Bild | Knopfbeschriftungen sind verzerrt und unleserlich, Figur ist ein anderer Blockkoerper. |
| 2 | 150 | REF_BOSS_150_Kontaktbogen_Bosse.png | fremde Figur, Text oder Zahlen im Bild | fremde Figur erkennbar: Groot (Bog Mother, Baumwesen mit leuchtenden Augen); dazu Text im Bild (Namen). |
| 2 | 172 | REF_UI_172_Begleiter_Seltenheit.png | Text oder Zahlen im Bild, Figur oder Stufe uneinheitlich | Zahni ist hier ein Zahn-Roboter, im Modellbogen 162 aber ein Kupfer-Zahnrad, dazu Text im Bild. |
| 2 | 175 | REF_VFX_175_Schluepfen.png | Text oder Zahlen im Bild, Figur oder Stufe uneinheitlich | Der geschluepfte Zahni ist ein Zahn-Roboter statt des Kupfer-Zahnrads aus Bogen 162, dazu Text im Bild. |
| 2 | 177 | REF_UI_177_Begleiter_Fenster_EN.png | Text oder Zahlen im Bild, Figur oder Stufe uneinheitlich | Zahni ist ein Zahn-Roboter statt Zahnrad und Flitz ein blauer Roboter statt gelbes Kueken, dazu viel Text im Bild. |
| 2 | 178 | REF_UI_178_Begleiter_LevelUp_EN.png | Text oder Zahlen im Bild, Figur oder Stufe uneinheitlich | Zahni ist ein Zahn-Roboter statt Zahnrad, dazu viel Text und Zahlen im Bild. |
| 3 | 311 | REF_UI_311_Tutorial_Zeiger_und_Tippringe.png | Sonstiges | Weisse Cartoon-Handschuhe im klassischen Zeichentrick-Stil (vier Finger, drei Linien); keine Figur und kein Logo, Anklang an Zeichentrick-Handschuhe moeglich; im Prompt eigene Hand verlangen (orangefarbener Arbeitshandschuh mit Messing-Nieten) [Agent meldete Mickey Mouse, von mir nicht bestaetigt]. |
| 4 | 019 | REF_UI_019_Erste5min_02_Titanfall_EN.png | Figur oder Stufe uneinheitlich | Der Titan ist eine runde Kugel mit Cartoon-Augen und weicht vom Titan in 018 ab. |
| 4 | 021 | REF_UI_021_Erste5min_04_Beute_EN.png | Sonstiges | Figur im gelben Raumanzug mit Helm sieht anders aus als die Figur in 018. |
| 4 | 023 | REF_UI_023_Erste5min_06_Verkaufen_EN.png | abgeschnitten, verdeckt, Layout | Figur ist ein fast gesichtsloser Block in orange, zwei leere Knoepfe rechts ohne Symbol. |
| 4 | 024 | REF_UI_024_Erste5min_07_SchnellKauf_EN.png | Figur oder Stufe uneinheitlich | Figur im orangen Anzug mit Helm weicht von der Figur in 018 ab. |
| 4 | 025 | REF_UI_025_Erste5min_08_Werkstatt_EN.png | Sonstiges | Alle Zeilen haben denselben Preis und dieselben Kosten, wirkt wie Platzhalter. |
| 4 | 026 | REF_UI_026_Erste5min_09_LevelUp_EN.png | Sonstiges | Figur ist ein blanker goldener Block ohne Ausruestung, Baeume wuerfelig. |
| 4 | 027 | REF_UI_027_Erste5min_10_Blechflitzer_EN.png | Figur oder Stufe uneinheitlich | Figur mit Kappe und blauer Ruestung weicht von der Referenzfigur ab. |
| 4 | 028 | REF_UI_028_HUD_Ruhe_KleinHandy_EN.png | Figur oder Stufe uneinheitlich | Sehr viele Knoepfe unten links, Figur weicht von der Referenzfigur ab. |
| 4 | 050 | REF_ART_050_Kraene.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig, abgeschnitten, verdeckt, Layout | Beschriftungen und ein verwaister grauer Schattenfleck rechts neben dem Magnet-Kran. |
| 4 | 066 | REF_UI_066_Gebietsschilder_EN.png | Text oder Zahlen im Bild, abgeschnitten, verdeckt, Layout | Text ist gewollt, aber kleine Symbole ueberlappen mehrere Namen (zum Beispiel Foundry, Harbor, Scrap Island). |
| 4 | 071 | REF_BOSS_071_Titanen_Familie.png | Text oder Zahlen im Bild, abgeschnitten, verdeckt, Layout | Riese 20 ist am rechten Bildrand abgeschnitten, Ziffern auf Schildern, oberes Bilddrittel leer. |
| 4 | 072 | REF_BOSS_072_Titan01_Schrottling.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig | Beschriftungen Front, Side, Back, sonst alle drei Ansichten gleicher Koerper. |
| 4 | 073 | REF_BOSS_073_Titan02_Blechlaeufer.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig | Beschriftungen Front, Side, Back, Arme und Beine sehr duenn fuer ein Spielzeug. |
| 4 | 074 | REF_BOSS_074_Titan03_RostBrocken.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig | Beschriftungen Front, Side, Back, sonst alle drei Ansichten gleicher Koerper. |
| 4 | 076 | REF_BOSS_076_Titan05_KesselBot.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig | Beschriftungen Front, Side, Back, sonst alle drei Ansichten gleicher Koerper. |
| 4 | 077 | REF_BOSS_077_Titan06_KranKoloss.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig | Beschriftungen Front, Side, Back, der Kranarm erscheint im Seitenbild vor dem Koerper statt dahinter. |
| 4 | 078 | REF_BOSS_078_Titan07_BohrWuehler.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig | Beschriftungen Front, Side, Back, sonst alle drei Ansichten gleicher Koerper. |
| 4 | 079 | REF_BOSS_079_Titan08_PanzerWalze.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig | Trichter und Rohr sitzen im Rueckbild auf derselben Bildseite wie vorn statt gespiegelt, dazu Beschriftungen. |
| 4 | 080 | REF_BOSS_080_Titan09_MagnetMauler.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig | Der Magnet-Kopf ist im Seitenbild als gebogener Haken statt als flacher Balken gezeichnet, dazu Beschriftungen. |
| 4 | 082 | REF_BOSS_082_Titan11_RaketenRoller.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig | Beschriftungen Front, Side, Back, sonst alle drei Ansichten gleicher Koerper. |
| 4 | 083 | REF_BOSS_083_Titan12_EisZermalmer.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig | Beschriftungen Front, Side, Back, sonst alle drei Ansichten gleicher Koerper. |
| 4 | 084 | REF_BOSS_084_Titan13_LavaSchmelzer.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig | Beschriftungen Front, Side, Back, sonst alle drei Ansichten gleicher Koerper. |
| 4 | 086 | REF_BOSS_086_Titan15_NeonNarr.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig | Beschriftungen Front, Side, Back, sonst alle drei Ansichten gleicher Koerper. |
| 4 | 087 | REF_BOSS_087_Titan16_SandSkorpion.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig | Beschriftungen Top, Side, Front, es fehlt eine Rueckansicht und die Beinzahl ist von oben (8) und von der Seite schwer zu pruefen. |
| 4 | 088 | REF_BOSS_088_Titan17_WolkenKite.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig | Beschriftungen Front, Side, Back, sonst alle drei Ansichten gleicher Koerper. |
| 4 | 089 | REF_BOSS_089_Titan18_AnkerRiese.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig | Beschriftungen Front, Side, Back, sonst alle drei Ansichten gleicher Koerper. |
| 4 | 100 | REF_VFX_100_Landezone.png | abgeschnitten, verdeckt, Layout | Die Zahl 3 auf der Plakette ist eine Zahl im Bild. |
| 4 | 109 | REF_UI_109_Titan_Regen_EN.png | Text oder Zahlen im Bild, Figur oder Stufe uneinheitlich | Banner, Untertitel, Zaehler, Uhrzeit und Stufenzahl sind Text. |
| 4 | 111 | REF_BOSS_111_RostKrake_3Ansichten.png | Text oder Zahlen im Bild, abgeschnitten, verdeckt, Layout | Titel-Plakette und Beschriftungen Front, Side, Back sind Text. |
| 4 | 117 | REF_BOSS_117_MoorMutter_3Ansichten.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig | Titel und Beschriftungen sind Text, Kopf wirkt vorn froschartig und in der Seitenansicht schildkroetenartig. |
| 4 | 129 | REF_BOSS_129_GlockenLeviathan_3Ansichten.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig | Titel und Beschriftungen sind Text, der Propellerschwanz ist in der Vorderansicht nur verschwommen sichtbar. |
| 4 | 131 | REF_BOSS_131_GlockenLeviathan_Arena.png | Text oder Zahlen im Bild, Figur oder Stufe uneinheitlich | Die Legende rechts besteht aus Text, die blaue Trefferzone weicht vom Rot der anderen Arenen ab. |
| 4 | 132 | REF_BOSS_132_NetzWaechter_3Ansichten.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig | Titel und Beschriftungen sind Text, der Kabelschwanz ist in der Vorderansicht halbtransparent. |
| 4 | 138 | REF_BOSS_138_Himmelswal_3Ansichten.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig | Text im Bild (Titel und Ansichtsnamen); Rueckansicht zeigt einen Propellerring, der in Front und Seite nicht zu sehen ist. |
| 4 | 141 | REF_BOSS_141_GoldKoloss_3Ansichten.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig | Text im Bild (Titel und Ansichtsnamen). |
| 4 | 144 | REF_BOSS_144_Schlackenherz_3Ansichten.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig | Text im Bild (Titel und Ansichtsnamen). |
| 4 | 158 | REF_CHAR_158_Figur_Stufen.png | Text oder Zahlen im Bild, Figur oder Stufe uneinheitlich | Text im Bild (Titel und drei Stufenschilder). |
| 4 | 162 | REF_CHAR_162_Begleiter_Zahni.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig, Figur oder Stufe uneinheitlich | Text im Bild (Titel, Ansichtsnamen, Stufenschilder). |
| 4 | 163 | REF_CHAR_163_Begleiter_Packo.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig, Figur oder Stufe uneinheitlich | Text im Bild; Stufe 2 und 3 haben keine Arme und Beine mehr wie in den Hauptansichten. |
| 4 | 164 | REF_CHAR_164_Begleiter_Flitz.png | Text oder Zahlen im Bild, Figur oder Stufe uneinheitlich | Text im Bild; Stufe 3 sieht aus wie ein anderes Wesen (Goldvogel mit Helm). |
| 4 | 165 | REF_CHAR_165_Begleiter_Schnippi.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig, Figur oder Stufe uneinheitlich | Text im Bild; Schleife fehlt in der Vorderansicht und in den Stufen, Seitenansicht wirkt wie anderer Koerper mit Panzerhaube. |
| 4 | 166 | REF_CHAR_166_Begleiter_Herzi.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig, Figur oder Stufe uneinheitlich | Text im Bild (drei Stufenschilder), Ansichten ohne Beschriftung. |
| 4 | 167 | REF_CHAR_167_Begleiter_Jaeger.png | Text oder Zahlen im Bild, Figur oder Stufe uneinheitlich | Text im Bild (drei Stufenschilder). |
| 4 | 168 | REF_CHAR_168_Begleiter_Schildi.png | Text oder Zahlen im Bild, Figur oder Stufe uneinheitlich | Text im Bild (drei Stufenschilder). |
| 4 | 169 | REF_CHAR_169_Begleiter_Goldi.png | Text oder Zahlen im Bild, Figur oder Stufe uneinheitlich | Text im Bild (drei Stufenschilder). |
| 4 | 182 | REF_ITEM_182_Materialien.png | Text oder Zahlen im Bild, abgeschnitten, verdeckt, Layout | Text: fuenf Beschriftungen, untere Haelfte des Bildes leer. |
| 4 | 189 | REF_ITEM_189_Werkzeuge.png | Text oder Zahlen im Bild, Figur oder Stufe uneinheitlich, abgeschnitten, verdeckt, Layout | Text: sechs Namensschilder, grosse leere Abstaende zwischen den Stufen. |
| 4 | 191 | REF_VFX_191_Sparks.png | Text oder Zahlen im Bild, abgeschnitten, verdeckt, Layout | Text: Beschriftungen, die Plakette Low Effects verdeckt die Ecke der letzten Kachel. |
| 4 | 192 | REF_VFX_192_Steam.png | Text oder Zahlen im Bild, abgeschnitten, verdeckt, Layout | Text: Beschriftungen, Plakette Low Effects ragt in die letzte Kachel. |
| 4 | 193 | REF_VFX_193_Smoke.png | Text oder Zahlen im Bild, abgeschnitten, verdeckt, Layout | Text, und die Plakette Low Effects verdeckt einen Teil der Konfetti-Kachel. |
| 4 | 194 | REF_VFX_194_Cartoon.png | Text oder Zahlen im Bild, abgeschnitten, verdeckt, Layout | Text, und die Plakette Low Effects ueberdeckt die Regenbogen-Kachel. |
| 4 | 195 | REF_VFX_195_Shock.png | Text oder Zahlen im Bild, abgeschnitten, verdeckt, Layout | Text, Boss-Kachel von der Plakette teilweise verdeckt, zweizeilige Beschriftung ragt aus der Kachel. |
| 4 | 196 | REF_VFX_196_Coin.png | Text oder Zahlen im Bild, abgeschnitten, verdeckt, Layout | Text, Golden-Shower-Kachel teilweise von der Plakette verdeckt. |
| 4 | 197 | REF_VFX_197_Sparkle.png | Text oder Zahlen im Bild, abgeschnitten, verdeckt, Layout | Text, Plakette Low Effects reicht in die Halo-Kachel. |
| 4 | 198 | REF_VFX_198_Rarity.png | Text oder Zahlen im Bild, abgeschnitten, verdeckt, Layout | Text, untere Bildhaelfte leer und kleine Low-Effects-Plakette ohne klaren Sinn. |
| 4 | 199 | REF_VFX_199_Weather.png | Text oder Zahlen im Bild, abgeschnitten, verdeckt, Layout | Text, im Feld Wind Swirls fehlt die vierte Variante (von Plakette verdeckt), Sandkoerner sehen wie Steine aus. |
| 4 | 200 | REF_VFX_200_Healing.png | Text oder Zahlen im Bild, abgeschnitten, verdeckt, Layout | Text, Beschriftung Healing Bubble zweizeilig und von der Plakette bedraengt. |
| 4 | 201 | REF_VFX_201_Shield.png | Text oder Zahlen im Bild, abgeschnitten, verdeckt, Layout | Text, Beschriftung Rainbow Shield sitzt mitten in der Kachel und die Plakette ragt hinein. |
| 4 | 202 | REF_VFX_202_Poison.png | Text oder Zahlen im Bild, abgeschnitten, verdeckt, Layout | Text, der Tropfen in Drip Pink Core ragt oben aus der Kachel, Beschriftung Acid Rain Drops kleiner als die anderen. |
| 4 | 203 | REF_VFX_203_Ice.png | Text oder Zahlen im Bild, abgeschnitten, verdeckt, Layout | Text, die Kachel Ice Crack ist anders gestaltet (hellblau randlos) und von der Plakette verdeckt. |
| 4 | 204 | REF_VFX_204_Fire.png | Text oder Zahlen im Bild, abgeschnitten, verdeckt, Layout | Text, Plakette Low Effects verdeckt Teil der Sparkler-Kachel. |
| 4 | 205 | REF_VFX_205_Lightning.png | Text oder Zahlen im Bild, Ansichten oder Teile unstimmig, abgeschnitten, verdeckt, Layout | Text, Plakette Low Effects ragt in die Magnetic-Swirl-Kachel. |
| 4 | 206 | REF_VFX_206_Portals.png | Text oder Zahlen im Bild, abgeschnitten, verdeckt, Layout | Text, Plakette Low Effects verdeckt Ecke der Hop-Kachel. |
| 4 | 227 | REF_UI_227_Emote_Rad_EN.png | Text oder Zahlen im Bild, abgeschnitten, verdeckt, Layout | Der Text SELECT EMOTE unten ist am Bildrand halb abgeschnitten. |
| 4 | 230 | REF_VFX_230_Kontaktbogen.png | Figur oder Stufe uneinheitlich | Die Figur in den Szenen-Kacheln ist eine Standard-Roblox-Blockfigur statt der Spielfigur mit Fliegerbrille und Overall. |
| 4 | 233 | REF_UI_233_Shop_Eier_EN.png | Sonstiges | Nur das Basic Egg zeigt Wahrscheinlichkeiten (winzig klein), obwohl die Fusszeile sagt, dass sie bei jedem Ei stehen. |
| 4 | 253 | REF_UI_253_Handel_EN.png | abgeschnitten, verdeckt, Layout | Die Fusszeile Trades are free sitzt direkt am unteren Bildrand und wirkt abgeschnitten. |
| 4 | 269 | REF_UI_269_Shop_Geraete_EN.png | Sonstiges | Der Ultrawide-Rahmen ist deutlich schmaler als 32:9, und das Fenster passt sich auf den Geraeten kaum an. |
| 4 | 271 | REF_BOSS_271_Gegner_Wueste_Modellbogen.png | Ansichten oder Teile unstimmig | Zahnrad-Kaefer sieht nicht wie ein Kaefer aus: goldener Nashorn-Golem mit Zahnrad-Schild, Vorder- und Seitenansicht wirken wie zwei Koerper (Fix 01 verlangt EIN Kaefer-Tier mit sechs Beinen; vom Agenten uebersehen, von mir am vollen Bild gesehen). |
| 4 | 278 | REF_BOSS_278_Gegner_Reaktorkern_Modellbogen.png | Sonstiges | Kern-Waechter und Schmelz-Brocken haben fast dieselbe Silhouette (zwei Golems), der Auftrag verlangt klar verschiedene Umrisse. |
| 4 | 279 | REF_VFX_279_Gegner_Angriffsauftakt_Nahkampf.png | Sonstiges | Reihe 1 (Schlag von oben) und Reihe 3 (Ausfallschritt) sehen fast gleich aus, und die Warnflaeche steht nur im ersten Bild statt als eigener vierter Schritt. |
| 4 | 282 | REF_BOSS_282_Titan_Rueckseite_Detail.png | Ansichten oder Teile unstimmig | In der Rueckansicht stehen halbtransparente Geisterarme hinter dem Koerper (Bildfehler). |
| 4 | 283 | REF_BOSS_283_Titan_Teile_fallen_ab.png | Ansichten oder Teile unstimmig | Bild 1 und 2 sind fast gleich, der Titan zeigt die Rueckseite mit Luke statt Vorderseite mit gelben Augen und Brustkern, und es gibt halbtransparente Geisterarme. |
| 4 | 290 | REF_UI_290_Icon_Raster_Reiter_Status.png | Sonstiges | Die Emote-Maske hat ein lachendes Gesicht und die Freunde-Koepfe haben Augen, obwohl der Auftrag ein gesichtsloses Emote-Symbol verlangt. |
| 4 | 295 | REF_CHAR_295_Figur_Ausruestung_Seite_Stufen.png | Figur oder Stufe uneinheitlich | Stufe 5 hat andere Proportionen und Kopfform als Stufe 1 bis 4, es ist nicht dieselbe Figur mit nur anderer Ausruestung. |
| 4 | 296 | REF_CHAR_296_Emote_Posen_ohne_Gesichter.png | Sonstiges | Die Tanz-Pose sieht wie eine Kampfhaltung aus und ist an der Silhouette nicht als Tanz lesbar. |
| 4 | 308 | REF_VFX_308_Status_Marker_ueber_Gegnern.png | Ansichten oder Teile unstimmig | Die Marke Flucht (laufende Beine) sieht wie ein Roboterarm aus und ist bei 48 Pixeln nicht lesbar. |

## (b) Welche Auftraege sind wirklich erfuellt (Auftrag 01 bis 43 gegen Bild 271 bis 313)

| Auftrag | Bild | Erfuellt | Grund |
|---|---|---|---|
| 01 | REF_BOSS_271_Gegner_Wueste_Modellbogen.png | teilweise | Zahnrad-Kaefer sieht nicht wie ein Kaefer aus: goldener Nashorn-Golem mit Zahnrad-Schild, Vorder- und Seitenansicht wirken wie zwei Koerper (Fix 01 verlangt EIN Kaefer-Tier mit sechs Beinen; vom Agenten uebersehen, von mir am vollen Bild gesehen). |
| 02 | REF_BOSS_272_Gegner_SaeureMoor_Modellbogen.png | Ja | kein Mangel gefunden |
| 03 | REF_BOSS_273_Gegner_Eisfabrik_Modellbogen.png | Ja | kein Mangel gefunden |
| 04 | REF_BOSS_274_Gegner_LavaSchmiede_Modellbogen.png | Ja | kein Mangel gefunden |
| 05 | REF_BOSS_275_Gegner_WolkenInseln_Modellbogen.png | Ja | kein Mangel gefunden |
| 06 | REF_BOSS_276_Gegner_AbgrundWrack_Modellbogen.png | Ja | kein Mangel gefunden |
| 07 | REF_BOSS_277_Gegner_NeonSpielplatz_Modellbogen.png | Ja | kein Mangel gefunden |
| 08 | REF_BOSS_278_Gegner_Reaktorkern_Modellbogen.png | teilweise | Kern-Waechter und Schmelz-Brocken haben fast dieselbe Silhouette (zwei Golems), der Auftrag verlangt klar verschiedene Umrisse. |
| 09 | REF_VFX_279_Gegner_Angriffsauftakt_Nahkampf.png | teilweise | Reihe 1 (Schlag von oben) und Reihe 3 (Ausfallschritt) sehen fast gleich aus, und die Warnflaeche steht nur im ersten Bild statt als eigener vierter Schritt. |
| 10 | REF_VFX_280_Gegner_Angriffsauftakt_Spucker.png | Ja | kein Mangel gefunden |
| 11 | REF_VFX_281_Gegner_Treffer_Tod.png | Ja | kein Mangel gefunden |
| 12 | REF_BOSS_282_Titan_Rueckseite_Detail.png | teilweise | In der Rueckansicht stehen halbtransparente Geisterarme hinter dem Koerper (Bildfehler). |
| 13 | REF_BOSS_283_Titan_Teile_fallen_ab.png | teilweise | Bild 1 und 2 sind fast gleich, der Titan zeigt die Rueckseite mit Luke statt Vorderseite mit gelben Augen und Brustkern, und es gibt halbtransparente Geisterarme. |
| 14 | REF_BOSS_284_Boss_Portraets_Raster.png | Ja | kein Mangel gefunden |
| 15 | REF_BOSS_285_Boss_Auftritt_Storyboard.png | Ja | kein Mangel gefunden |
| 16 | REF_UI_286_Zustaende_leer_gesperrt_fehler.png | Ja | kein Mangel gefunden |
| 17 | REF_UI_287_Handy_HUD_Kampf_Querformat.png | Ja | kein Mangel gefunden |
| 18 | REF_UI_288_Handy_Fenster_Shop_Querformat.png | Ja | kein Mangel gefunden |
| 19 | REF_UI_289_Icon_Raster_Werkzeuge_Ressourcen.png | Ja | kein Mangel gefunden |
| 20 | REF_UI_290_Icon_Raster_Reiter_Status.png | teilweise | Die Emote-Maske hat ein lachendes Gesicht und die Freunde-Koepfe haben Augen, obwohl der Auftrag ein gesichtsloses Emote-Symbol verlangt. |
| 21 | REF_ART_291_Insel_Wahrzeichen_Sheet_1.png | Ja | kein Mangel gefunden |
| 22 | REF_ART_292_Insel_Wahrzeichen_Sheet_2.png | Ja | kein Mangel gefunden |
| 23 | REF_ART_293_Bewegte_Dinge_je_Insel.png | Ja | kein Mangel gefunden |
| 24 | REF_UI_294_Ladebildschirm_Boss.png | Ja | kein Mangel gefunden |
| 25 | REF_CHAR_295_Figur_Ausruestung_Seite_Stufen.png | teilweise | Stufe 5 hat andere Proportionen und Kopfform als Stufe 1 bis 4, es ist nicht dieselbe Figur mit nur anderer Ausruestung. |
| 26 | REF_CHAR_296_Emote_Posen_ohne_Gesichter.png | teilweise | Die Tanz-Pose sieht wie eine Kampfhaltung aus und ist an der Silhouette nicht als Tanz lesbar. |
| 27 | REF_VFX_297_Telegraph_Formen.png | Ja | kein Mangel gefunden |
| 28 | REF_VFX_298_Schwachstellen_Marker.png | Ja | kein Mangel gefunden |
| 29 | REF_VFX_299_Titan_Rauch_Risse_Nahaufnahme.png | Ja | kein Mangel gefunden |
| 30 | REF_UI_300_Level_Up_Zeremonie_Figur.png | Ja | kein Mangel gefunden |
| 31 | REF_BOSS_301_Gegner_Grossansicht_Satz_1.png | Ja | kein Mangel gefunden |
| 32 | REF_BOSS_302_Gegner_Grossansicht_Satz_2.png | Ja | kein Mangel gefunden |
| 33 | REF_VFX_303_Gegner_Tod_je_Typ.png | Ja | kein Mangel gefunden |
| 34 | REF_VFX_304_Telegraph_Muster_Farbenblind.png | Ja | kein Mangel gefunden |
| 35 | REF_UI_305_Gegnerleiste_Typfarben_Elite.png | teilweise | Der Schild-Zustand ist ein grosses Schildsymbol am Ende statt eines duennen Messing-Ueberzugs ueber der Leiste. |
| 36 | REF_VFX_306_Boss_Phasenwechsel_Storyboard.png | Ja | kein Mangel gefunden |
| 37 | REF_UI_307_Dossier_Karte_Gegner_Entdeckt_Unbekannt.png | Ja | kein Mangel gefunden |
| 38 | REF_VFX_308_Status_Marker_ueber_Gegnern.png | teilweise | Die Marke Flucht (laufende Beine) sieht wie ein Roboterarm aus und ist bei 48 Pixeln nicht lesbar. |
| 39 | REF_ART_309_Gegner_Formationen_Draufsicht.png | Ja | kein Mangel gefunden |
| 40 | REF_ITEM_310_Gegnerbeute_Raster.png | Ja | kein Mangel gefunden |
| 41 | REF_UI_311_Tutorial_Zeiger_und_Tippringe.png | teilweise | Weisse Cartoon-Handschuhe im klassischen Zeichentrick-Stil (vier Finger, drei Linien); keine Figur und kein Logo, Anklang an Zeichentrick-Handschuhe moeglich; im Prompt eigene Hand verlangen (orangefarbener Arbeitshandschuh mit Messing-Nieten) [Agent meldete Mickey Mouse, von mir nicht bestaetigt]. |
| 42 | REF_UI_312_Ladehinweis_Bilder.png | Ja | kein Mangel gefunden |
| 43 | REF_ART_313_Himmel_je_Insel.png | Ja | kein Mangel gefunden |

Die Auftraege fuer Bild 1 bis 270 stehen in `docs/ui-neubau/GEMINI/MUSTERSPIEL_ETAPPE_*.md` ohne eigene Nummer je Bild; eine 1:1-Tabelle waere geraten. Fuer sie gilt die Bewertung in der Katalogtabelle. Die 9 Fix-Auftraege in `gemini_auftraege/nachbesserung/` sind noch nicht gelaufen (kein Bild mit Endung `_v2` im Ordner).

## A5: Fehlerart zu Gegenregel

| Fehlerart | Regel im Prompt |
|---|---|
| Text oder Zahlen im Bild | Satz `No text, no letters, no numbers, no labels, no watermarks anywhere in the image; leave name plates and banners empty.` ans Ende; keine Anfuehrungszeichen mit Worten im Prompt; UI-Bilder mit leeren Feldern verlangen, Beschriftung kommt im Spiel als echter Text |
| Ansichten oder Teile unstimmig | Feste Teileliste vor die Ansichten: `The creature has exactly: N legs, N arms, N eyes, ...`; Satz `All views show the exact same body, only rotated`; eine Ansicht je Zeile mit Namen der Ansicht in Worten (front, side, back, top) |
| Figur oder Stufe uneinheitlich | Hauptfigur einmal in zwei Saetzen festlegen und in jedem Bild wiederholen; fuer Stufen: `same body and proportions, only the equipment changes`; Referenzbild anhaengen |
| abgeschnitten, verdeckt, Layout | Randabstand: `leave a 5 percent empty margin on all sides`; Plaketten und Symbole nie in Ecken ueber Kacheln verlangen; Zahl der Felder und Raster in Spalten mal Reihen nennen |
| Sprache oder Namen falsch | Bildnamen nicht im Prompt verlangen; Namen nur nach `BossConfig` und `EnemyConfig` schreiben |
| fremde Figur | `original design, not resembling any existing character, mascot or logo`; keine Namen von Figuren oder Spielen im Prompt; bei Handschuhen und Baeumen eigene Merkmale nennen |
| falsches Seitenverhaeltnis | Seitenverhaeltnis und Aufloesung immer als erste Zeile; die gemessenen Masse stehen in `katalog_teil/maesse_alle.md` (223 von 313 Bildern sind 16:9, 60 sind 727:336) |
| Hintergrund nicht neutral | Hintergrundfarbe als Hex nennen (`flat light grey #C9CED3 background, no scenery`) bei Modellboegen |
