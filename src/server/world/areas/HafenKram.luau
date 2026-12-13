--!strict
-- O77 Schrotthafen: kleine Hafendinge, die den Platz fuellen.

local Scenery = require(script.Parent.Parent:WaitForChild("SceneryKit"))
local H = require(script.Parent:WaitForChild("HafenKit"))
local Kenney = require(script.Parent.Parent:WaitForChild("KenneyProps"))

local HafenKram = {}

local ROPE = Color3.fromRGB(232, 196, 132)
local NET = Color3.fromRGB(96, 122, 140)

local function _prop(folder: Instance, name: string, cf: CFrame): (Model, H.Box)
	local model = Instance.new("Model")
	model.Name = name
	model.WorldPivot = cf
	model.Parent = folder
	return model, H.builder(model, cf)
end

local function _point(cf: CFrame, x: number, y: number, z: number): Vector3
	return (cf * CFrame.new(x, y, z)).Position
end

local function _barrels(folder: Instance, cf: CFrame, color: Color3): ()
	local model = _prop(folder, "Faesser", cf)
	local meshes = 0
	for _, spot in { { 0, 0 }, { 3.5, 0.6 }, { 1.2, 3.5 } } do
		local base = cf * CFrame.new(spot[1], 0, spot[2])
		if Kenney.place(model, "pirate_barrel", base, { height = 4, solid = true }) then
			meshes += 1
		end
	end
	if meshes > 0 then
		return
	end
	for i, spot in { { 0, 0 }, { 3.5, 0.6 }, { 1.2, 3.5 } } do
		local foot = _point(cf, spot[1], 0, spot[2])
		H.post(model, "Barrel", foot, 4, 3, if i == 2 then H.YELLOW else color, true)
		for _, y in { 0.7, 2.9 } do
			H.post(model, "BarrelBand", foot + Vector3.yAxis * y, 0.4, 3.3, H.NAVY, false)
		end
	end
end

local function _crates(folder: Instance, cf: CFrame, color: Color3): ()
	local model, build = _prop(folder, "Kisten", cf)
	local meshes = 0
	for _, spot in { { 0, 0, 0, 4 }, { 4.5, 0, 0.6, 3.4 }, { 0.5, 4, 0, 2.8 } } do
		local base = cf * CFrame.new(spot[1], spot[2], spot[3])
		if Kenney.place(model, "pirate_crate", base, { height = spot[4], solid = true }) then
			meshes += 1
		end
	end
	if meshes > 0 then
		return
	end
	for _, spot in { { 0, 2, 0, 4 }, { 4.5, 1.7, 0.6, 3.4 }, { 0.5, 5.4, 0, 2.8 } } do
		local size = spot[4]
		local at = CFrame.new(spot[1], spot[2], spot[3])
		build("Crate", Vector3.one * size, at, if size < 3 then color else H.WOOD)
		build("CrateBand", Vector3.new(size + 0.3, 0.5, size + 0.3), at, H.RUST_DARK, false)
		local lid = at * CFrame.new(0, size / 2, 0)
		build("CrateLid", Vector3.new(size + 0.2, 0.3, size + 0.2), lid, H.WHITE, false)
	end
end

local function _pallets(folder: Instance, cf: CFrame, count: number): ()
	local _, build = _prop(folder, "Paletten", cf)
	for i = 0, count - 1 do
		local y = i * 1.1
		for _, x in { -2, 0, 2 } do
			local block = CFrame.new(x, y + 0.35, 0)
			build("PalletBlock", Vector3.new(0.8, 0.7, 4.4), block, H.RUST_DARK)
		end
		build("PalletTop", Vector3.new(5, 0.4, 4.6), CFrame.new(0, y + 0.9, 0), H.WOOD)
	end
end

