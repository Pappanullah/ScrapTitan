# SCRAP TITAN, Musterspiel: Gemini-Prompt-Pakete, Etappe 7 (231 bis 270)

> **EINFACHSTER WEG:** Du musst die Prompts hier NICHT von Hand zusammensetzen. Doppelklicke `tools\gemini_textdateien.bat`. Dann liegen im Ordner `zum_kopieren` fertige Textdateien (mit Anker und Negativliste). Lies `ANLEITUNG_IDIOTENSICHER.md` und `00_START_HIER.txt`.

Thema: alle Fenster und Systemseiten. Alle Bilder: Handy quer 19.5:9 als Hauptformat. Bunt, spielzeughaft, Messing-Rahmen, Navy-Fenster, gemalte Symbole, Knoepfe mindestens 48 px, keine Kauf-Bestaetigung, kein Glücksrad, kein Robux. Anker und N1 stehen in `MUSTERSPIEL_ETAPPE_01.md`.

Fensteraufbau (fuer alle gleich): dicker Messingrahmen mit Nieten, Navy-Koerper, farbige Titelleiste mit gemaltem Symbol links und rundem roten Schliessen-Knopf rechts oben. Titelleisten-Farben: Amber (Shop, Spezial), Cyan (Optionen, Freunde, Drohnen), Gruen (Aufgaben, Teamziel), Violett (Talente, Dev), Magenta (Sammlung, Style), Gold (Rangliste, Erfolge).

---

