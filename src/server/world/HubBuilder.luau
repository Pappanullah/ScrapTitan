--!strict
-- O76 P3: die Stationen rund um den Startplatz als kleine Spielzeug-Haeuser. Jede ist an
-- ihrer Silhouette erkennbar und bewegt sich. "OpensWindow" liest der Client und haengt
-- selbst den Oeffnen-Knopf an.
-- Lokale Achsen je Station: -Z ist vorn (Knopf, Blick zum Startplatz), Haus dahinter.
-- Neon-Teile bleiben <= 3 Studs, sonst macht ArtDirectionService sie matt.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))

local Kit = require(script.Parent:WaitForChild("StationKit"))
local Scenery = require(script.Parent:WaitForChild("SceneryKit"))

local HubBuilder = {}

local RED = Color3.fromRGB(222, 72, 56)
local BRICK = Color3.fromRGB(184, 96, 72)
local PINK = Color3.fromRGB(255, 104, 168)
local PURPLE = Color3.fromRGB(150, 118, 255)
local GOLD = Color3.fromRGB(255, 204, 48)
local SILVER = Color3.fromRGB(205, 215, 232)
local BRONZE = Color3.fromRGB(214, 134, 74)
local FIRE = Color3.fromRGB(255, 150, 30)
local GLOW = Color3.fromRGB(255, 232, 140)
local SMOKE = Color3.fromRGB(225, 228, 238)

-- Deko-Kasten; solid = Wand, gegen die man laufen kann
local function _box(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	solid: boolean?
): Part
	local part = Scenery.deco(parent, name, size, cf, color)
	part.CanCollide = solid == true
	return part
end

-- Zylinder entlang der lokalen X-Achse von cf
local function _cylinder(
	parent: Instance,
	name: string,
	radius: number,
	length: number,
	cf: CFrame,
	color: Color3
): Part
	local part = _box(parent, name, Vector3.new(length, radius * 2, radius * 2), cf, color)
	part.Shape = Enum.PartType.Cylinder
	return part
end

-- Stehende Saeule oder Scheibe, Oberseite auf der lokalen Hoehe "height"
local function _disc(
	parent: Instance,
	name: string,
	radius: number,
	thickness: number,
	cf: CFrame,
	height: number,
	color: Color3
): Part
	local part =
		Scenery.disc(parent, name, radius, thickness, cf.Position, cf.Position.Y + height, color)
	part.CanCollide = false
	return part
end

local function _lamp(
	parent: Instance,
	name: string,
	diameter: number,
	at: CFrame,
	color: Color3
): Part
	local part = Scenery.ball(parent, name, diameter, at.Position, color)
	part.Material = Enum.Material.Neon
	part.CastShadow = false
	return part
end

local function _glow(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3): Part
	local part = _box(parent, name, size, cf, color)
	part.Material = Enum.Material.Neon
	part.CastShadow = false
	return part
end

-- Rechtwinkliges Dreieck (Keil): rechter Winkel bei "mid", Spitzen bei "apex" und "corner"
local function _wedge(
	parent: Instance,
	name: string,
	mid: Vector3,
	apex: Vector3,
	corner: Vector3,
	thickness: number,
	color: Color3
): ()
	local up = apex - mid
	local back = mid - corner
	local part = Instance.new("WedgePart")
	part.Name = name
	part.Size = Vector3.new(thickness, up.Magnitude, back.Magnitude)
	part.CFrame =
		CFrame.fromMatrix((apex + corner) / 2, up.Unit:Cross(back.Unit), up.Unit, back.Unit)
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part:SetAttribute("KeepColor", true)
	part.Parent = parent
end

-- Bewegliche Gruppe: dreht, pendelt oder wippt um "pivot"
local function _group(parent: Instance, name: string, pivot: CFrame): Model
	local model = Instance.new("Model")
	model.Name = name
	model.WorldPivot = pivot
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	model.Parent = parent
	return model
end

-- Satteldach mit Giebeldreieck nach vorn
local function _gableRoof(
	folder: Instance,
	cf: CFrame,
	half: number,
	eave: number,
	rise: number,
	front: number,
	back: number,
	roof: Color3,
	gable: Color3
): ()
	local length = math.sqrt(half * half + rise * rise)
	local angle = math.atan(rise / half)
	for _, side in { -1, 1 } do
		_box(
			folder,
			"Roof",
			Vector3.new(length + 0.4, 0.7, back - front),
			cf
				* CFrame.new(side * half / 2, eave + rise / 2 + 0.3, (front + back) / 2)
				* CFrame.Angles(0, 0, -side * angle),
			roof
		)
		local z = front + 0.6
		_wedge(
			folder,
			"Gable",
			cf:PointToWorldSpace(Vector3.new(0, eave, z)),
			cf:PointToWorldSpace(Vector3.new(0, eave + rise, z)),
			cf:PointToWorldSpace(Vector3.new(side * (half - 0.4), eave, z)),
			0.5,
			gable
		)
	end
	_box(
		folder,
		"Ridge",
		Vector3.new(0.9, 0.7, back - front + 0.4),
		cf * CFrame.new(0, eave + rise + 0.4, (front + back) / 2),
		Kit.LIGHT
	)
