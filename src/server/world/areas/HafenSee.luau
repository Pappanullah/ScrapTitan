--!strict
-- O77 Schrotthafen: Schiffe, Bojen, Ruderboote, Moewen und Rauch.

local Scenery = require(script.Parent.Parent:WaitForChild("SceneryKit"))
local H = require(script.Parent:WaitForChild("HafenKit"))
local Kenney = require(script.Parent.Parent:WaitForChild("KenneyProps"))

local HafenSee = {}

local WATER_Y = -3 -- Wasserspiegel relativ zum Deck
-- Schiffsmodelle liegen mit der Laengsachse auf Z, die Liegeplaetze auf X
local ALONG = CFrame.Angles(0, math.pi / 2, 0)

-- Liegeplatz im Becken; lokales X laeuft parallel zur Kaikante
local function _berth(degrees: number, radius: number): CFrame
	local angle = math.rad(degrees)
	local at = H.at(math.cos(angle) * radius, WATER_Y, math.sin(angle) * radius)
	return CFrame.lookAt(at, Vector3.new(H.CENTER.X, at.Y, H.CENTER.Z))
end

local function _smoke(ship: Instance, at: Vector3): ()
	for i = 0, 2 do
		local puff = H.ball(ship, "Smoke", 3 + i * 0.4, at, H.WHITE)
		puff.Transparency = 0.25
		puff.CastShadow = false
		puff:SetAttribute("SchwebtGewollt", true)
		Scenery.ride(puff, Vector3.new(4, 16, 0), 6, i / 3)
	end
end

local function _hull(ship: Instance, cf: CFrame, length: number, width: number, color: Color3): ()
	local build = H.builder(ship, cf)
	build("Keel", Vector3.new(length - 6, 2, width - 3), CFrame.new(0, -0.4, 0), H.NAVY, false)
	build("Hull", Vector3.new(length, 5, width), CFrame.new(0, 3, 0), color, false)
	local stripe = Vector3.new(length + 0.4, 1, width + 0.4)
	build("Stripe", stripe, CFrame.new(0, 2.2, 0), H.WHITE, false)
	local deck = Vector3.new(length - 1, 0.5, width - 1)
	build("Deck", deck, CFrame.new(0, 5.8, 0), H.WOOD, false)
	for _, side in { -1, 1 } do
		local rim = CFrame.new(0, 6.2, side * (width / 2 - 0.3))
		build("Bulwark", Vector3.new(length, 1.4, 0.6), rim, color, false)
		for x = -length / 2 + 6, length / 2 - 6, 8 do
			local a = (cf * CFrame.new(x, 4.2, side * (width / 2 - 0.2))).Position
			local b = (cf * CFrame.new(x, 4.2, side * (width / 2 + 0.3))).Position
			H.tube(ship, "Porthole", a, b, 1.4, H.GLASS, false)
		end
	end
	-- spitzer Bug und rundes Heck
	local tip = width * 0.7
	local bow = CFrame.new(length / 2, 3, 0) * CFrame.Angles(0, math.pi / 4, 0)
	build("Bow", Vector3.new(tip, 4.9, tip), bow, color, false)
	local stern = (cf * CFrame.new(-length / 2, 0.55, 0)).Position
	H.post(ship, "Stern", stern, 4.9, width - 0.4, color, false)
end

local function _freighter(folder: Instance): ()
	local cf = _berth(270, 167)
	local ship = H.model(folder, "Frachter", cf)
	local base = cf * CFrame.new(0, -1, 0) * ALONG
	if Kenney.place(ship, "watercraft_ship_cargo_a", base, { length = 58 }) then
		_smoke(ship, (cf * CFrame.new(-20, 24, 0)).Position)
		Scenery.bob(ship, 0.5, 7)
		return
	end
	_hull(ship, cf, 48, 17, H.RED)
	local build = H.builder(ship, cf)
	build("Bridge", Vector3.new(10, 9, 12), CFrame.new(-16, 10.5, 0), H.WHITE, false)
	build("BridgeGlass", Vector3.new(10.4, 2, 10), CFrame.new(-16, 12.8, 0), H.GLASS, false)
	build("BridgeRoof", Vector3.new(12, 1, 14), CFrame.new(-16, 15.5, 0), H.NAVY, false)
	H.post(ship, "Funnel", (cf * CFrame.new(-17, 16, 0)).Position, 7, 5, H.YELLOW, false)
	H.post(ship, "FunnelBand", (cf * CFrame.new(-17, 21, 0)).Position, 1.4, 5.4, H.NAVY, false)
	_smoke(ship, (cf * CFrame.new(-17, 24, 0)).Position)
	local colors = { H.WATER, H.RUST, H.YELLOW }
	for i, color in colors do
		local x = -6 + (i - 1) * 9
		build("Cargo", Vector3.new(8, 5, 10), CFrame.new(x, 8.5, 0), color, false)
		build("CargoBand", Vector3.new(8.4, 0.8, 10.4), CFrame.new(x, 8.5, 0), H.NAVY, false)
	end
	H.post(ship, "Mast", (cf * CFrame.new(20, 6, 0)).Position, 14, 0.8, H.NAVY, false)
	build("MastFlag", Vector3.new(4, 2.4, 0.2), CFrame.new(22.2, 18.6, 0), H.YELLOW, false)
	Scenery.bob(ship, 0.5, 7)