## 231 Shop: Reiter Werkzeuge
- **Datei:** `REF_UI_231_Shop_Werkzeuge_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a amber title bar reading "SHOP" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: a row of five tabs under the title ("Tools" active, "Boosts", "Pets", "Style", "Specials"), below a 3 by 2 grid of product cards: each card a navy rounded rectangle with a painted tool picture, the name ("Cutter", "Laser", "Saw", "Hammer", "Grabber", "Drone"), a level line "Level 3" and a green price button "$2,500" (at least 150 by 56 pixels); one card is flat dark and not affordable (no padlock), one shows "MAX" in gold; the money counter "$4,980" in the top left corner of the window. All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** purchase confirmation dialog, slot machine.
- **Varianten:** DE-Texte: "SHOP", "Werkzeuge", "Boosts", "Begleiter", "Style", "Spezial"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 232 Shop: Reiter Boosts
- **Datei:** `REF_UI_232_Shop_Boosts_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a amber title bar reading "SHOP" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: the same tabs with "Boosts" active, a vertical list of four boost rows each with a painted potion icon, a name ("Speed x2", "Coins x2", "Magnet", "Power"), a duration line "10 min", and a green price button; at the bottom a thin strip "Active: Coins x2 - 03:40" with a small timer bar. All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** robux symbols, real money prices.
- **Varianten:** DE-Texte: "Tempo x2", "Muenzen x2", "Magnet", "Kraft", "10 Min", "Aktiv"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 233 Shop: Reiter Begleiter und Eier
- **Datei:** `REF_UI_233_Shop_Eier_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a amber title bar reading "SHOP" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: tab "Pets" active, five egg cards in a row with rarity frame shapes (plain round, studded, gear-toothed, crown-topped, sparkle), each with a painted egg, a name ("Basic Egg", "Blue Egg", "Gear Egg", "Golden Egg", "Rainbow Egg"), a small chance line "Common 70%" style odds list under the selected egg, and a price button; a small info line "Odds are shown for every egg". All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** slot machine, lottery wheel, hidden odds.
- **Varianten:** DE-Texte: "Einfaches Ei", "Blaues Ei", "Zahnrad-Ei", "Goldenes Ei", "Regenbogen-Ei", "Chancen werden bei jedem Ei gezeigt"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 234 Shop: Reiter Style
- **Datei:** `REF_UI_234_Shop_Style_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a amber title bar reading "SHOP" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: tab "Style" active, a left list of categories ("Hats", "Colors", "Trails", "Name tags") and a grid of eight cosmetic cards on the right with painted items (cap, crown, rainbow trail, star name tag), each with a rarity frame and a price button or "Owned" tag; a small preview figure at the far right wearing the selected item. All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** real money, robux.
- **Varianten:** DE-Texte: "Huete", "Farben", "Spuren", "Namensschilder", "Gekauft"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 235 Shop: Platzhalter fuer Spezial-Karten
- **Datei:** `REF_UI_235_Shop_Spezial_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a amber title bar reading "SHOP" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: tab "Specials" active, three large placeholder cards with a painted golden ribbon "Coming soon" over each, grayed-out preview pictures (a pass, a pack, a pet), and a short line "More special items are on the way". No prices, no buttons that buy anything. All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** prices, robux, buy buttons.
- **Varianten:** DE-Texte: "Bald verfuegbar", "Mehr Spezial-Sachen sind unterwegs"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 236 Aufgaben: taeglich
- **Datei:** `REF_UI_236_Aufgaben_Taeglich_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a green title bar reading "QUESTS" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: tabs "Daily" (active) and "Weekly"; a list of four quest rows each with a painted icon (titan, coin bag, gear, chest), a short text ("Cut 5 titans", "Sell 2,000 scrap", "Collect 20 gears", "Open a chest"), a progress bar ("3 / 5") and a reward chip with a painted coin and number; one finished row has a green "CLAIM" button, one is already claimed with a painted check-free tick (a painted stamp shape); a timer chip "Resets in 06:12:00". All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** check mark glyph, slot machine.
- **Varianten:** DE-Texte: "AUFGABEN", "Taeglich", "Woechentlich", "Zerlege 5 Titanen", "Verkaufe 2.000 Schrott", "ABHOLEN"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 237 Aufgaben: woechentlich
- **Datei:** `REF_UI_237_Aufgaben_Woechentlich_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a green title bar reading "QUESTS" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: tab "Weekly" active, three big quest cards each with a painted boss head, a goal line ("Defeat the Rust Kraken", "Reach Level 20", "Sell 50,000 scrap"), a long progress bar, a reward chest picture (tier 2 to 4) and a day counter "4 days left". All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** pressure timers in red caps.
- **Varianten:** DE-Texte: "Besiege die Rost-Krake", "Erreiche Level 20", "noch 4 Tage"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 238 Talente-Baum
- **Datei:** `REF_UI_238_Talente_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a violet title bar reading "SKILLS" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: a skill tree: three branches (cut, carry, speed) of round skill nodes connected by golden lines, painted icons inside nodes, bought nodes bright with a gold rim, available nodes pulsing cyan, locked nodes dim with a small painted padlock; a header strip "Skill points: 4"; the selected node 'Faster Cut' shown with a short text and a green button "LEARN" at the bottom; a back button and a small reset button. All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** long paragraph text.
- **Varianten:** DE-Texte: "TALENTE", "Talentpunkte: 4", "Schnellerer Schnitt", "LERNEN", "Zuruecksetzen"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 239 Talent-Detail und Reset
- **Datei:** `REF_UI_239_Talente_Detail_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a violet title bar reading "SKILLS" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: a focused detail card for one skill node 'Strong Back' with a large painted icon, three level pips, a text "Carry +4 kg per level", cost "2 points", a green "LEARN" button and a small outlined "RESET ALL" button; next to it a mini tree overview highlighting the node. All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** real money reset prices.
- **Varianten:** DE-Texte: "Starker Ruecken", "Tragkraft +4 kg pro Stufe", "2 Punkte", "ALLES ZURUECKSETZEN"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 240 Optionen: Ton
- **Datei:** `REF_UI_240_Optionen_Ton_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a cyan title bar reading "SETTINGS" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: tabs "Audio" (active), "Graphics", "Controls", "Language"; rows with painted switches and sliders: "Music" slider at 60 percent, "Sound effects" slider at 80 percent, "Mute all" switch off, "Voice-free hints" switch on; each row at least 56 pixels high with large thumb handles. All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** tiny sliders.
- **Varianten:** DE-Texte: "OPTIONEN", "Ton", "Grafik", "Steuerung", "Sprache", "Musik", "Effekte", "Alles stumm"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 241 Optionen: Grafik und Barrierefreiheit
- **Datei:** `REF_UI_241_Optionen_Grafik_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a cyan title bar reading "SETTINGS" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: tab "Graphics" active; rows: "Low effects" switch, "Reduce motion" switch, "Disable camera shake" switch, "Hide damage numbers" switch, "Big text" switch, "Color-blind patterns" switch; at the right a small live preview box showing a boss warning ring with stripes; a note line "Changes apply at once". All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** dense text.
- **Varianten:** DE-Texte: "Weniger Effekte", "Bewegung reduzieren", "Kamerawackeln aus", "Schadenszahlen ausblenden", "Grosse Schrift", "Farbenblind-Muster"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 242 Optionen: Sprache und Konto
- **Datei:** `REF_UI_242_Optionen_Sprache_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a cyan title bar reading "SETTINGS" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: tab "Language" active with two large cards "English" and "Deutsch" each with a painted flag-free globe icon and a radio dot; below a "Save status" row with a painted cloud icon and "Saved just now"; a small "Report a problem" button and a "Parental info" button; version text "Version 1.0". All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** real flags of countries.
- **Varianten:** DE-Texte: "Sprache", "English", "Deutsch", "Gespeichert vor kurzem", "Problem melden", "Eltern-Info"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 243 Tagesgeschenk: sieben Truhen
- **Datei:** `REF_UI_243_Tagesgeschenk_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a amber title bar reading "DAILY GIFT" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: seven chest cards in a row (day 1 to 7) with chest tiers 1, 1, 2, 2, 3, 4, 5 (closed), day 1 to 2 shown open with a painted stamp "Taken", day 3 glowing with a green "CLAIM" button, days 4 to 7 dim; under each card a reward line ("$500", "1 egg", "Boost"); a timer chip "Next gift in 02:14:00" and a streak banner "3 day streak". All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** slot machine, pressure.
- **Varianten:** DE-Texte: "TAGESGESCHENK", "Tag 1", "Abgeholt", "ABHOLEN", "Naechstes Geschenk in 02:14:00", "3 Tage in Folge"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 244 Tagesgeschenk: Streak und Belohnung
- **Datei:** `REF_UI_244_Tagesgeschenk_Streak_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a amber title bar reading "DAILY GIFT" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: the moment after claiming day 7: a big golden chest bursting open, a reward card with a rainbow frame (crown top and sparkle) holding a painted rare pet egg, a streak banner "7 day streak!" with a gear crown, and a small gentle line "Come back tomorrow, no pressure"; a green "OK" button. All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** fear of missing out, countdown pressure.
- **Varianten:** DE-Texte: "7 Tage in Folge!", "Komm morgen wieder, ganz ohne Druck"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 245 Sammlung: Kerne
- **Datei:** `REF_UI_245_Sammlung_Kerne_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a magenta title bar reading "COLLECTION" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: tab "Cores" active, a grid of core slots (6 by 3) with glowing orbs in different frame shapes, some dark silhouettes, a top counter "12 / 40" and a detail card for a selected violet core with a text "Sells for $900" and a button "SELL". All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** sell confirmation dialog.
- **Varianten:** DE-Texte: "SAMMLUNG", "Kerne", "Verkauft fuer $900", "VERKAUFEN"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 246 Sammlung: Farben
- **Datei:** `REF_UI_246_Sammlung_Farben_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a magenta title bar reading "COLLECTION" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: tab "Colors" active, a 6 by 3 grid of paint swatches, owned ones bright with a name, missing ones dark with a painted padlock; a preview figure at the right wearing the selected color; counter "9 / 18"; a green button "APPLY". All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** real brand colors.
- **Varianten:** DE-Texte: "Farben", "ANWENDEN"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 247 Style-Fenster
- **Datei:** `REF_UI_247_Style_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a magenta title bar reading "STYLE" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: a preview figure large at the left in a slow turn, three category tabs at the top right ("Hat", "Color", "Trail"), a grid of cosmetics at the right (6 cards), a selected one with a gold frame and a green "EQUIP" button, a small row of color dots under the figure, and a "Reset" button. All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** real brands.
- **Varianten:** DE-Texte: "STIL", "Hut", "Farbe", "Spur", "AUSRUESTEN"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 248 Drohnen-Fenster
- **Datei:** `REF_UI_248_Drohnen_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a cyan title bar reading "DRONES" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: a hangar view: three drone slots in a row (one active with a painted drone, two empty with a plus-free dashed frame), each drone card with a name "Scout", "Carrier", "Cutter", level, a task line ("Collects scrap") and a green button "LAUNCH"; a stat line "Drones carry 20 kg"; a small upgrade button "UPGRADE". All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** weapons, military drones.
- **Varianten:** DE-Texte: "DROHNEN", "Spaeher", "Traeger", "Schneider", "STARTEN", "AUFWERTEN"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 249 Rangliste
- **Datei:** `REF_UI_249_Rangliste_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a gold title bar reading "LEADERBOARD" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: tabs "Friends" (active) and "Global"; a list of ten rows each with rank number in a painted medal shape (1 gold crown frame, 2 silver studded frame, 3 bronze gear frame, others plain), a round player head, a name, and a score "15.3K"; the player's own row highlighted at the bottom "You - #12 - 4.9K"; a small refresh button. All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** real usernames, real faces.
- **Varianten:** DE-Texte: "RANGLISTE", "Freunde", "Global", "Du - Platz 12 - 4,9K"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 250 Rang-Abzeichen-Atlas
- **Datei:** `REF_UI_250_Rang_Abzeichen_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a gold title bar reading "RANKS" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: a sheet of ten rank badges in two rows labeled Rank 1 to Rank 10: scrap pin, tin star, copper gear, brass wing, silver cog, gold crest, ruby shield, crystal crown, rainbow emblem, titan champion. Frames by tier (round, studded, gear-toothed, crown-topped), shown on dark navy, with a small ranks legend "Next rank at 5,000 points". All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** rarity only by color.
- **Varianten:** DE-Texte: "Rang 1" bis "Rang 10", "Naechster Rang bei 5.000 Punkten"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 251 Freunde
- **Datei:** `REF_UI_251_Freunde_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a cyan title bar reading "FRIENDS" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: a list of five friend rows with round heads, a name, a status ("In game", "Boss fight", "Offline"), and two small buttons "JOIN" and "GIFT" (no money gifts, only a hello wave); a top counter "3 online"; a button "INVITE". All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** real usernames, real faces.
- **Varianten:** DE-Texte: "FREUNDE", "Im Spiel", "Im Boss-Kampf", "BEITRETEN", "EINLADEN"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 252 Team-Ziel-Fenster
- **Datei:** `REF_UI_252_Teamziel_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a green title bar reading "TEAM GOAL" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: a large progress bar "21 / 30 parts" with a gold fill, a list of six contributing players with round heads and numbers, a reward preview chest and text "Gold mine +$250 for everyone", a green button "CONTRIBUTE" and a timer "Ends in 12:40". All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** pressure.
- **Varianten:** DE-Texte: "TEAMZIEL", "21 / 30 Teile", "Goldmine +$250 fuer alle", "BEITRAGEN"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 253 Handel
- **Datei:** `REF_UI_253_Handel_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a cyan title bar reading "TRADE" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: two columns: "Your offer" with four item slots and "Their offer" with four slots, between them a painted exchange arrow shape; each slot in a rarity frame; below a status line "Waiting for friend" and two buttons "READY" (green) and "CANCEL" (red); a small note "Trades are free". All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** real money.
- **Varianten:** DE-Texte: "HANDEL", "Dein Angebot", "Sein Angebot", "BEREIT", "ABBRECHEN", "Handel ist gratis"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 254 Entwickler-Konsole
- **Datei:** `REF_UI_254_Dev_Konsole_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a violet title bar reading "DEV" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: a compact dev console window: a left column of command buttons ("Money", "Titans", "Boss", "Smoke", "Save", "Restore"), a center area with a text output list in a clean mono-style font, and a right column with number fields and a small toggle "Test storage"; small clear notice "Not visible in the live game". All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** hacker green terminal look.
- **Varianten:** DE-Texte: "ENTWICKLER", "Geld", "Titanen", "Boss", "Rauchtest", "Sichern", "Zurueck"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 255 Mehr-Menue
- **Datei:** `REF_UI_255_Mehr_Menue_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a cyan title bar reading "MORE" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: a menu panel opened from the MORE button with a 3 by 3 grid of large painted tiles: Quests, Skills, Daily gift, Collection, Style, Drones, Leaderboard, Friends, Settings; each tile at least 100 by 90 pixels with a small red dot on tiles with news. All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** tiny icons.
- **Varianten:** DE-Texte: "MEHR", "Aufgaben", "Talente", "Geschenk", "Sammlung", "Stil", "Drohnen", "Rangliste", "Freunde", "Optionen"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 256 Mengen-Eingabe
- **Datei:** `REF_UI_256_Mengen_Eingabe_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a amber title bar reading "AMOUNT" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: a small modal with a painted item at the top ("Gears"), a quantity row with minus and plus round buttons (at least 56 pixels) and a number "12" in a big field, quick buttons "x1", "x10", "Max", and a green "OK" plus a gray "Back" button; a small line "You have 87". All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** purchase confirmation with price.
- **Varianten:** DE-Texte: "MENGE", "Max", "Du hast 87", "ZURUECK"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 257 Pop-up: Info und Hinweis
- **Datei:** `REF_UI_257_Popup_Info_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a cyan title bar reading "INFO" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: two small pop-ups side by side: left a hint card with a painted lightbulb and text "Hold CUT to keep cutting" with a green "GOT IT" button; right a friendly warning card "Bag is full - sell at the dock" with an amber "SHOW ME" button; both at least 400 pixels wide. All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** exclamation glyph, fear tactics.
- **Varianten:** DE-Texte: "Halte SCHNEIDEN gedrueckt", "VERSTANDEN", "Rucksack voll - verkaufe am Dock", "ZEIG MIR"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 258 Toast-Serie
- **Datei:** `REF_UI_258_Toasts_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a amber title bar reading "TOASTS" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: a stack of five toast notifications on the right side over the game scene, each a rounded navy bar with a brass rim and a painted icon: "Quest done", "New pet", "Level 8", "Gift ready", "Boss in 2:00"; a gentle slide-in arrow shape and a small timer line under each; each at least 280 by 56 pixels. All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** emoji, notification spam.
- **Varianten:** DE-Texte: "Aufgabe geschafft", "Neues Haustier", "Stufe 8", "Geschenk bereit", "Boss in 2:00"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 259 Ansagen-Serie
- **Datei:** `REF_UI_259_Ansagen_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a amber title bar reading "BANNERS" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: five announcement plates in a vertical list on a sunny scene, each two-line, centered, large readable text: "A tin sprinter! Catch it in the arena!", "Titan incoming!", "Team goal reached!", "Boss defeated!", "New zone unlocked: Harbor"; each plate with a different painted icon at the left (robot, siren, gear, crown, map). All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** tiny text.
- **Varianten:** DE-Texte: "Ein Blechflitzer! Fang ihn in der Arena!", "Titan im Anflug!", "Teamziel erreicht!", "Boss besiegt!"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 260 Level-Up-Belohnung
- **Datei:** `REF_UI_260_LevelUp_Belohnung_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a gold title bar reading "LEVEL UP" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: a reward card centered after level 8: a big painted badge with the number 8, a list of unlocks with painted icons ("Skill point +1", "Chest tier 2", "Zone: Harbor"), a green "AWESOME" button; confetti, stars. All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** slot machine.
- **Varianten:** DE-Texte: "STUFE 8", "Talentpunkt +1", "Truhe Stufe 2", "Gebiet: Hafen", "SUPER"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 261 Statistik-Seite
- **Datei:** `REF_UI_261_Statistik_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a cyan title bar reading "STATS" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: a stats page with a left list of eight stats ("Titans cut", "Bosses beaten", "Scrap sold", "Gears found", "Time played", "Best day", "Pets", "Rank") with painted icons and numbers ("482", "3", "1.2M"), and a right part with a simple cartoon bar chart for the last 7 days; a small "Share" button. All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** real analytics charts.
- **Varianten:** DE-Texte: "STATISTIK", "Titanen zerlegt", "Bosse besiegt", "Schrott verkauft", "Spielzeit", "Teilen"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 262 Erfolge
- **Datei:** `REF_UI_262_Erfolge_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a gold title bar reading "ACHIEVEMENTS" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: a 4 by 3 grid of achievement medals with painted icons (first cut, first boss, 100 titans, full bag, first pet, rich), unlocked ones bright with a gold rim, locked ones dim with a painted padlock; counter "8 / 40"; a detail card at the right with the text "First Boss" and "Defeat any boss". All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** trophy emoji.
- **Varianten:** DE-Texte: "ERFOLGE", "Erster Schnitt", "Erster Boss", "100 Titanen", "Besiege einen Boss"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 263 Titel und Namensschilder
- **Datei:** `REF_UI_263_Titel_Namensschilder_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a magenta title bar reading "NAME TAGS" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: a preview of a name tag above a hero with the name "Alex" and a title "Titan Cutter", and below a grid of six name tag styles (plain, brass, gold crown, gear, neon, rainbow), titles list ("Rookie", "Titan Cutter", "Boss Slayer", "Gear Master"), a green "EQUIP" button; no real usernames. All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** offensive names.
- **Varianten:** DE-Texte: "NAMENSSCHILDER", "Neuling", "Titan-Schneider", "Boss-Bezwinger", "Zahnrad-Meister"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 264 Spielstand und Speichern
- **Datei:** `REF_UI_264_Spielstand_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a cyan title bar reading "SAVE" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: a data page: a painted cloud icon with a status "Saved 2 minutes ago", a profile card with a hero head, level 8, play time "12h 30m", a green "SAVE NOW" button, and a small note "Your progress is saved automatically"; a corner toast "Saved" with a painted cloud. All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** delete data buttons.
- **Varianten:** DE-Texte: "SPIELSTAND", "Gespeichert vor 2 Minuten", "JETZT SPEICHERN", "Dein Fortschritt wird automatisch gespeichert"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 265 Verbindungsverlust
- **Datei:** `REF_UI_265_Verbindung_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a amber title bar reading "CONNECTION" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: a friendly full-screen overlay card over a dimmed game scene: a painted sad-but-cute robot with a loose cable, title "Connection lost", text "We are trying again" with a spinning gear, a progress bar and a green "RETRY" and gray "LEAVE" button; a small line "Your progress is safe". All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** scary error codes.
- **Varianten:** DE-Texte: "Verbindung verloren", "Wir versuchen es noch einmal", "NOCH MAL", "VERLASSEN", "Dein Fortschritt ist sicher"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 266 Wartungsbildschirm
- **Datei:** `REF_UI_266_Wartung_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a amber title bar reading "MAINTENANCE" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: a full-screen cheerful maintenance screen: a robot mechanic with a wrench on the start island, a banner "Back soon" and text "We are polishing the gears", a countdown chip "About 20 min", a small progress bar, a button "OK". All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** error code.
- **Varianten:** DE-Texte: "Gleich wieder da", "Wir polieren die Zahnraeder", "Etwa 20 Minuten"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 267 Extremfaelle: riesige Zahlen und lange Texte
- **Datei:** `REF_UI_267_Extremfaelle_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a violet title bar reading "STRESS TEST" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: three side-by-side strips inside one window showing the same money panel and a shop row in extreme cases: "$0", "$999,999", "$1.2B" and "$4.9T" in the money field with the numbers always fitting; a shop row with a very long item name "Extra Long Titan Cutter Mark Seventeen Deluxe" shortened with three dots, and a long German cost text "5 Zahnraeder, 3 Wuestenstahl, 2 Boss-Splitter" wrapped in two lines neatly; labels under the strips "Zero", "Large", "Huge", "Long text". All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** text overflowing outside the buttons.
- **Varianten:** DE-Texte: "Null", "Gross", "Riesig", "Langer Text"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 268 Update-Ankuendigung
- **Datei:** `REF_UI_268_Update_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170, a blurred sunny toy-island scene in the background. A large rounded window with a thick brass frame with rivets and a navy body, a gold title bar reading "UPDATE" with a painted icon at the left and a large red round close button with a painted white cross at the top right. Inside the window: a news card with a big banner picture of a new zone, a title "Update 1.1: Harbor Festival", three bullet-free lines with painted icons ("New boss", "New pets", "Event reward"), a date chip and a green "PLAY" button; a small "Later" button. All buttons and tap areas at least 48 pixels, readable bold rounded text (at least 14 pixels real size), generous spacing, nothing overlapping, painted icons only (no emoji, no glyph characters). Thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** real dates.
- **Varianten:** DE-Texte: "Update 1.1: Hafenfest", "Neuer Boss", "Neue Haustiere", "Event-Belohnung", "SPIELEN", "Spaeter"; Klein-Handy 667x375, Tablet, Ultrawide; Zustaende leer, voll, gesperrt, Fehler.
- **Oft falsch:** Knoepfe zu klein, Text unsauber. **Nachbessern:** "Make all buttons larger, keep text short and exactly as written, remove any extra decoration."