end

-- Spielfigur, Blick nach -Z von "base"; arms = Seiten, die einen haengenden Arm bekommen
local function _toy(parent: Instance, base: CFrame, color: Color3, arms: { number }): ()
	for _, side in { -1, 1 } do
		_box(
			parent,
			"Leg",
			Vector3.new(0.7, 1.4, 0.8),
			base * CFrame.new(side * 0.5, 0.7, 0),
			Kit.OUTLINE
		)
		_box(
			parent,
			"Eye",
			Vector3.new(0.35, 0.45, 0.15),
			base * CFrame.new(side * 0.38, 4.3, -0.76),
			Kit.OUTLINE
		)
	end
	_box(parent, "Body", Vector3.new(2, 2, 1.4), base * CFrame.new(0, 2.4, 0), color)
	_box(parent, "Head", Vector3.new(1.7, 1.5, 1.4), base * CFrame.new(0, 4.15, 0), GLOW)
	for _, side in arms do
		_box(
			parent,
			"Arm",
			Vector3.new(0.45, 1.7, 0.55),
			base * CFrame.new(side * 1.25, 2.5, 0),
			color
		)
	end
end

-- Grundplatte mit Blick zum Startplatz; liefert das Teil, an dem Knopf und Schild haengen
-- Zahnrad; die Drehachse ist die lokale X-Achse von "pivot"
local function _gear(folder: Instance, pivot: CFrame, color: Color3, speed: number): ()
	local gear = _group(folder, "Gear", pivot)
	_cylinder(gear, "GearDisc", 1.3, 0.6, pivot, color)
	for i = 0, 3 do
		_box(
			gear,
			"GearTooth",
			Vector3.new(0.45, 3.5, 0.6),
			pivot * CFrame.Angles(i * math.pi / 4, 0, 0),
			color
		)
	end
	_cylinder(gear, "GearPin", 0.45, 0.9, pivot, Kit.OUTLINE)
	Scenery.spin(gear, Vector3.new(speed, 0, 0))
end

-- Rueckseite einer Station: Fenster mit Markise, Zahnrad, Faesser und Kisten,
-- damit man von hinten nicht auf eine nackte Platte schaut
local function _backside(folder: Instance, cf: CFrame, z: number, width: number, accent: Color3): ()
	local half = width / 2
	_box(
		folder,
		"WindowFrame",
		Vector3.new(3.6, 3, 0.3),
		cf * CFrame.new(0, 3.6, z + 0.15),
		Kit.OUTLINE
	)
	_glow(folder, "WindowPane", Vector3.new(3, 2.4, 0.2), cf * CFrame.new(0, 3.6, z + 0.3), GLOW)
	_box(
		folder,
		"WindowBar",
		Vector3.new(0.25, 2.4, 0.2),
		cf * CFrame.new(0, 3.6, z + 0.45),
		Kit.OUTLINE
	)
	_box(
		folder,
		"WindowBar",
		Vector3.new(3, 0.25, 0.2),
		cf * CFrame.new(0, 3.6, z + 0.45),
		Kit.OUTLINE
	)
	for i = -2, 2 do
		_box(
			folder,
			"Awning",
			Vector3.new(0.9, 0.3, 1.6),
			cf * CFrame.new(i * 0.9, 5.4, z + 0.7) * CFrame.Angles(math.rad(28), 0, 0),
			if i % 2 == 0 then accent else Kit.LIGHT
		)
	end

	_gear(
		folder,
		cf * CFrame.new(half - 2.2, 4.4, z + 0.45) * CFrame.Angles(0, math.pi / 2, 0),
		accent,
		40
	)

	for index, x in { -half + 1.4, -half + 3.3 } do
		local height = if index == 1 then 2.8 else 2.2
		local at = cf * CFrame.new(x, 0, z + 1.2)
		_disc(folder, "Barrel", 0.9, height, at, 0.4 + height, accent)
		_disc(folder, "BarrelRim", 1, 0.25, at, 0.4 + height, Kit.OUTLINE)
		_disc(folder, "BarrelRim", 1, 0.25, at, 0.4 + height / 2, Kit.OUTLINE)
	end
	local crate = cf * CFrame.new(half - 2, 0, z + 1.2)
	_box(folder, "Crate", Vector3.new(2, 1.8, 1.8), crate * CFrame.new(0, 1.3, 0), Kit.WOOD)
	_box(
		folder,
		"CrateBand",
		Vector3.new(2.1, 0.35, 1.9),
		crate * CFrame.new(0, 1.3, 0),
		Kit.OUTLINE
	)
	_box(
		folder,
		"Crate",
		Vector3.new(1.3, 1.2, 1.3),
		crate * CFrame.new(0.1, 2.8, 0) * CFrame.Angles(0, math.rad(20), 0),
		GOLD
	)
end