local function _ropeCoil(folder: Instance, cf: CFrame): ()
	local model = _prop(folder, "Taurolle", cf)
	for i, width in { 4.2, 3.6, 3 } do
		local foot = _point(cf, 0, (i - 1) * 0.55, 0)
		H.post(model, "RopeLoop", foot, 0.55, width, if i % 2 == 0 then H.WOOD else ROPE, true)
	end
	H.rod(model, "RopeEnd", _point(cf, 1.4, 1.4, 0), _point(cf, 4, 0.2, 1.4), 0.4, ROPE)
end

local function _netRack(folder: Instance, cf: CFrame): ()
	local model, build = _prop(folder, "Netzgestell", cf)
	for _, x in { -6, 6 } do
		H.post(model, "NetPole", _point(cf, x, 0, 0), 8, 0.8, H.WOOD, true)
		build("NetFoot", Vector3.new(1.2, 0.5, 4), CFrame.new(x, 0.25, 0), H.RUST_DARK)
	end
	H.rod(model, "NetBar", _point(cf, -6.4, 7.6, 0), _point(cf, 6.4, 7.6, 0), 0.5, H.WOOD)
	for i = -4, 4 do
		local x = i * 1.3
		H.rod(model, "NetStrand", _point(cf, x, 7.6, 0), _point(cf, x, 2, 0.9), 0.16, NET)
	end
	for i = 1, 4 do
		local y = 7.6 - i * 1.4
		local z = i * 0.225
		H.rod(model, "NetStrand", _point(cf, -5.4, y, z), _point(cf, 5.4, y, z), 0.16, NET)
	end
	for _, x in { -3.9, 1.3 } do
		H.ball(model, "NetFloat", 1.3, _point(cf, x, 2, 0.9), H.RED)
	end
end

local function _fishCrates(folder: Instance, cf: CFrame): ()
	local model, build = _prop(folder, "Fischkiste", cf)
	for _, x in { 0, 4.2 } do
		build("FishBox", Vector3.new(3.6, 1.6, 2.8), CFrame.new(x, 0.8, 0), H.WATER)
		build("Ice", Vector3.new(3.2, 0.4, 2.4), CFrame.new(x, 1.7, 0), H.FOAM, false)
		for i = -1, 1 do
			local z = i * 0.75
			local head = _point(cf, x - 1, 2.15, z)
			H.tube(model, "Fish", head, _point(cf, x + 1, 2.15, z), 0.6, H.STEEL, false)
			local tail = CFrame.new(x + 1.1, 2.15, z)
			build("FishTail", Vector3.new(0.4, 0.2, 0.7), tail, H.RUST, false)
		end
	end
end

local function _lifeRing(folder: Instance, cf: CFrame): ()
	local model = _prop(folder, "Rettungsring", cf)
	H.post(model, "RingPost", cf.Position, 5.4, 0.8, H.WHITE, true)
	local function around(i: number): Vector3
		local a = i / 8 * math.pi * 2
		return _point(cf, math.cos(a) * 1.6, 4 + math.sin(a) * 1.6, 0.6)
	end
	for i = 0, 7 do
		local color = if i % 2 == 0 then H.RED else H.WHITE
		H.tube(model, "LifeRing", around(i), around(i + 1), 0.8, color, false)
	end
	H.rod(model, "RingHook", _point(cf, 0, 5.4, 0), _point(cf, 0, 5.6, 0.6), 0.4, H.NAVY)
end

local function _lantern(folder: Instance, cf: CFrame): ()
	local model, build = _prop(folder, "Laterne", cf)
	build("LanternFoot", Vector3.new(1.8, 0.8, 1.8), CFrame.new(0, 0.4, 0), H.NAVY)
	H.post(model, "LanternPole", cf.Position, 11, 0.7, H.NAVY, true)
	H.rod(model, "LanternArm", _point(cf, 0, 10.8, 0), _point(cf, 2.2, 10.8, 0), 0.4, H.NAVY)
	build("LanternCap", Vector3.new(2, 0.5, 2), CFrame.new(2.2, 10.5, 0), H.RED, false)
	local glow = Color3.fromRGB(255, 232, 150)
	H.lamp(model, Vector3.new(1.2, 1.4, 1.2), cf * CFrame.new(2.2, 9.6, 0), glow)
