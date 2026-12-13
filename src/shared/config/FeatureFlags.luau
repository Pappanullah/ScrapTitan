--!strict
-- O76 (Abschnitt 6.9): Systeme, die die Kernschleife stoeren, sind abgeschaltet.
-- Nichts wird geloescht, gespeicherte Daten bleiben unberuehrt. true = wieder an.

local FeatureFlags = {
	FLASH_DEAL = false,
	SERVER_BOUNTY = false,
	RAID_CARD = false,
	TITAN_MUTATORS = false,
	ACID_RISE = false,
	CORE_ALARM = false,
	GADGETS = false,
	WORLD_EVENTS = false,
	CRATES = false,
	AUCTION = false,
	TRADE = false,
	SEASON_PASS = false,
	SABOTAGE = false,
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
	OVERLOAD_PHASE = false,
}

return table.freeze(FeatureFlags)