local function _station(
	island: Folder,
	name: string,
	position: Vector3,
	color: Color3,
	text: string,
	window: string?,
	icon: string?
): (Folder, CFrame)
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = island

	local facing = CFrame.lookAt(position, Vector3.new(0, position.Y, 100))
	Scenery.disc(folder, "Base", 8, 0.4, position, position.Y + 0.4, color)

	local pad =
		Kit.part(folder, "StationPad", Vector3.new(4, 1, 4), facing * CFrame.new(0, 3, -5), color)
	pad.Transparency = 1
	pad.CanCollide = false
	pad.CanQuery = false
	if window then
		pad:SetAttribute("OpensWindow", window)
		pad:SetAttribute("StationTitle", text)
	end
	Kit.sign(pad, text, color, 12, 70, icon)

	return folder, facing
end

-- Schmiede: Satteldach, hoher Schornstein mit Rauch, Glutofen, Amboss, Roboter-Schmied
local function _forge(island: Folder, at: Vector3): ()
	local folder, cf = _station(island, "Forge", at, Kit.ORANGE, "SCHMIEDE", "Shop", "CutterPower")
	local function box(
		name: string,
		size: Vector3,
		offset: CFrame,
		color: Color3,
		solid: boolean?
	): Part
		return _box(folder, name, size, cf * offset, color, solid)
	end

	box("BackWall", Vector3.new(12, 7, 0.8), CFrame.new(0, 3.9, 6), BRICK, true)
	_backside(folder, cf, 6.4, 12, Kit.ORANGE)
	for _, side in { -1, 1 } do
		box("Post", Vector3.new(0.9, 7, 0.9), CFrame.new(side * 6, 3.9, 0), Kit.WOOD, true)
		box("Beam", Vector3.new(0.7, 0.7, 6.4), CFrame.new(side * 6, 7.1, 3), Kit.WOOD)
	end
	_gableRoof(folder, cf, 7, 7.4, 3.6, -0.6, 7, RED, Kit.ORANGE)

	box("Chimney", Vector3.new(2.2, 8.6, 2.2), CFrame.new(-4, 9.7, 4.5), BRICK)
	box("ChimneyCap", Vector3.new(3, 0.8, 3), CFrame.new(-4, 14.3, 4.5), Kit.OUTLINE)
	for i = 0, 2 do
		local puff = Scenery.ball(
			folder,
			"Smoke",
			1.3 + i * 0.35,
			cf:PointToWorldSpace(Vector3.new(-4 + i * 0.25, 15.2, 4.5)),
			SMOKE
		)
		puff.Transparency = 0.2
		puff.CastShadow = false
		puff:SetAttribute("SchwebtGewollt", true) -- Rauch steigt aus dem Schornstein
		Scenery.ride(puff, Vector3.new(0.8, 3.2, 0), 2.7, i / 3)
	end

	box("Oven", Vector3.new(4.6, 4.6, 3), CFrame.new(-3.4, 2.7, 4), Kit.METAL, true)
	box("OvenTop", Vector3.new(5, 0.6, 3.4), CFrame.new(-3.4, 5.3, 4), Kit.OUTLINE)
	box("OvenMouth", Vector3.new(3.4, 2.8, 0.3), CFrame.new(-3.4, 2.4, 2.4), Kit.OUTLINE)
	_glow(folder, "Embers", Vector3.new(2.8, 1.2, 0.3), cf * CFrame.new(-3.4, 1.8, 2.2), RED)
	for i, x in { -4.1, -3.4, -2.7 } do
		local flame =
			_lamp(folder, "Flame", if i == 2 then 1.3 else 0.9, cf * CFrame.new(x, 2.6, 2.2), FIRE)
		Scenery.bob(flame, 0.3, 0.45 + i * 0.13)
	end

	box("AnvilFoot", Vector3.new(2.2, 0.6, 1.8), CFrame.new(1.4, 0.7, 0), Kit.OUTLINE, true)
	box("AnvilWaist", Vector3.new(1.1, 0.8, 1), CFrame.new(1.4, 1.4, 0), Kit.OUTLINE)
	box("AnvilTop", Vector3.new(3, 0.8, 1.7), CFrame.new(1.4, 2.2, 0), Kit.METAL, true)
	box("AnvilHorn", Vector3.new(1.2, 0.5, 0.9), CFrame.new(-0.7, 2.3, 0), Kit.METAL)
	_lamp(folder, "HotIron", 0.8, cf * CFrame.new(1.4, 2.6, 0), FIRE)

	local smith = cf * CFrame.new(4.6, 0.4, 1) * CFrame.Angles(0, math.pi / 2, 0)
	-- der hintere Arm haengt ruhig, der vordere ist der Hammer
	_toy(folder, smith, Kit.BLUE, { -1 })
	_lamp(folder, "Antenna", 0.7, smith * CFrame.new(0, 5.2, 0), RED)
	local hinge = cf * CFrame.new(4.6, 3.6, -0.25)
	local hammer = _group(folder, "Hammer", hinge)
	local raised = hinge * CFrame.Angles(0, 0, math.rad(-35))
	_box(
		hammer,
		"HammerHandle",
		Vector3.new(3.4, 0.45, 0.45),
		raised * CFrame.new(-1.6, 0, 0),
		Kit.WOOD
	)
	_box(
		hammer,
		"HammerHead",
		Vector3.new(1.3, 1.8, 1.4),
		raised * CFrame.new(-3.2, 0, 0),
		Kit.OUTLINE
	)
	Scenery.swing(hammer, Vector3.new(0, 0, 38), 1.1)

	_lamp(folder, "Lantern", 1.1, cf * CFrame.new(-6, 6, -0.8), GLOW)