end

local function _bench(folder: Instance, cf: CFrame): ()
	local _, build = _prop(folder, "Bank", cf)
	for _, x in { -2.4, 2.4 } do
		build("BenchLeg", Vector3.new(0.5, 1.6, 2), CFrame.new(x, 0.8, 0), H.NAVY)
		build("BenchPost", Vector3.new(0.5, 2, 0.4), CFrame.new(x, 2.8, 1.05), H.NAVY, false)
	end
	build("BenchSeat", Vector3.new(6.4, 0.4, 2.4), CFrame.new(0, 1.8, 0), H.WOOD)
	build("BenchBack", Vector3.new(6.4, 1.2, 0.4), CFrame.new(0, 3.4, 1.35), H.WOOD)
end

local function _forklift(folder: Instance, cf: CFrame): ()
	local model, build = _prop(folder, "Gabelstapler", cf)
	build("LiftBody", Vector3.new(4.4, 2.2, 6), CFrame.new(0, 2, 0), H.YELLOW)
	build("LiftWeight", Vector3.new(4.6, 2.8, 1.4), CFrame.new(0, 2.35, 3.4), H.NAVY)
	build("LiftSeat", Vector3.new(2, 1.6, 0.6), CFrame.new(0, 3.8, 1.6), H.RUST_DARK, false)
	for _, x in { -1.9, 1.9 } do
		for _, z in { -1.9, 1.9 } do
			local inner = _point(cf, x - 0.5, 1, z)
			H.tube(model, "LiftWheel", inner, _point(cf, x + 0.5, 1, z), 2, H.NAVY, false)
			local strut = CFrame.new(x * 0.9, 4.75, z)
			build("LiftStrut", Vector3.new(0.3, 3.4, 0.3), strut, H.STEEL, false)
		end
		build("LiftMast", Vector3.new(0.4, 6, 0.4), CFrame.new(x * 0.6, 3.6, -3.15), H.STEEL, false)
		build("LiftFork", Vector3.new(0.7, 0.3, 3), CFrame.new(x * 0.6, 1.2, -4.6), H.STEEL, false)
	end
	build("LiftRoof", Vector3.new(4.4, 0.4, 4.6), CFrame.new(0, 6.6, 0), H.NAVY, false)
	H.lamp(model, Vector3.new(0.8, 0.6, 0.8), cf * CFrame.new(0, 7.05, 0), H.RUST)
end

local function _handCart(folder: Instance, cf: CFrame): ()
	local model, build = _prop(folder, "Handkarren", cf)
	build("CartBed", Vector3.new(3.6, 0.4, 5), CFrame.new(0, 1.6, 0), H.WOOD)
	for _, x in { -2, 2 } do
		local inner = _point(cf, x - 0.25, 1.2, 0.6)
		H.tube(model, "CartWheel", inner, _point(cf, x + 0.25, 1.2, 0.6), 2.4, H.NAVY, false)
		local grip = _point(cf, x * 0.7, 2.6, -4.6)
		H.rod(model, "CartHandle", _point(cf, x * 0.7, 1.6, -2.4), grip, 0.3, H.RUST_DARK)
	end
	build("CartLeg", Vector3.new(3, 1.45, 0.4), CFrame.new(0, 0.725, -2), H.RUST_DARK, false)
	build("CartLoad", Vector3.new(2.6, 2, 2.6), CFrame.new(0, 2.8, 0.6), H.RED)
end

local function _cone(folder: Instance, cf: CFrame): ()
	local model, build = _prop(folder, "Pylone", cf)
	build("ConeFoot", Vector3.new(2, 0.3, 2), CFrame.new(0, 0.15, 0), H.NAVY, false)
	for i, width in { 1.5, 1.1, 0.7 } do
		local color = if i == 2 then H.WHITE else H.RUST
		H.post(model, "Cone", _point(cf, 0, 0.3 + (i - 1) * 0.8, 0), 0.8, width, color, false)
	end