end

local function _tug(folder: Instance, degrees: number, color: Color3, seconds: number): ()
	local cf = _berth(degrees, 165)
	local ship = H.model(folder, "Schlepper", cf)
	local base = cf * CFrame.new(0, -1.2, 0) * ALONG
	if Kenney.place(ship, "watercraft_boat_tug_a", base, { length = 27 }) then
		_smoke(ship, (cf * CFrame.new(-6, 15, 0)).Position)
		Scenery.bob(ship, 0.45, seconds)
		return
	end
	_hull(ship, cf, 26, 12, color)
	local build = H.builder(ship, cf)
	build("Wheelhouse", Vector3.new(8, 6, 7), CFrame.new(-2, 9, 0), H.WHITE, false)
	build("WheelGlass", Vector3.new(8.4, 2, 5.6), CFrame.new(-2, 10, 0), H.GLASS, false)
	build("WheelRoof", Vector3.new(9.6, 0.8, 8.6), CFrame.new(-2, 12.4, 0), H.RED, false)
	H.post(ship, "Chimney", (cf * CFrame.new(-8, 6, 0)).Position, 8, 3, H.NAVY, false)
	H.post(ship, "TowPost", (cf * CFrame.new(8, 6, 0)).Position, 2, 1.6, H.NAVY, false)
	_smoke(ship, (cf * CFrame.new(-8, 16, 0)).Position)
	Scenery.bob(ship, 0.45, seconds)
end

local function _rowboat(folder: Instance, degrees: number, color: Color3): ()
	local cf = _berth(degrees, 158)
	local boat = H.model(folder, "Ruderboot", cf)
	if Kenney.place(boat, "pirate_boat_row_small", cf * ALONG, { length = 10 }) then
		Scenery.bob(boat, 0.3, 4)
		return
	end
	local build = H.builder(boat, cf)
	build("BoatFloor", Vector3.new(8.1, 0.6, 3.6), CFrame.new(0, 0, 0), H.WOOD, false)
	for _, side in { -1, 1 } do
		build("BoatSide", Vector3.new(8, 1.6, 0.5), CFrame.new(0, 0.9, side * 1.9), color, false)
		build("BoatEnd", Vector3.new(0.5, 1.6, 4.3), CFrame.new(side * 4.2, 0.9, 0), color, false)
		local grip = (cf * CFrame.new(-1, 1.7, side * 1.9)).Position
		local blade = (cf * CFrame.new(2, 0.2, side * 5)).Position
		H.rod(boat, "Oar", grip, blade, 0.3, H.WHITE)
	end
	build("BoatBench", Vector3.new(1, 0.4, 3.6), CFrame.new(0, 1.1, 0), H.RUST_DARK, false)
	Scenery.bob(boat, 0.3, 4)
end

local function _buoy(folder: Instance, degrees: number, color: Color3, seconds: number): ()
	local cf = _berth(degrees, 174)
	local buoy = H.model(folder, "Boje", cf)
	local foot = cf.Position - Vector3.yAxis
	if Kenney.place(buoy, "watercraft_buoy_flag", CFrame.new(foot), { height = 8 }) then
		Scenery.bob(buoy, 0.6, seconds)
		return
	end
	H.post(buoy, "BuoyBody", foot, 2.6, 3.4, color, false)
	H.post(buoy, "BuoyBand", foot + Vector3.yAxis * 1.4, 0.6, 3.7, H.WHITE, false)
	H.post(buoy, "BuoyNeck", foot + Vector3.yAxis * 2.6, 2.2, 0.6, H.NAVY, false)
	H.lamp(buoy, Vector3.one, CFrame.new(foot + Vector3.yAxis * 5.3), H.YELLOW)
	Scenery.bob(buoy, 0.6, seconds)