end

-- Hangar: runde Halle, Landeplatz, schwebende Drohne, drehende Radarschuessel
local function _droneGarage(island: Folder, at: Vector3): ()
	local folder, cf =
		_station(island, "DroneGarage", at, Kit.BLUE, "DROHNEN", "DroneFusion", "Drone")

	local radius, springLine, segments = 6.8, 2.2, 9
	local width = 2 * radius * math.sin(math.pi / segments / 2) + 0.35
	for i = 1, segments do
		local angle = (i - 0.5) / segments * math.pi
		local turn = CFrame.new(math.cos(angle) * radius, springLine + math.sin(angle) * radius, 0)
			* CFrame.Angles(0, 0, angle + math.pi / 2)
		_box(
			folder,
			"Vault",
			Vector3.new(width, 0.6, 6.4),
			cf * CFrame.new(0, 0, 3.6) * turn,
			Kit.BLUE
		)
		_box(
			folder,
			"ArchTrim",
			Vector3.new(width + 0.1, 1, 0.8),
			cf * CFrame.new(0, 0, 0.2) * turn,
			if i % 2 == 0 then Kit.LIGHT else Kit.ORANGE
		)
	end
	for _, side in { -1, 1 } do
		_box(
			folder,
			"SideWall",
			Vector3.new(0.8, springLine, 6.8),
			cf * CFrame.new(side * radius, springLine / 2 + 0.4, 3.3),
			Kit.LIGHT,
			true
		)
		_lamp(folder, "DoorLamp", 1, cf * CFrame.new(side * radius, 3.4, -0.4), GLOW)
	end
	-- runde Rueckwand, die untere Haelfte steckt im Boden
	_cylinder(
		folder,
		"BackWall",
		radius - 0.2,
		0.5,
		cf * CFrame.new(0, springLine, 6.4) * CFrame.Angles(0, math.pi / 2, 0),
		Kit.METAL
	)

	_backside(folder, cf, 6.65, 11, Kit.ORANGE)
	local landing = cf * CFrame.new(0, 0, 1.6)
	_disc(folder, "LandingRing", 3.4, 0.2, landing, 0.55, GOLD)
	_disc(folder, "LandingPad", 2.8, 0.2, landing, 0.65, Kit.OUTLINE)
	_box(folder, "LandingMark", Vector3.new(3, 0.1, 0.6), landing * CFrame.new(0, 0.72, 0), GOLD)
	for _, x in { -3.2, 3.2 } do
		for _, z in { -2.2, 2.2 } do
			_lamp(folder, "PadLight", 0.6, landing * CFrame.new(x, 0.8, z), Kit.MONEY)
		end
	end

	-- Rotoren stehen still in der Hoehe (drehen), der Rumpf wippt darunter leicht
	local center = landing * CFrame.new(0, 4.4, 0)
	-- Ladesaeule: daran haengt die Drohne sichtbar
	_box(
		folder,
		"ChargingPost",
		Vector3.new(0.4, 3, 0.4),
		landing * CFrame.new(0, 2.1, 0),
		Kit.OUTLINE
	)
	local drone = _group(folder, "Drone", center)
	Scenery.ball(drone, "DroneBody", 2.4, center.Position, Kit.LIGHT)
	_lamp(drone, "DroneEye", 0.9, center * CFrame.new(0, 0, -1.1), RED)
	for _, turn in { 45, -45 } do
		_box(
			drone,
			"DroneArm",
			Vector3.new(5.4, 0.4, 0.5),
			center * CFrame.Angles(0, math.rad(turn), 0),
			Kit.OUTLINE
		)
	end
	for i, offset in
		{
			Vector3.new(-1.9, 0, -1.9),
			Vector3.new(1.9, 0, -1.9),
			Vector3.new(-1.9, 0, 1.9),
			Vector3.new(1.9, 0, 1.9),
		}
	do
		_box(
			drone,
			"Motor",
			Vector3.new(0.6, 1.2, 0.6),
			center * CFrame.new(offset) * CFrame.new(0, 0.5, 0),
			Kit.ORANGE
		)
		local rotor = _box(
			folder,
			"Rotor",
			Vector3.new(2.6, 0.15, 0.45),
			center * CFrame.new(offset) * CFrame.new(0, 1, 0),
			Kit.OUTLINE
		)
		Scenery.spin(rotor, Vector3.new(0, if i % 2 == 0 then 540 else -540, 0))
	end
	Scenery.bob(drone, 0.3, 2)

	local mast = cf * CFrame.new(0, 0, 3.6)
	_disc(folder, "RadarMast", 0.45, 2.4, mast, 11.4, Kit.METAL)
	local top = mast * CFrame.new(0, 12.4, 0)
	local radar = _group(folder, "Radar", top)
	local tilted = top * CFrame.Angles(math.rad(20), 0, 0)
	local aim = CFrame.Angles(0, math.pi / 2, 0)
	_cylinder(radar, "Dish", 2.4, 0.5, tilted * aim, Kit.LIGHT)
	_cylinder(radar, "DishCore", 1.3, 0.7, tilted * aim, Kit.ORANGE)
	_box(radar, "Feed", Vector3.new(0.25, 0.25, 1.8), tilted * CFrame.new(0, 0, -1), Kit.OUTLINE)
	_lamp(radar, "FeedTip", 0.7, tilted * CFrame.new(0, 0, -1.9), RED)
	Scenery.spin(radar, Vector3.new(0, 80, 0))