end

local function _barrier(folder: Instance, cf: CFrame): ()
	local _, build = _prop(folder, "Absperrung", cf)
	for _, x in { -3, 3 } do
		build("BarrierFoot", Vector3.new(0.8, 0.4, 2.4), CFrame.new(x, 0.2, 0), H.NAVY)
		build("BarrierLeg", Vector3.new(0.56, 3, 0.5), CFrame.new(x, 1.9, 0), H.STEEL)
	end
	for i = -3, 3 do
		local color = if i % 2 == 0 then H.RED else H.WHITE
		build("BarrierStripe", Vector3.new(1.1, 1.2, 0.6), CFrame.new(i * 1.1, 2.85, 0), color)
	end
end

local function _hydrant(folder: Instance, cf: CFrame): ()
	local model = _prop(folder, "Hydrant", cf)
	H.post(model, "HydrantFoot", cf.Position, 0.4, 2.2, H.NAVY, true)
	H.post(model, "HydrantBody", _point(cf, 0, 0.4, 0), 2.2, 1.4, H.RED, true)
	H.ball(model, "HydrantCap", 1.6, _point(cf, 0, 2.6, 0), H.YELLOW)
	local left = _point(cf, -1.2, 1.7, 0)
	H.tube(model, "HydrantArm", left, _point(cf, 1.2, 1.7, 0), 0.7, H.RED, false)
end

local function _cableDrum(folder: Instance, cf: CFrame): ()
	local model = _prop(folder, "Kabeltrommel", cf)
	for _, x in { -1.8, 1.8 } do
		local inner = _point(cf, x - 0.3, 2.5, 0)
		H.tube(model, "DrumDisc", inner, _point(cf, x + 0.3, 2.5, 0), 5, H.WOOD, true)
	end
	local a, b = _point(cf, -1.6, 2.5, 0), _point(cf, 1.6, 2.5, 0)
	H.tube(model, "DrumCable", a, b, 3.2, H.NAVY, false)
	local c, d = _point(cf, -2.3, 2.5, 0), _point(cf, 2.3, 2.5, 0)
	H.tube(model, "DrumAxle", c, d, 1, H.STEEL, false)
end

local function _toolbox(folder: Instance, cf: CFrame): ()
	local model, build = _prop(folder, "Werkzeugkasten", cf)
	build("ToolBox", Vector3.new(3, 1.4, 1.6), CFrame.new(0, 0.7, 0), H.RED)
	build("ToolLid", Vector3.new(3.2, 0.4, 1.8), CFrame.new(0, 1.55, 0), H.YELLOW)
	H.rod(model, "ToolHandle", _point(cf, -0.8, 2.3, 0), _point(cf, 0.8, 2.3, 0), 0.3, H.NAVY)
	for _, x in { -0.8, 0.8 } do
		H.rod(model, "ToolGrip", _point(cf, x, 1.7, 0), _point(cf, x, 2.3, 0), 0.3, H.NAVY)
	end
end

local function _propeller(folder: Instance, cf: CFrame): ()
	local model, build = _prop(folder, "Schiffsschraube", cf)
	build("PropStand", Vector3.new(5, 1, 3), CFrame.new(0, 0.5, 0), H.NAVY)
	H.post(model, "PropPost", _point(cf, 0, 1, 0), 4.4, 1.2, H.STEEL, true)
	local hub = cf * CFrame.new(0, 5.4, 0.9)
	H.tube(model, "PropAxle", _point(cf, 0, 5.2, 0), hub.Position, 0.8, H.STEEL, false)
	local wheel = H.model(model, "PropWheel", hub)
	H.ball(wheel, "PropHub", 2, hub.Position, H.YELLOW)
	for i = 0, 2 do
		local turn = hub * CFrame.Angles(0, 0, math.rad(i * 120))
		local blade = turn * CFrame.new(0, 2.2, 0) * CFrame.Angles(0, math.rad(20), 0)
		H.part(wheel, "PropBlade", Vector3.new(1.8, 3.6, 0.4), blade, H.YELLOW, false)
	end
	Scenery.spin(wheel, Vector3.new(0, 0, 50))
