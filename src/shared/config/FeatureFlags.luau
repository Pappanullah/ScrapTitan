--!strict
-- O76 (Abschnitt 6.9): Systeme, die die Kernschleife stoeren, sind abgeschaltet.
-- Nichts wird geloescht, gespeicherte Daten bleiben unberuehrt. true = wieder an.

local FeatureFlags = {
	SERVER_BOUNTY = false,
	TITAN_MUTATORS = false,
	ACID_RISE = false,
	GADGETS = false,
	WORLD_EVENTS = false,
	TRADE = false,
	SEASON_PASS = false,
	DOCK_DEFENSE = false,
	-- neues, aufgeraeumtes Start-HUD; false = altes HUD
	NEW_HUD = true,
	-- O76 P3: runde Insel statt der alten Grube
	NEW_ISLAND = true,
	-- neuer MK-Titan aus eigenen Meshes; false = altes Aussehen
	NEW_TITAN = true,
	-- O76 Paket C: neues Schneide-Gefuehl (ein Effekt statt fuenf, neues Werkzeug)
	NEW_CUT = true,
	-- Paket 4: Schwachpunkte, Server-Hitze, Kombo, Krit, Beuteflug; false = wie vorher
	CUT_V2 = true,
	SCRAP_OUTFIT = true,
	NEW_UI_KIT = true,
	-- Handy immer quer: HUD und Fenster sind fuer Querformat gebaut; false = drehen erlaubt
	LOCK_LANDSCAPE = true,
	-- Phase E: Knoepfe, Rahmen, Karten, Balken und Symbole aus Bildern (UiKit). false = die gezeichneten wie bisher.
	-- Fehlt ein Bild, laeuft die gezeichnete Version weiter und die Konsole warnt einmal.
	UI_BILDER = true,
	-- Spielzeug-Stil (dicke Navy-Kontur, Verlauf, Glanz, nativ gezeichnet); false = Studs-Bild-Stil wie vorher
	TOY_UI = true,
	-- Etappe C: Gegner aus Blender-Modellen (ReplicatedStorage.Assets.BB_<Id>); false = alte Klotz-Form
	ENEMY_MODELS = true,
	-- Gegner-Animationen aus den Modell-Clips (config/EnemyClips): Motor6D-Kette am Server, Abspielen am Client. Aus bei Auslieferung, bis die Handy-Kosten gemessen sind.
	ENEMY_ANIMATIONS = false,
}

return table.freeze(FeatureFlags)