end

-- Fuenfzackiger Stern, dreht sich um sich selbst
local function _star(folder: Instance, center: CFrame): ()
	local star = _group(folder, "GoldStar", center)
	_cylinder(star, "StarCore", 1.1, 0.8, center * CFrame.Angles(0, math.pi / 2, 0), GOLD)
	for i = 0, 4 do
		local spike = center * CFrame.Angles(0, 0, i * math.pi * 2 / 5)
		local mid = spike:PointToWorldSpace(Vector3.new(0, 0.85, 0))
		local tip = spike:PointToWorldSpace(Vector3.new(0, 3, 0))
		for _, side in { -0.8, 0.8 } do
			local corner = spike:PointToWorldSpace(Vector3.new(side, 0.85, 0))
			_wedge(star, "StarSpike", mid, tip, corner, 0.6, GOLD)
		end
	end
	Scenery.spin(star, Vector3.new(0, 70, 0))
end

local function _trophy(folder: Instance, base: CFrame, color: Color3, speed: number): ()
	local cup = _group(folder, "Trophy", base)
	_box(cup, "CupFoot", Vector3.new(1.2, 0.4, 1.2), base * CFrame.new(0, 0.2, 0), Kit.OUTLINE)
	_box(cup, "CupStem", Vector3.new(0.45, 0.8, 0.45), base * CFrame.new(0, 0.8, 0), color)
	_box(cup, "CupBowl", Vector3.new(1.6, 1.4, 1.2), base * CFrame.new(0, 1.9, 0), color)
	_box(cup, "CupRim", Vector3.new(2, 0.35, 1.5), base * CFrame.new(0, 2.75, 0), color)
	for _, side in { -1, 1 } do
		_box(cup, "CupHandle", Vector3.new(0.3, 1, 0.3), base * CFrame.new(side * 1.2, 2, 0), color)
		_box(
			cup,
			"CupGrip",
			Vector3.new(0.5, 0.3, 0.3),
			base * CFrame.new(side * 0.95, 1.6, 0),
			color
		)
	end
	Scenery.spin(cup, Vector3.new(0, speed, 0))
end

-- Museum: Saeulen, Dreiecksgiebel, Goldstern, Pokale auf Sockeln
local function _collection(island: Folder, at: Vector3): ()
	local folder, cf = _station(island, "Collection", at, Kit.WOOD, "SAMMLUNG", "Index", "Index")
	local function box(
		name: string,
		size: Vector3,
		offset: CFrame,
		color: Color3,
		solid: boolean?
	): Part
		return _box(folder, name, size, cf * offset, color, solid)
	end

	box("Floor", Vector3.new(15, 0.4, 7), CFrame.new(0, 0.6, 3), Kit.LIGHT, true)
	box("BackWall", Vector3.new(14, 7.2, 0.8), CFrame.new(0, 4.4, 6), PURPLE, true)
	_backside(folder, cf, 6.4, 14, GOLD)
	for _, x in { -6.6, -2.3, 2.3, 6.6 } do
		local column = cf * CFrame.new(x, 0, 0.4)
		box("ColumnFoot", Vector3.new(1.6, 0.5, 1.6), CFrame.new(x, 1.05, 0.4), Kit.METAL)
		_disc(folder, "Column", 0.6, 6.2, column, 7.5, Kit.LIGHT)
		box("ColumnCap", Vector3.new(1.6, 0.5, 1.6), CFrame.new(x, 7.75, 0.4), Kit.METAL)
	end
	box("Lintel", Vector3.new(15, 1, 7), CFrame.new(0, 8.5, 3), Kit.LIGHT)
	_gableRoof(folder, cf, 7.5, 9, 2.8, -0.6, 6.6, BRICK, GOLD)
	_star(folder, cf * CFrame.new(0, 14.8, 0.2))

	for i, x in { -4.4, 0, 4.4 } do
		local height = if i == 2 then 2.4 else 1.7
		box(
			"Pedestal",
			Vector3.new(2.2, height, 2.2),
			CFrame.new(x, 0.8 + height / 2, 2.2),
			RED,
			true
		)
		_trophy(
			folder,
			cf * CFrame.new(x, 0.8 + height, 2.2),
			if i == 2 then GOLD elseif i == 1 then SILVER else BRONZE,
			if i == 2 then 90 else 60
		)
	end
	for _, side in { -1, 1 } do
		_lamp(folder, "EntryLamp", 1.1, cf * CFrame.new(side * 6.6, 6.2, -0.4), GLOW)
	end
end

