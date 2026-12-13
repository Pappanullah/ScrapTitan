--!strict
-- O77 Schrotthafen: grosser Hafenkran (Wahrzeichen), Magnetkran mit Autostapel,
-- Leuchtturm und Anker-Denkmal (drei kleine Orientierungspunkte).

local Scenery = require(script.Parent.Parent:WaitForChild("SceneryKit"))
local H = require(script.Parent:WaitForChild("HafenKit"))

local HafenKraene = {}

local CORNERS = { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } }
local BEAM_LIGHT = Color3.fromRGB(255, 240, 150)

local function _portal(crane: Instance, x: number, z: number): ()
	for _, c in CORNERS do
		local fx, fz = x + c[1] * 11, z + c[2] * 9
		H.part(crane, "CraneFoot", Vector3.new(5, 2.4, 6), H.cf(fx, 1.2, fz), H.NAVY)
		for _, wheel in { -1.6, 1.6 } do
			local hub = H.at(fx, 1, fz + wheel)
			local side = Vector3.new(2.8, 0, 0)
			H.tube(crane, "CraneWheel", hub - side, hub + side, 2, H.STEEL, false)
		end
		local head = H.at(x + c[1] * 7, 25, z + c[2] * 6)
		H.tube(crane, "CraneLeg", H.at(fx, 2, fz), head, 2.6, H.RUST, true)
	end
	for _, side in { -1, 1 } do
		local front = z + side * 8.5
		H.rod(crane, "Brace", H.at(x - 10.4, 5, front), H.at(x + 8, 20, z + side * 7), 1, H.YELLOW)
		local flank = x + side * 10.4
		H.rod(
			crane,
			"Brace",
			H.at(flank, 5, z - 8.5),
			H.at(x + side * 8.4, 20, z + 6.6),
			1,
			H.YELLOW
		)
	end
	H.part(crane, "CraneDeck", Vector3.new(20, 2, 17), H.cf(x, 25.5, z), H.RED)
	H.part(crane, "CraneDeckRim", Vector3.new(21, 0.8, 18), H.cf(x, 26.9, z), H.YELLOW, false)
	H.part(crane, "MachineHouse", Vector3.new(5, 4, 5), H.cf(x + 7, 29.3, z + 4), H.WHITE)
	H.part(crane, "MachineRoof", Vector3.new(6, 0.6, 6), H.cf(x + 7, 31.6, z + 4), H.NAVY, false)
end

-- Gittermast von der Plattform bis zum Drehkranz
local function _mast(crane: Instance, x: number, z: number): ()
	for _, c in CORNERS do
		local from = H.at(x + c[1] * 3.2, 27, z + c[2] * 3.2)
		H.rod(crane, "MastPost", from, from + Vector3.yAxis * 33, 1.3, H.RUST)
	end
	for level = 0, 4 do
		local y = 28 + level * 7.5
		for i, c in CORNERS do
			local n = CORNERS[i % 4 + 1]
			local a = H.at(x + c[1] * 3.2, y, z + c[2] * 3.2)
			local b = H.at(x + n[1] * 3.2, y, z + n[2] * 3.2)
			H.rod(crane, "MastRing", a, b, 0.7, H.YELLOW)
			if level < 4 then
				H.rod(crane, "MastBrace", a, b + Vector3.yAxis * 7.5, 0.5, H.RUST_DARK)
			end
		end
	end
	H.post(crane, "Turntable", H.at(x, 59.4, z), 2.2, 11, H.NAVY, false)
end