## 269 Fenster-Geraetevergleich (Shop)
- **Datei:** `REF_UI_269_Shop_Geraete_EN.png`
- **Prompt:**
```
Four-panel device comparison, 16:9, 3840x2160, the same Shop window (tab Tools, six product cards, amber title bar "SHOP", red close button, brass frame) shown on four screens with small amber tags: "Small phone 667x375" (tight, two columns, large buttons), "Phone 19.5:9" (three columns), "Tablet 4:3" (three columns with more spacing), "Ultrawide 32:9" (the window stays centered and keeps its size, empty scene on the sides). Same colors and lighting from the upper left, painted icons only, thick navy outlines, saturated, toy-like Roblox kids game art, text perfectly spelled.
```
- **Zusatz-Negativ:** stretched windows.
- **Varianten:** DE.
- **Oft falsch:** Fenster wird auf Ultrawide riesig. **Nachbessern:** "Keep the window the same size on ultrawide; only the background widens."

## 270 Kontaktbogen Etappe 7
- **Datei:** `REF_UI_270_Kontaktbogen_Fenster.png`
- **Prompt:**
```
Contact sheet, 16:9, 3840x2160, a 8 by 5 grid of small window thumbnails (shop tabs, quests, skills, settings, daily gift, collection, style, drones, leaderboard, rank badges, friends, team goal, trade, dev console, more menu, amount dialog, pop-ups, toasts, banners, level-up card, stats, achievements, name tags, save page, connection lost, maintenance, update news) in the same toy-like style with brass frames, navy bodies and colored title bars, thick navy outlines, upper-left light, saturated, tiny bold labels in plain English.
```
- **Zusatz-Negativ:** different window styles.
- **Varianten:** -
- **Oft falsch:** Anzahl der Felder. **Nachbessern:** "Draw forty thumbnails in an 8 by 5 grid."