local function _balloon(folder: Instance, at: CFrame, color: Color3, seconds: number): ()
	local balloon = _group(folder, "Balloon", at)
	Scenery.ball(balloon, "BalloonSkin", 2.4, at.Position, color)
	_box(balloon, "BalloonKnot", Vector3.new(0.5, 0.5, 0.5), at * CFrame.new(0, -1.3, 0), color)
	-- Die Schnur reicht bis zum Boden, der Ballon ist angebunden
	-- etwas in den Boden, damit sie auch beim Wippen unten bleibt
	local length = math.max(1, at.Position.Y - 0.7 - TitanConfig.ISLAND_TOP)
	_box(
		balloon,
		"BalloonString",
		Vector3.new(0.15, length, 0.15),
		at * CFrame.new(0, -1.4 - length / 2, 0),
		Kit.OUTLINE
	)
	Scenery.bob(balloon, 0.6, seconds)
end

-- Party-Pavillon: gestreiftes Kegeldach, zwei Figuren, wippende Ballons
local function _friends(island: Folder, at: Vector3): ()
	local folder, cf = _station(island, "Friends", at, Kit.LIGHT, "FREUNDE", "Invite", "Invite")
	local round = cf * CFrame.new(0, 0, 1.2)
	_disc(folder, "DanceFloor", 5.8, 0.2, round, 0.55, PURPLE)

	local sides = 8
	local apex = round:PointToWorldSpace(Vector3.new(0, 13, 0))
	local function rim(angle: number, radius: number, height: number): Vector3
		return round:PointToWorldSpace(
			Vector3.new(math.sin(angle) * radius, height, -math.cos(angle) * radius)
		)
	end
	for i = 0, sides - 1 do
		local from = (i - 0.5) / sides * math.pi * 2
		local to = (i + 0.5) / sides * math.pi * 2
		local left = rim(from, 6.4, 7.4)
		local right = rim(to, 6.4, 7.4)
		local mid = (left + right) / 2
		local color = if i % 2 == 0 then PINK else Kit.LIGHT
		_wedge(folder, "TentRoof", mid, apex, left, 0.35, color)
		_wedge(folder, "TentRoof", mid, apex, right, 0.35, color)
		_box(
			folder,
			"TentBrim",
			Vector3.new((right - left).Magnitude, 0.8, 0.4),
			CFrame.lookAt(mid, Vector3.new(apex.X, mid.Y, apex.Z)),
			if i % 2 == 0 then Kit.LIGHT else PINK
		)
		-- Pfosten an den Ecken, vorn bleibt der Eingang frei
		if i > 1 then
			local foot = CFrame.new(rim(from, 5.6, 0))
			_disc(folder, "Post", 0.35, 7, foot, 7.4, GOLD)
		end
		_lamp(folder, "Garland", 0.7, CFrame.new(rim(from, 6.4, 6.7)), GLOW)
	end
	_lamp(folder, "TentTip", 1.4, round * CFrame.new(0, 13.5, 0), GOLD)

	_toy(folder, round * CFrame.new(-2.2, 0.55, 0.4), Kit.BLUE, { -1, 1 })
	local guest = round * CFrame.new(2.2, 0.55, 0.4)
	_toy(folder, guest, Kit.MONEY, { -1 })
	local shoulder = guest * CFrame.new(1.25, 3.2, 0)
	local wave = _group(folder, "WaveArm", shoulder)
	_box(
		wave,
		"Arm",
		Vector3.new(0.45, 1.8, 0.55),
		shoulder * CFrame.new(0.5, 0.7, 0) * CFrame.Angles(0, 0, math.rad(-35)),
		Kit.MONEY
	)
	Scenery.swing(wave, Vector3.new(0, 0, 28), 0.9)

	_balloon(folder, cf * CFrame.new(-7.2, 7.4, -2.5), RED, 2.6)
	_balloon(folder, cf * CFrame.new(7.2, 8.2, -2.5), Kit.BLUE, 3.1)
	_balloon(folder, cf * CFrame.new(7.2, 5.4, -0.6), GOLD, 2.3)
end