end

-- Moewe: das Modell dreht sich um den Kreismittelpunkt
local function _gull(
	folder: Instance,
	center: Vector3,
	radius: number,
	speed: number,
	turn: number
): ()
	local pivot = CFrame.new(center) * CFrame.Angles(0, turn, 0)
	local gull = H.model(folder, "Moewe", pivot)
	gull:SetAttribute("SchwebtGewollt", true)
	-- Kopf (-Z) zeigt in Flugrichtung
	local body = pivot * CFrame.new(radius, 0, 0)
	if speed < 0 then
		body *= CFrame.Angles(0, math.pi, 0)
	end
	local function piece(name: string, size: Vector3, offset: CFrame, color: Color3): ()
		local part = H.part(gull, name, size, body * offset, color, false)
		part:SetAttribute("SchwebtGewollt", true)
		part.CastShadow = false
	end
	piece("GullBody", Vector3.new(0.9, 0.8, 2.4), CFrame.new(), H.WHITE)
	piece("GullBeak", Vector3.new(0.3, 0.3, 0.7), CFrame.new(0, 0.1, -1.5), H.YELLOW)
	piece("GullTail", Vector3.new(1.4, 0.2, 0.8), CFrame.new(0, 0, 1.5), H.STEEL)
	for _, side in { -1, 1 } do
		piece(
			"GullWing",
			Vector3.new(2.4, 0.2, 1.1),
			CFrame.new(side * 1.5, 0.45, 0) * CFrame.Angles(0, 0, math.rad(side * 16)),
			H.WHITE
		)
	end
	Scenery.spin(gull, Vector3.new(0, speed, 0))
end

-- Fliegendes Piratenschiff: kreist hoch ueber dem Hafen; dazu ein Wrack und Segler im Becken
local function _piraten(folder: Instance): ()
	local pivot = CFrame.new(H.at(0, 92, 0))
	local ship = H.model(folder, "Piratenschiff", pivot)
	ship:SetAttribute("SchwebtGewollt", true)
	ship:SetAttribute("AlwaysMove", true)
	-- der Bug zeigt nach -Z, das ist bei positiver Drehung die Flugrichtung
	local at = pivot * CFrame.new(172, 0, 0)
	local flyer = Kenney.place(ship, "pirate_ship_pirate_medium", at, { length = 46 })
	if flyer then
		for _, part in flyer:GetChildren() do
			part:SetAttribute("SchwebtGewollt", true)
		end
		Scenery.spin(ship, Vector3.new(0, 4, 0))
	end
	local lean = CFrame.new(0, -2.5, 0) * ALONG * CFrame.Angles(0, 0, math.rad(18))
	Kenney.place(folder, "pirate_ship_wreck", _berth(2, 166) * lean, { length = 30 })
	local quay = _berth(218, 166)
	local house = H.model(folder, "Hausboot", quay)
	local low = quay * CFrame.new(0, -0.8, 0) * ALONG
	if Kenney.place(house, "watercraft_boat_house_a", low, { length = 18 }) then
		Scenery.bob(house, 0.3, 6)
	end
	for i, degrees in { 182, 318 } do
		local mooring = _berth(degrees, 166)
		local sail = H.model(folder, "Segler", mooring)
		if Kenney.place(sail, "watercraft_boat_sail_a", mooring * ALONG, { length = 20 }) then
			Scenery.bob(sail, 0.5, 4.5 + i)
		end
	end
end

function HafenSee.build(parent: Instance): ()
	local folder = Instance.new("Folder")
	folder.Name = "See"
	folder.Parent = parent
	_freighter(folder)
	_piraten(folder)
	_tug(folder, 205, H.WATER, 5.2)
	_tug(folder, 338, H.YELLOW, 6.1)
	_rowboat(folder, 48, H.RED)
	_rowboat(folder, 136, H.YELLOW)
	for i, degrees in { 20, 62, 118, 162, 232, 306 } do
		_buoy(folder, degrees, if i % 2 == 0 then H.RED else H.RUST, 2.6 + i * 0.3)
	end
	_gull(folder, H.at(-96, 82, 14), 17, 24, 0)
	_gull(folder, H.at(-96, 86, 14), 24, 20, 2.4)
	_gull(folder, H.at(86, 48, 86), 13, -32, 1)
	_gull(folder, H.at(0, 40, -160), 26, 18, 4)
	_gull(folder, H.at(0, 45, -160), 18, -22, 2)
	_gull(folder, H.at(20, 36, 90), 30, 15, 5)
end

return HafenSee