end

local function _scrapHeap(folder: Instance, cf: CFrame, rng: Random): ()
	local model, build = _prop(folder, "Schrotthaufen", cf)
	local colors = { H.RUST, H.RUST_DARK, H.STEEL, H.WATER, H.YELLOW }
	build("HeapCore", Vector3.new(8, 2.4, 7), CFrame.new(0, 1.2, 0), H.RUST_DARK)
	for i = 1, 12 do
		local size =
			Vector3.new(rng:NextNumber(1.5, 4), rng:NextNumber(0.8, 2), rng:NextNumber(1, 3.5))
		local at =
			CFrame.new(rng:NextNumber(-3.5, 3.5), rng:NextNumber(1.8, 2.8), rng:NextNumber(-3, 3))
		local turn = CFrame.Angles(
			rng:NextNumber(-0.5, 0.5),
			rng:NextNumber(0, 3),
			rng:NextNumber(-0.5, 0.5)
		)
		build("ScrapPlate", size, at * turn, colors[i % #colors + 1], false)
	end
	local a, b = _point(cf, -3, 1.5, 0), _point(cf, 4.5, 4.6, 2)
	H.tube(model, "ScrapPipe", a, b, 1.2, H.STEEL, false)
end

local function _gearPile(folder: Instance, cf: CFrame): ()
	local model = _prop(folder, "Zahnraeder", cf)
	for i, width in { 7, 5, 3.4 } do
		local foot = _point(cf, (i - 1) * 0.5, (i - 1) * 1.1, 0)
		H.post(model, "Gear", foot, 1.1, width, if i == 2 then H.YELLOW else H.RUST, true)
		for tooth = 0, 5 do
			local turn = CFrame.new(foot) * CFrame.Angles(0, math.rad(tooth * 60 + i * 20), 0)
			local at = turn * CFrame.new(width / 2 + 0.3, 0.55, 0)
			H.part(model, "GearTooth", Vector3.new(1.2, 1, 1.2), at, H.RUST_DARK, false)
		end
	end
	H.post(model, "GearAxle", _point(cf, 1, 3.3, 0), 0.8, 1.2, H.NAVY, false)
end

local function _signPost(folder: Instance, cf: CFrame, text: string, color: Color3): ()
	local model = _prop(folder, "Wegweiser", cf)
	H.post(model, "SignPole", cf.Position, 7, 0.8, H.NAVY, true)
	H.board(model, cf * CFrame.new(0, 7.8, 0), Vector3.new(8, 2, 0.5), text, color)
end

local function _gullSitting(folder: Instance, cf: CFrame): ()
	local _, build = _prop(folder, "Sitzmoewe", cf)
	for _, x in { -0.25, 0.25 } do
		build("GullLeg", Vector3.new(0.15, 0.75, 0.15), CFrame.new(x, 0.375, 0), H.RUST, false)
	end
	build("GullBody", Vector3.new(0.9, 0.8, 1.8), CFrame.new(0, 1.1, 0), H.WHITE, false)
	build("GullHead", Vector3.new(0.6, 0.6, 0.6), CFrame.new(0, 1.7, -0.7), H.WHITE, false)
	build("GullBeak", Vector3.new(0.2, 0.2, 0.5), CFrame.new(0, 1.65, -1.2), H.YELLOW, false)
	build("GullTail", Vector3.new(0.7, 0.2, 0.8), CFrame.new(0, 1.2, 1.2), H.STEEL, false)
end

-- Fahne pendelt am Mast
local function _flag(folder: Instance, cf: CFrame, color: Color3, phase: number): ()
	local model = _prop(folder, "Fahnenmast", cf)
	H.post(model, "FlagBase", cf.Position, 0.6, 2.4, H.NAVY, true)
	H.post(model, "FlagPole", cf.Position, 14, 0.5, H.WHITE, true)
	H.ball(model, "FlagKnob", 1, _point(cf, 0, 14.3, 0), H.YELLOW)
	local cloth = H.model(model, "Flagge", cf)
	local at = cf * CFrame.new(2.7, 12, 0)
	H.part(cloth, "Cloth", Vector3.new(5, 3, 0.2), at, color, false)
	H.part(cloth, "ClothStripe", Vector3.new(5.1, 0.8, 0.3), at, H.WHITE, false)
	Scenery.swing(cloth, Vector3.new(0, 26, 0), 2.8, phase)
end

local function _cargoNet(folder: Instance, cf: CFrame): ()
	local model = _prop(folder, "Lastgalgen", cf)
	for _, x in { -5, 5 } do
		H.post(model, "GallowsPost", _point(cf, x, 0, 0), 12, 1.2, H.RUST, true)
	end
	H.rod(model, "GallowsBar", _point(cf, -5.6, 12, 0), _point(cf, 5.6, 12, 0), 1, H.YELLOW)
	local load = H.model(model, "Lastnetz", cf * CFrame.new(0, 12, 0))
	H.rod(load, "LoadRope", _point(cf, 0, 12, 0), _point(cf, 0, 7.5, 0), 0.35, ROPE)
	for _, x in { -1.8, 1.8 } do
		H.rod(load, "LoadRope", _point(cf, 0, 7.8, 0), _point(cf, x, 5.6, 0), 0.25, ROPE)
	end
	H.part(load, "Bundle", Vector3.new(4.2, 3, 3), cf * CFrame.new(0, 4.3, 0), H.WOOD, false)
	for _, x in { -1.4, 0, 1.4 } do
		local band = cf * CFrame.new(x, 4.3, 0)
		H.part(load, "BundleNet", Vector3.new(0.25, 3.2, 3.2), band, NET, false)
	end
	Scenery.swing(load, Vector3.new(0, 0, 9), 4)
end

-- Fertige Modelle als Blickfaenge: Werkhof, Ladezone und eine versteckte Truhe
local function _models(folder: Instance): ()
	local c = H.cf
	for _, spot in
		{
			{ "factory_robot_arm_a", c(-72, 0, 72, 40), 16 },
			{ "factory_machine", c(-48, 0, 48, 90), 9 },
			{ "factory_hopper_round", c(48, 0, 72, 0), 12 },
			{ "factory_piston_round", c(72, 0, 48, 0), 10 },
			{ "factory_crane", c(72, 0, -72, -60), 20 },
			{ "factory_scanner_high", c(-24, 0, -72, 90), 12 },
			{ "watercraft_cargo_pile_a", c(48, 0, -48, 25), 8 },
			{ "watercraft_cargo_pile_a", c(-96, 0, -24, -35), 7 },
			{ "pirate_chest", c(-120, 0, -52, 35), 3.4 },
			{ "pirate_tower_complete_small", c(118, 0, -64, 0), 30 },
		}
	do
		local name = spot[1] :: string
		Kenney.place(folder, name, spot[2] :: CFrame, { height = spot[3] :: number, solid = true })
	end
end

function HafenKram.build(parent: Instance): ()
	local folder = Instance.new("Folder")
	folder.Name = "Kram"
	folder.Parent = parent
	local rng = Random.new(520)
	local c = H.cf

	for i, z in { 134, 108, 80, 54, 30 } do
		_lantern(folder, c(-15, 0, z, 0))
		if i % 2 == 1 then
			_lantern(folder, c(15, 0, z, 180))
		end
	end
	_barrels(folder, c(17, 0, 126, 20), H.RED)
	_barrels(folder, c(-86, 0, 40, -30), H.WATER)
	_barrels(folder, c(72, 0, 12, 45), H.RUST)
	_barrels(folder, c(-46, 0, -106, 0), H.WATER)
	_crates(folder, c(-30, 0, 126, 15), H.RED)
	_crates(folder, c(40, 0, 86, -20), H.WATER)
	_crates(folder, c(-78, 0, -12, 60), H.YELLOW)
	_crates(folder, c(16, 0, -102, 8), H.RED)
	_pallets(folder, c(26, 0, 72, 10), 3)
	_pallets(folder, c(-58, 0, -62, 40), 5)
	_pallets(folder, c(76, 0, 76, -15), 2)
	_ropeCoil(folder, c(-24, 0, 136, 0))
	_ropeCoil(folder, c(-132, 0, 42, 90))
	_ropeCoil(folder, c(108, 0, 58, 200))
	_netRack(folder, c(48, 0, 134, -20))
	_netRack(folder, c(-64, 0, 122, 26))
	_netRack(folder, c(136, 0, 14, 90))
	_fishCrates(folder, c(30, 0, 128, -20))
	_fishCrates(folder, c(-54, 0, 112, 10))
	_lifeRing(folder, c(17, 0, 142, 0))
	_lifeRing(folder, c(-17, 0, 142, 0))
	_lifeRing(folder, c(-139, 0, 8, 90))
	_lifeRing(folder, c(139, 0, -8, -90))
	_bench(folder, c(20, 0, 96, 90))
	_bench(folder, c(-22, 0, 72, -90))
	_forklift(folder, c(-34, 0, 62, -50))
	_forklift(folder, c(30, 0, -80, 140))
	_handCart(folder, c(24, 0, 44, 35))
	_handCart(folder, c(-52, 0, 74, -110))
	for _, x in { -13, -17, -21 } do
		_cone(folder, c(x, 0, 36, 0))
		_cone(folder, c(-x, 0, 30, 0))
	end
	_barrier(folder, c(54, 0, -16, 90))
	_barrier(folder, c(-56, 0, -28, 90))
	_hydrant(folder, c(14, 0, 67, 0))
	_hydrant(folder, c(-56, 0, 33, 0))
	_cableDrum(folder, c(-72, 0, 30, 30))
	_cableDrum(folder, c(72, 0, -34, -40))
	_toolbox(folder, c(-70, 0, 10, 25))
	_toolbox(folder, c(76, 0, -18, -60))
	_propeller(folder, c(-26, 0, 92, 30))
	_scrapHeap(folder, c(-62, 0, -44, 20), rng)
	_scrapHeap(folder, c(64, 0, -52, 70), rng)
	_scrapHeap(folder, c(106, 0, 70, 10), rng)
	_scrapHeap(folder, c(-96, 0, -82, 45), rng)
	_gearPile(folder, c(56, 0, 4, 0))
	_gearPile(folder, c(-44, 0, 26, 40))
	_signPost(folder, c(-21, 0, 49, 0), "◆ Hafenkran", H.RUST)
	_signPost(folder, c(15, 0, 57, 0), "◆ Leuchtturm", H.WATER)
	_signPost(folder, c(34, 0, -58, -35), "★ Parcours", H.RED)
	_signPost(folder, c(-6, 0, -88, 0), "⚙ Containerlager", H.NAVY)
	-- Moewen sitzen auf den obersten Containern
	_gullSitting(folder, c(-26, 16, -120, 30))
	_gullSitting(folder, c(124, 16, 40, 100))
	_gullSitting(folder, c(52, 8, 118, -60))
	_flag(folder, c(-13, 0, 144, 0), H.RED, 0)
	_flag(folder, c(13, 0, 144, 0), H.YELLOW, 0.3)
	_flag(folder, c(-64, 0, 98, 0), H.WATER, 0.6)
	_flag(folder, c(-132, 0, -34, 0), H.RED, 0.1)
	_flag(folder, c(128, 0, -46, 0), H.YELLOW, 0.8)
	_cargoNet(folder, c(46, 0, 96, 30))
	_cargoNet(folder, c(-108, 0, -26, 90))
	_models(folder)
end

return HafenKram