-- Holzkatapult mit Raedern, Schaufel und Fahne; die Schaufel liegt im Startfeld
local function _catapult(island: Folder, at: Vector3, onTouch: (BasePart) -> ()): ()
	local folder = Instance.new("Folder")
	folder.Name = "Catapult"
	folder.Parent = island

	Scenery.disc(folder, "Base", 7, 1, at, at.Y + 1, Kit.BLUE)
	local cf = CFrame.lookAt(at, Vector3.new(0, at.Y, 0))
	local function box(name: string, size: Vector3, offset: CFrame, color: Color3): Part
		return _box(folder, name, size, cf * offset, color)
	end

	for _, side in { -1, 1 } do
		box("Rail", Vector3.new(1, 1, 10), CFrame.new(side * 3, 2.3, 0), Kit.WOOD)
		for _, z in { -3.6, 3.6 } do
			local hub = cf * CFrame.new(side * 4.1, 2.6, z)
			_cylinder(folder, "Wheel", 1.6, 0.9, hub, BRICK)
			_cylinder(folder, "Hub", 0.6, 1.3, hub, GOLD)
		end
		box("Upright", Vector3.new(0.9, 5.6, 0.9), CFrame.new(side * 3, 5.4, -1.8), Kit.WOOD)
		box(
			"Brace",
			Vector3.new(0.7, 5.4, 0.7),
			CFrame.new(side * 3, 4.6, -3.2) * CFrame.Angles(math.rad(32), 0, 0),
			Kit.WOOD
		)
		_lamp(folder, "Beacon", 1, cf * CFrame.new(side * 3, 8.6, -1.8), GLOW)
	end
	for _, z in { -4.6, 4.6 } do
		box("CrossBeam", Vector3.new(7, 0.8, 0.8), CFrame.new(0, 2.3, z), Kit.WOOD)
	end
	box("StopBar", Vector3.new(7, 1.2, 1.2), CFrame.new(0, 7.4, -1.8), RED)
	_cylinder(folder, "Axle", 0.6, 7.4, cf * CFrame.new(0, 4.4, -1.8), Kit.METAL)

	local hinge = cf * CFrame.new(0, 4.4, -1.8)
	local arm = _group(folder, "ThrowArm", hinge)
	local slope = math.atan(1.8 / 5)
	_box(
		arm,
		"Arm",
		Vector3.new(1.1, 0.9, 7.6),
		hinge * CFrame.Angles(slope, 0, 0) * CFrame.new(0, 0, 1.8),
		Kit.WOOD
	)
	_box(
		arm,
		"CounterWeight",
		Vector3.new(2.2, 2, 1.8),
		hinge * CFrame.Angles(slope, 0, 0) * CFrame.new(0, 0, -2.4),
		Kit.METAL
	)
	local bucket = cf * CFrame.new(0, 2.4, 3.6)
	_box(arm, "BucketFloor", Vector3.new(4, 0.5, 3.4), bucket, Kit.OUTLINE)
	for _, side in { -1, 1 } do
		_box(
			arm,
			"BucketSide",
			Vector3.new(0.5, 1.6, 3.4),
			bucket * CFrame.new(side * 2, 0.7, 0),
			RED
		)
	end
	_box(arm, "BucketBack", Vector3.new(4.5, 2, 0.5), bucket * CFrame.new(0, 0.9, 1.8), RED)
	Scenery.swing(arm, Vector3.new(5, 0, 0), 2.4)

	box("FlagPole", Vector3.new(0.4, 5, 0.4), CFrame.new(3, 10.6, -1.8), Kit.METAL)
	local mount = cf * CFrame.new(3, 12, -1.8)
	local flag = _group(folder, "Flag", mount)
	_box(flag, "FlagCloth", Vector3.new(3.4, 2, 0.25), mount * CFrame.new(1.9, 0, 0), Kit.ORANGE)
	_box(flag, "FlagStripe", Vector3.new(3.4, 0.6, 0.35), mount * CFrame.new(1.9, 0, 0), GOLD)
	Scenery.swing(flag, Vector3.new(0, 28, 0), 1.4)

	local pad =
		Kit.part(folder, "LaunchPad", Vector3.new(8, 4, 8), cf * CFrame.new(0, 3, -1), Kit.BLUE)
	pad.Transparency = 1
	pad.CanCollide = false
	pad.CanQuery = false
	pad.Touched:Connect(onTouch)
	Kit.sign(pad, "KATAPULT", Kit.BLUE, 7, 90, "Phan_Cooldown")
end

-- Grosse drehende Muenze mit Dollar-Zeichen
local function _coin(folder: Instance, center: CFrame): ()
	local coin = _group(folder, "Coin", center)
	_cylinder(coin, "CoinRim", 1.9, 0.5, center, GOLD)
	_cylinder(coin, "CoinFace", 1.45, 0.65, center, GLOW)
	local function stroke(size: Vector2, y: number, z: number): ()
		_box(
			coin,
			"CoinMark",
			Vector3.new(0.8, size.Y, size.X),
			center * CFrame.new(0, y, z),
			Kit.MONEY
		)
	end
	for _, y in { -0.65, 0, 0.65 } do
		stroke(Vector2.new(1.2, 0.3), y, 0)
	end
	stroke(Vector2.new(0.3, 0.65), 0.33, -0.45)
	stroke(Vector2.new(0.3, 0.65), -0.33, 0.45)
	stroke(Vector2.new(0.25, 2.3), 0, 0)
	Scenery.spin(coin, Vector3.new(0, 90, 0))
end