-- Ausleger zeigt Richtung See und schwenkt; alles Haengende gehoert zum selben Modell
local function _jib(crane: Instance, x: number, z: number): ()
	local pivot = H.cf(x, 61.5, z, 0)
	local jib = H.model(crane, "Ausleger", pivot)
	local function p(dx: number, dy: number, dz: number): Vector3
		return H.at(x + dx, 61.5 + dy, z + dz)
	end
	for _, side in { -2, 2 } do
		H.rod(jib, "JibChord", p(side, 1, 9), p(side, 1, -56), 1.3, H.YELLOW)
		H.rod(jib, "JibUpper", p(0, 5, 2), p(side, 1, -56), 0.8, H.YELLOW)
	end
	for i = 0, 8 do
		local dz = 6 - i * 7.5
		H.rod(jib, "JibRung", p(-2, 1, dz), p(2, 1, dz), 0.7, H.RUST)
		if i > 0 and i < 8 then
			local high = 5 - math.max(0, -dz - 2) / 54 * 4
			H.rod(jib, "JibStrut", p(0, high, dz), p(-2, 1, dz), 0.4, H.RUST_DARK)
			H.rod(jib, "JibStrut", p(0, high, dz), p(2, 1, dz), 0.4, H.RUST_DARK)
		end
	end
	local build = H.builder(jib, pivot)
	build("Cabin", Vector3.new(6, 5, 6), CFrame.new(5.6, 1.5, 0), H.RED, false)
	build("CabinGlass", Vector3.new(5, 2.4, 0.3), CFrame.new(5.6, 2.2, -3.1), H.GLASS, false)
	build("CabinRoof", Vector3.new(7, 0.7, 7), CFrame.new(5.6, 4.3, 0), H.WHITE, false)
	build("JibDeck", Vector3.new(6, 1.2, 12), CFrame.new(0, 0.4, 5), H.NAVY, false)
	build("Weight", Vector3.new(8, 6, 6), CFrame.new(0, 1, 13), H.NAVY, false)
	build("WeightStripe", Vector3.new(8.4, 1.4, 6.4), CFrame.new(0, 1, 13), H.YELLOW, false)
	H.rod(jib, "Apex", p(0, 1, 0), p(0, 12, 0), 1.6, H.RUST)
	H.rod(jib, "Stay", p(0, 12, 0), p(0, 3, -30), 0.4, H.NAVY)
	H.rod(jib, "Stay", p(0, 12, 0), p(0, 1.3, -54), 0.4, H.NAVY)
	H.rod(jib, "Stay", p(0, 12, 0), p(0, 3.5, 13), 0.4, H.NAVY)
	H.lamp(jib, Vector3.new(1.8, 1.8, 1.8), CFrame.new(p(0, 12.6, 0)), H.RED)

	-- Laufkatze mit Haken und angehaengtem Container
	build("Trolley", Vector3.new(5, 1.4, 4), CFrame.new(0, 0.2, -48), H.RED, false)
	H.rod(jib, "HoistCable", p(0, 0, -48), p(0, -23, -48), 0.5, H.NAVY)
	build("Hook", Vector3.new(3, 2, 2), CFrame.new(0, -23.5, -48), H.YELLOW, false)
	for _, side in { -1, 1 } do
		H.rod(jib, "Sling", p(0, -24, -48), p(side * 5.5, -30.2, -48), 0.3, H.NAVY)
	end
	build("LoadBox", Vector3.new(13, 6, 6), CFrame.new(0, -33, -48), H.RED, false)
	for i = -2, 2 do
		build(
			"LoadRib",
			Vector3.new(0.6, 6.3, 6.4),
			CFrame.new(i * 3, -33, -48),
			H.RUST_DARK,
			false
		)
	end
	Scenery.swing(jib, Vector3.new(0, 34, 0), 18)
end

local function _hafenkran(folder: Instance): ()
	local x, z = -96, 14
	local crane = H.model(folder, "Hafenkran", H.cf(x, 0, z))
	crane:SetAttribute("Wahrzeichen", true)
	_portal(crane, x, z)
	_mast(crane, x, z)
	_jib(crane, x, z)
	H.board(crane, H.cf(x, 23, z + 8.8), Vector3.new(14, 3.6, 0.6), "⚙ KRAN 1", H.NAVY)
end

-- Autowrack; cf liegt auf der Auflage (Radunterkante)
local function _carWreck(folder: Instance, cf: CFrame, color: Color3): ()
	local car = H.model(folder, "CarWreck", cf)
	local build = H.builder(car, cf)
	build("CarBody", Vector3.new(9, 2, 4.6), CFrame.new(0, 1.7, 0), color)
	build("CarCabin", Vector3.new(4.6, 1.8, 4.2), CFrame.new(-0.6, 3.6, 0), color)
	build("CarGlass", Vector3.new(4.9, 1.1, 3.6), CFrame.new(-0.6, 3.7, 0), H.GLASS, false)
	build("CarBumper", Vector3.new(0.6, 0.8, 4.8), CFrame.new(4.6, 1.3, 0), H.STEEL, false)
	for _, x in { -2.8, 2.8 } do
		local a = (cf * CFrame.new(x, 0.9, -2.5)).Position
		local b = (cf * CFrame.new(x, 0.9, 2.5)).Position
		H.tube(car, "CarWheel", a, b, 1.8, H.NAVY, false)
	end