---

# Fertig in Etappe 7
Nummern **231 bis 270** (40 Pakete): Shop in fuenf Reitern, Aufgaben, Talente, Optionen, Tagesgeschenk, Sammlung, Style, Drohnen, Rangliste, Rang-Abzeichen, Freunde, Team-Ziel, Handel, Dev-Konsole, Mehr-Menue, Mengen-Eingabe, Pop-ups, Toasts, Ansagen, Level-Up-Karte, Statistik, Erfolge, Namensschilder, Spielstand, Verbindung, Wartung, Update, Geraetevergleich, Kontaktbogen.

# Selbstkritik zur Etappe
- **Am schwaechsten:** Die Fenster-Prompts folgen einer gemeinsamen Vorlage und unterscheiden sich im Inhalt. Gemini hat bei den bisherigen Fensterbildern gut gearbeitet (Werkstatt, Karte, HUD sind brauchbar), Aufgaben-Listen mit viel Text sind riskant.
- **Es fehlt noch (Etappe 8 und 9):** Knopf-Atlas, Rahmen, Leisten, Symbol-Sets, Leere- und Fehlerzustaende, Wirtschaft, Barrierefreiheit, Mehrspieler, Erstnutzer-Fuehrung und die Zusatz-Ideen.
- **Widerspruchsrisiko:** Rangliste, Rang-Abzeichen, Handel, Statistik, Erfolge und Namensschilder gibt es im Spiel teils noch nicht. Sie sind hier Ziel-Bilder. Beim Nachbau entscheide ich je Fenster, ob es gebaut wird.