-- Marktstand um den Verkaufstrichter (IslandBuilder), dahinter Band und Schrottpresse.
-- "Hinten" ist die Seite, die von x = 0 weg zeigt.
function HubBuilder.buildSellShop(island: Folder, center: Vector3, top: number): ()
	local folder = Instance.new("Folder")
	folder.Name = "SellShop"
	folder.Parent = island

	local away = if center.X >= 0 then 1 else -1
	local ground = Vector3.new(center.X, top, center.Z)
	local cf = CFrame.lookAt(ground, ground - Vector3.new(away, 0, 0))
	if AssetRegistry.has("GEB_verkaufsstand") then
		AssetRegistry.cloneVisual("GEB_verkaufsstand", cf * CFrame.new(0, 0, -7), folder, {
			anchored = true,
			canCollide = false,
			alignBottom = true,
			skipPbrAutoMap = true,
			maxExtent = 18,
		})
	end
	local function box(
		name: string,
		size: Vector3,
		offset: CFrame,
		color: Color3,
		solid: boolean?
	): Part
		return _box(folder, name, size, cf * offset, color, solid)
	end

	for _, x in { -10, 10 } do
		for _, z in { -10, 10 } do
			-- nicht fest: sonst haengt die Kamera beim Verkaufen in den Pfosten
			box("Post", Vector3.new(1.1, 12.4, 1.1), CFrame.new(x, 6.2, z), Kit.WOOD)
			local stop =
				box("PostStop", Vector3.new(1.1, 12.4, 1.1), CFrame.new(x, 6.2, z), Kit.WOOD, true)
			stop.Transparency = 1
			stop.CanQuery = false
			-- glatt statt leuchtend: die Neonkugeln blendeten beim Verkaufen
			local lamp =
				_lamp(folder, "PostLamp", 1, cf * CFrame.new(x * 1.09, 11.2, z * 1.09), GLOW)
			lamp.Material = Enum.Material.SmoothPlastic
		end
	end

	-- Markise: acht Streifen, Unterkante an der Traufe gut 12 Studs hoch
	local half, eave, rise = 11, 12.6, 1.8
	local length = math.sqrt(half * half + rise * rise)
	local angle = math.atan(rise / half)
	for i = 1, 8 do
		local x = -half + (i - 0.5) * half / 4
		local color = if i % 2 == 0 then Kit.LIGHT else Kit.MONEY:Lerp(Color3.new(0, 0, 0), 0.2)
		for _, side in { -1, 1 } do
			box(
				"Awning",
				Vector3.new(half / 4, 0.5, length),
				CFrame.new(x, eave + rise / 2, side * half / 2) * CFrame.Angles(side * angle, 0, 0),
				color
			)
			_cylinder(
				folder,
				"Scallop",
				half / 8,
				0.4,
				cf * CFrame.new(x, eave - 0.1, side * half) * CFrame.Angles(0, math.pi / 2, 0),
				color
			)
		end
	end

	box("CoinStem", Vector3.new(0.6, 1.2, 0.6), CFrame.new(0, eave + rise + 0.6, 0), Kit.METAL)
	_coin(folder, cf * CFrame.new(0, 16.6, 0))

	-- Foerderband vom Trichter zur Presse
	box("Belt", Vector3.new(4, 0.5, 4.6), CFrame.new(0, 2, 9.8), Kit.OUTLINE, true)
	for _, x in { -2.2, 2.2 } do
		box("BeltRail", Vector3.new(0.4, 0.8, 4.6), CFrame.new(x, 2.3, 9.8), GOLD)
		box("BeltLeg", Vector3.new(0.5, 1.8, 0.5), CFrame.new(x * 0.8, 0.9, 8.2), Kit.METAL)
	end
	_cylinder(folder, "BeltRoller", 0.5, 4.2, cf * CFrame.new(0, 1.9, 7.6), Kit.METAL)
	local travel = cf:VectorToWorldSpace(Vector3.new(0, 0, 3.8))
	for i, color in { Kit.ORANGE, Kit.BLUE, SILVER } do
		local scrap = box(
			"Scrap",
			Vector3.new(1.2, 0.9, 1),
			CFrame.new((i - 2) * 0.6, 2.7, 8) * CFrame.Angles(0, i * 0.7, 0),
			color
		)
		Scenery.ride(scrap, travel, 2.4, i / 3)
	end

	box("Crusher", Vector3.new(7, 8, 3.6), CFrame.new(0, 4, 13.8), RED, true)
	box("CrusherMouth", Vector3.new(4.6, 2.4, 0.3), CFrame.new(0, 2.9, 11.95), Kit.OUTLINE)
	box("CrusherCap", Vector3.new(7.8, 0.8, 4.4), CFrame.new(0, 8.4, 13.8), Kit.METAL)
	_lamp(folder, "CrusherLamp", 1.3, cf * CFrame.new(0, 9.4, 13.8), FIRE)

	local forward = CFrame.Angles(0, math.pi / 2, 0)
	_gear(folder, cf * CFrame.new(-1.7, 6, 11.7) * forward, GOLD, 100)
	_gear(folder, cf * CFrame.new(1.7, 6, 11.7) * forward, Kit.METAL, -100)
	-- drittes Zahnrad auf der Seite zum Startplatz (+Z der Welt)
	_gear(folder, cf * CFrame.new(-away * 3.8, 5, 13.8), GOLD, 70)
end

function HubBuilder.build(island: Folder, top: number, onCatapultTouch: (BasePart) -> ()): ()
	_forge(island, Vector3.new(-30, top, 68))
	_droneGarage(island, Vector3.new(40, top, 98))
	_collection(island, Vector3.new(-30, top, 120))
	_friends(island, Vector3.new(28, top, 128))
	_catapult(island, Vector3.new(-20, top, 48), onCatapultTouch)
end

return HubBuilder