end

local function _carStack(folder: Instance, x: number, z: number, count: number, yaw: number): ()
	local colors = { H.RED, H.WATER, H.YELLOW, H.WHITE, H.RUST }
	for i = 1, count do
		-- jedes Wrack steht mit den Raedern auf dem Dach des unteren
		local turn = yaw + (i % 2) * 14 - 7
		_carWreck(folder, H.cf(x, (i - 1) * 4.5, z, turn), colors[(i + count) % #colors + 1])
	end
end

local function _magnetkran(folder: Instance): ()
	local x, z = 94, -4
	local model = H.model(folder, "Magnetkran", H.cf(x, 0, z))
	model:SetAttribute("Orientierung", true)
	local base = H.builder(model, H.cf(x, 0, z))
	for _, side in { -1, 1 } do
		base("Track", Vector3.new(14, 2.6, 3), CFrame.new(0, 1.3, side * 4.4), H.NAVY)
		for i = -2, 2 do
			local hub = H.at(x + i * 2.8, 1.3, z + side * 4.4)
			local half = Vector3.new(0, 0, 1.75)
			H.tube(model, "TrackWheel", hub - half, hub + half, 1.8, H.STEEL, false)
		end
	end
	base("Chassis", Vector3.new(11, 1.6, 7), CFrame.new(0, 3, 0), H.RUST_DARK)
	H.post(model, "Turret", H.at(x, 3.6, z), 3, 8, H.YELLOW, true)

	local arm = H.model(model, "MagnetArm", H.cf(x, 6.6, z))
	local function p(dx: number, dy: number, dz: number): Vector3
		return H.at(x + dx, dy, z + dz)
	end
	local build = H.builder(arm, H.cf(x, 6.6, z))
	build("Cab", Vector3.new(6, 4.4, 6), CFrame.new(3, 2.2, 0), H.YELLOW, false)
	build("CabGlass", Vector3.new(0.3, 2.2, 5), CFrame.new(-0.05, 2.8, 0), H.GLASS, false)
	build("CabRoof", Vector3.new(6.8, 0.6, 6.8), CFrame.new(3, 4.6, 0), H.NAVY, false)
	H.rod(arm, "Boom", p(1, 9, 0), p(-15, 24, 0), 2, H.RUST)
	H.rod(arm, "Forearm", p(-15, 24, 0), p(-24, 17, 0), 1.5, H.RUST)
	H.ball(arm, "Joint", 3, p(-15, 24, 0), H.NAVY)
	H.rod(arm, "Piston", p(1, 11, 0), p(-9, 18.5, 0), 0.8, H.STEEL)
	H.rod(arm, "MagnetCable", p(-24, 17, 0), p(-24, 13, 0), 0.5, H.NAVY)
	H.post(arm, "Magnet", p(-24, 11.4, 0), 1.8, 7, H.RED, false)
	H.post(arm, "MagnetRim", p(-24, 10.8, 0), 0.6, 8, H.WHITE, false)
	-- am Magnet klebt ein Autowrack (Dach beruehrt den Magnetrand)
	_carWreck(arm, H.cf(x - 23.4, 6.3, z, 12), H.WATER)
	Scenery.swing(arm, Vector3.new(0, 42, 0), 11, 0.3)

	_carStack(folder, x + 16, z + 20, 3, 70)
	_carStack(folder, x + 24, z - 16, 4, 100)
	_carStack(folder, x + 8, z - 30, 2, 20)
end

local function _leuchtturm(folder: Instance): ()
	local x, z = 86, 86
	local tower = H.model(folder, "Leuchtturm", H.cf(x, 0, z))
	tower:SetAttribute("Orientierung", true)
	H.post(tower, "TowerBase", H.at(x, 0, z), 3, 15, H.CONCRETE_DARK, true)
	local y = 3
	for i, width in { 11, 10.2, 9.4, 8.6, 7.8 } do
		local color = if i % 2 == 1 then H.RED else H.WHITE
		H.post(tower, "TowerRing", H.at(x, y, z), 6, width, color, true)
		y += 6
	end
	H.post(tower, "Balcony", H.at(x, 33, z), 1, 11.5, H.NAVY, true)
	for i = 0, 9 do
		local a = i / 10 * math.pi * 2
		local foot = H.at(x + math.cos(a) * 5.3, 34, z + math.sin(a) * 5.3)
		H.post(tower, "BalconyPost", foot, 2, 0.4, H.YELLOW, false)
	end
	local glass = H.post(tower, "LampRoom", H.at(x, 34, z), 4.4, 6, H.GLASS, false)
	glass.Transparency = 0.55
	H.post(tower, "LampCore", H.at(x, 33.9, z), 1.5, 1.6, H.NAVY, false)
	H.post(tower, "TowerRoof", H.at(x, 38.4, z), 1.2, 8.4, H.RED, false)
	H.ball(tower, "Dome", 5.4, H.at(x, 40, z), H.RED)
	H.post(tower, "Spire", H.at(x, 42.4, z), 3, 0.5, H.NAVY, false)
	H.part(tower, "TowerDoor", Vector3.new(3.4, 5, 0.5), H.cf(x, 5.5, z + 5.6), H.NAVY, false)

	local beacon = H.model(tower, "Leuchtfeuer", H.cf(x, 36, z))
	H.lamp(beacon, Vector3.new(1.6, 1.6, 1.6), H.cf(x, 36, z), BEAM_LIGHT)
	for _, side in { -1, 1 } do
		local arm = H.cf(x + side * 1.5, 36, z)
		H.part(beacon, "LampArm", Vector3.new(1.6, 0.5, 0.5), arm, H.STEEL, false)
		H.lamp(beacon, Vector3.new(0.8, 1.4, 1.4), H.cf(x + side * 2.5, 36, z), BEAM_LIGHT)
	end
	Scenery.spin(beacon, Vector3.new(0, 70, 0))
end

local function _anker(folder: Instance): ()
	local x, z = 30, 108
	local anchor = H.model(folder, "Riesenanker", H.cf(x, 0, z))
	anchor:SetAttribute("Orientierung", true)
	H.part(anchor, "Plinth", Vector3.new(16, 1.6, 8), H.cf(x, 0.8, z), H.NAVY)
	H.part(anchor, "PlinthTop", Vector3.new(14, 0.6, 6.4), H.cf(x, 1.9, z), H.YELLOW)
	H.rod(anchor, "Shank", H.at(x, 2.2, z), H.at(x, 15, z), 2.2, H.STEEL)
	H.rod(anchor, "Stock", H.at(x - 5, 12.4, z), H.at(x + 5, 12.4, z), 1.4, H.STEEL)
	for _, side in { -1, 1 } do
		H.ball(anchor, "StockKnob", 2, H.at(x + side * 5, 12.4, z), H.RED)
		H.rod(anchor, "Arm", H.at(x, 3, z), H.at(x + side * 4.6, 4.4, z), 2, H.STEEL)
		H.rod(
			anchor,
			"ArmUp",
			H.at(x + side * 4.6, 4.4, z),
			H.at(x + side * 6.4, 8, z),
			1.8,
			H.STEEL
		)
		H.ball(anchor, "Fluke", 2.8, H.at(x + side * 6.4, 8.2, z), H.RUST)
	end
	local function eye(i: number): Vector3
		local a = i / 8 * math.pi * 2
		return H.at(x + math.sin(a) * 2.4, 17 - math.cos(a) * 2.4, z)
	end
	for i = 0, 7 do
		H.rod(anchor, "Ring", eye(i), eye(i + 1), 0.9, H.YELLOW)
	end
end

function HafenKraene.build(parent: Instance): ()
	local folder = Instance.new("Folder")
	folder.Name = "Wahrzeichen"
	folder.Parent = parent
	_hafenkran(folder)
	_magnetkran(folder)
	_leuchtturm(folder)
	_anker(folder)
end

return HafenKraene
