--!strict
-- Neues Aussehen des Titans (Meshes aus tools/titan/titan_mk1.py, Vorlagen in ReplicatedStorage.Assets).
-- Nur Optik: Trefferflaechen, Lebenspunkte und Werte bleiben in TitanSpawnerService/TitanConfig.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local TitanConfig = require(
	ReplicatedStorage:WaitForChild("Shared"):WaitForChild("config"):WaitForChild("TitanConfig")
)

local TitanVisuals = {}

local VISUAL_NAME = "BreakGroupVisual"
local DEBRIS_MAX_EXTENT = 4.2
local KRAKE_DEBRIS_MAX_EXTENT = 6 -- Fangarme schrumpfen sonst zu Kruemeln

type Slot = { center: Vector3, width: number, rig: string }

-- Mitte und Breite je Modul relativ zur Grubenmitte (Ausgabe von titan_mk1.py)
local SLOTS: { [string]: Slot } = {
	Head = { center = Vector3.new(0, 19.074, 0.669), width = 8.94, rig = "Head" },
	Chest = { center = Vector3.new(0, 11.3, -0.134), width = 23.856, rig = "Torso" },
	Pelvis = { center = Vector3.new(0, 5.938, 0.675), width = 14.6, rig = "Static" },
	LegCore_L = { center = Vector3.new(-6.2, 3.1, 1.0), width = 5.0, rig = "LeftLeg" },
	LegCore_R = { center = Vector3.new(6.2, 3.1, 1.0), width = 5.0, rig = "RightLeg" },
	RibPlate_FL = { center = Vector3.new(-3.952, 9.789, 4.305), width = 4.889, rig = "Static" },
	RibPlate_FR = { center = Vector3.new(3.952, 9.789, 4.305), width = 4.889, rig = "Static" },
	ShoulderPod_L = { center = Vector3.new(-9.784, 13.85, 0.275), width = 5.833, rig = "Static" },
	ShoulderPod_R = { center = Vector3.new(9.784, 13.85, 0.275), width = 5.833, rig = "Static" },
	Forearm_L = { center = Vector3.new(-10.737, 5.172, 1.2), width = 3.926, rig = "Static" },
	Forearm_R = { center = Vector3.new(10.737, 5.172, 1.2), width = 3.926, rig = "Static" },
	KneeCoil_L = { center = Vector3.new(-6, 4, -2.2), width = 3.2, rig = "Static" },
	KneeCoil_R = { center = Vector3.new(6, 4, -2.2), width = 3.2, rig = "Static" },
	LegArmor_L = { center = Vector3.new(-6, 4.448, 2.421), width = 4.05, rig = "Static" },
	LegArmor_R = { center = Vector3.new(6, 4.448, 2.421), width = 4.05, rig = "Static" },
	FuelTank_BL = { center = Vector3.new(-3.6, 10, -5), width = 3.644, rig = "Static" },
	FuelTank_BR = { center = Vector3.new(3.6, 10, -5), width = 3.644, rig = "Static" },
	ChestHatch_F = { center = Vector3.new(0, 10.6, 5.375), width = 5.706, rig = "Static" },
	VentModule_T = { center = Vector3.new(0, 15.4, -3.75), width = 6.0, rig = "Static" },
}

-- Zusatzteile ab MK-II (Ausgabe von titan_extras.py). Eigene Tabelle: MK-I braucht sie nicht.
local EXTRA_SLOTS: { [string]: Slot } = {
	GoldWing_L = { center = Vector3.new(-11.843, 15.901, -3.340), width = 11.486, rig = "Static" },
	GoldWing_R = { center = Vector3.new(11.843, 15.901, -3.340), width = 11.486, rig = "Static" },
	ClockGear_B = { center = Vector3.new(0, 11.5, -6), width = 8.5, rig = "Static" },
	HaloCondenser = { center = Vector3.new(0, 23.4, 0), width = 6.48, rig = "Static" },
	DrillPod_L = { center = Vector3.new(-12.459, 5.346, 4), width = 4.119, rig = "Static" },
	DrillPod_R = { center = Vector3.new(12.459, 5.346, 4), width = 4.119, rig = "Static" },
	AbyssalDrum_L = { center = Vector3.new(-8.6, 16.775, -4), width = 5.2, rig = "Static" },
	AbyssalDrum_R = { center = Vector3.new(8.6, 16.775, -4), width = 5.2, rig = "Static" },
	CraneBeacon_T = { center = Vector3.new(0, 22.925, -2.6), width = 6.388, rig = "Static" },
	CoreShield_F = { center = Vector3.new(0, 6.5, 6.825), width = 4.677, rig = "Static" },
	AbyssalFocus_L = { center = Vector3.new(-12.6, 11.385, 4.15), width = 3.86, rig = "Static" },
	AbyssalFocus_R = { center = Vector3.new(12.6, 11.385, 4.15), width = 3.86, rig = "Static" },
	PlasmaConduit_L = { center = Vector3.new(-7.82, 18.15, -4.5), width = 4.84, rig = "Static" },
	PlasmaConduit_R = { center = Vector3.new(7.82, 18.15, -4.5), width = 4.84, rig = "Static" },
	JuggernautChest_C = { center = Vector3.new(0, 7.597, 7.425), width = 8.427, rig = "Static" },
	JuggernautCrown = { center = Vector3.new(0, 22.875, -0.725), width = 9.277, rig = "Static" },
	SolarReactor_L = { center = Vector3.new(-12.905, 11, 3.5), width = 5.01, rig = "Static" },
	SolarReactor_R = { center = Vector3.new(12.905, 11, 3.5), width = 5.01, rig = "Static" },
	SolarWing_L = { center = Vector3.new(-13.644, 16.96, -3.6), width = 13.688, rig = "Static" },
	SolarWing_R = { center = Vector3.new(13.644, 16.96, -3.6), width = 13.688, rig = "Static" },
	SolarAegis_F = { center = Vector3.new(0, 8, 7.3), width = 8.2, rig = "Static" },
	HeliosCrown_T = { center = Vector3.new(0, 21.735, -1.02), width = 9.981, rig = "Static" },
}

-- Rost-Krake (Ausgabe von rostkrake.py). Beide Glieder eines Arms wackeln in derselben Gruppe.
local KRAKE_SLOTS: { [string]: Slot } = {
	KrakeBody = { center = Vector3.new(0, 7.175, 0.011), width = 19, rig = "Static" },
	KrakeHead = { center = Vector3.new(0, 23.027, -0.716), width = 25.6, rig = "Static" },
	KrakeCore = { center = Vector3.new(0, 8.6, 9.01), width = 4.1, rig = "Static" },
	KrakeArm1A = { center = Vector3.new(7.979, 6.969, 7.961), width = 8.495, rig = "KrakeArm1" },
	KrakeArm1B = { center = Vector3.new(14.504, 7.73, 9.936), width = 9.194, rig = "KrakeArm1" },
	KrakeArm2A = { center = Vector3.new(11.894, 7.169, 0.344), width = 8.441, rig = "KrakeArm2" },
	KrakeArm2B = { center = Vector3.new(17.283, 3.754, 0.888), width = 7.651, rig = "KrakeArm2" },
	KrakeArm3A = { center = Vector3.new(9.738, 6.969, -5.701), width = 8.101, rig = "KrakeArm3" },
	KrakeArm3B = { center = Vector3.new(14.515, 5.135, -9.186), width = 7.564, rig = "KrakeArm3" },
	KrakeArm4A = { center = Vector3.new(3.137, 7.08, -11.201), width = 7.045, rig = "KrakeArm4" },
	KrakeArm4B = { center = Vector3.new(5.44, 3.908, -16.339), width = 5.366, rig = "KrakeArm4" },
	KrakeArm5A = { center = Vector3.new(-3.736, 7.1, -11.044), width = 7.983, rig = "KrakeArm5" },
	KrakeArm5B = { center = Vector3.new(-4.935, 3.881, -16.572), width = 4.488, rig = "KrakeArm5" },
	KrakeArm6A = { center = Vector3.new(-9.561, 6.996, -6.216), width = 8.295, rig = "KrakeArm6" },
	KrakeArm6B = { center = Vector3.new(-14.803, 5.132, -8.814), width = 7.974, rig = "KrakeArm6" },
	KrakeArm7A = { center = Vector3.new(-11.85, 7.168, 0.974), width = 8.511, rig = "KrakeArm7" },
	KrakeArm7B = { center = Vector3.new(-17.339, 3.742, 0.88), width = 7.704, rig = "KrakeArm7" },
	KrakeArm8A = { center = Vector3.new(-8.46, 7.003, 7.599), width = 8.912, rig = "KrakeArm8" },
	KrakeArm8B = { center = Vector3.new(-14.412, 7.729, 10.293), width = 9.076, rig = "KrakeArm8" },
}

local FRAME_SLOTS = { "Head", "Chest", "Pelvis", "LegCore_L", "LegCore_R" }
local KRAKE_FRAME_SLOTS = { "KrakeBody", "KrakeHead" }

-- Gerueste, die unter den Meshes unsichtbar werden
local HIDDEN_FRAME = {
	Head = true,
	BackSpine = true,
	TopBridge = true,
	Pelvis = true,
	LeftLegCore = true,
	RightLegCore = true,
}

-- etwas dunkler als im Entwurf, weil Licht und Bloom im Spiel aufhellen
local CREAM = Color3.fromRGB(216, 205, 180)
local NAVY = Color3.fromRGB(74, 82, 102)
local DARK = Color3.fromRGB(44, 48, 58)
local ORANGE = Color3.fromRGB(255, 138, 31)
local GOLD = Color3.fromRGB(224, 168, 60)
local GLOW = Color3.fromRGB(255, 200, 61)
local RAGE = Color3.fromRGB(255, 30, 45)

local function _palette(classDef: TitanConfig.TitanClassDef): { [string]: Color3 }
	if classDef.rig == "Krake" then
		return {
			rost = Color3.fromRGB(226, 104, 30),
			rostdunkel = Color3.fromRGB(176, 70, 30),
			gelb = Color3.fromRGB(240, 190, 30),
			dark = Color3.fromRGB(38, 48, 78),
			stahl = Color3.fromRGB(135, 146, 166),
			weiss = Color3.fromRGB(228, 224, 210),
			glow = GLOW,
		}
	end
	local colors =
		{ cream = CREAM, navy = NAVY, dark = DARK, orange = ORANGE, gold = GOLD, glow = GLOW }
	if classDef.tier >= 2 then
		colors.cream = CREAM:Lerp(classDef.accentColor, 0.28)
		colors.navy = classDef.frameColor:Lerp(NAVY, 0.3)
		colors.orange = classDef.accentColor
		colors.glow = classDef.accentColor
	end
	return colors
end

local function _template(slotName: string): Model?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local found = if assets then assets:FindFirstChild("TitanV2_" .. slotName) else nil
	return if found and found:IsA("Model") then found else nil
end

function TitanVisuals.isAvailable(classDef: TitanConfig.TitanClassDef): boolean
	for name in if classDef.rig == "Krake" then KRAKE_SLOTS else SLOTS do
		if not _template(name) then
			return false
		end
	end
	return true
end

-- Oberflaechendetails (Naehte, Nieten, Zierleisten, Kratzer, Gelenkscheiben, Kolben).
-- Koordinaten relativ zur Grubenmitte wie in titan_mk1.py / titan_extras.py. Budget: <= 160 je Titan.
type Kit = {
	folder: Model,
	origin: Vector3,
	rig: string,
	side: number, -- -1 links, 1 rechts
	colors: { [string]: Color3 },
}

local function _add(kit: Kit, size: Vector3, cf: CFrame, key: string, shape: Enum.PartType?): ()
	local part = Instance.new("Part")
	part.Name = "TitanTrim"
	if shape then
		part.Shape = shape
	end
	part.Size = size
	part.CFrame = CFrame.new(kit.origin) * cf
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part.CastShadow = false
	local color = kit.colors[key]
	if key == "scratch" then
		color = kit.colors.cream:Lerp(kit.colors.dark, 0.45)
	end
	part.Color = color
	part.Material = if key == "glow" then Enum.Material.Neon else Enum.Material.SmoothPlastic
	if key == "glow" then
		part:SetAttribute("GlowColor", color)
	end
	part:SetAttribute("RigGroup", kit.rig)
	part:SetAttribute("KeepColor", true)
	part.Parent = kit.folder
end

local function _box(kit: Kit, size: Vector3, pos: Vector3, key: string): ()
	_add(kit, size, CFrame.new(pos), key, nil)
end

local function _rivet(kit: Kit, pos: Vector3, key: string, diameter: number?): ()
	local d = diameter or 0.34
	_add(kit, Vector3.new(d, d, d), CFrame.new(pos), key, Enum.PartType.Ball)
end

-- Scheibe, deren Achse entlang x, y oder z zeigt
local function _disc(
	kit: Kit,
	diameter: number,
	thickness: number,
	pos: Vector3,
	axis: string,
	key: string
): ()
	local turn = if axis == "y"
		then CFrame.Angles(0, 0, math.pi / 2)
		elseif axis == "z" then CFrame.Angles(0, math.pi / 2, 0)
		else CFrame.identity
	_add(
		kit,
		Vector3.new(thickness, diameter, diameter),
		CFrame.new(pos) * turn,
		key,
		Enum.PartType.Cylinder
	)
end

local function _rod(kit: Kit, from: Vector3, to: Vector3, diameter: number, key: string): ()
	local delta = to - from
	local axis = delta.Unit
	local ref = if math.abs(axis.Z) < 0.9 then Vector3.zAxis else Vector3.xAxis
	local cf = CFrame.fromMatrix(from + delta / 2, axis, ref:Cross(axis).Unit)
	_add(kit, Vector3.new(delta.Magnitude, diameter, diameter), cf, key, Enum.PartType.Cylinder)
end

-- Huelse und Kolbenstange (2 Teile)
local function _piston(kit: Kit, from: Vector3, to: Vector3): ()
	_rod(kit, from, from:Lerp(to, 0.6), 0.62, "dark")
	_rod(kit, from:Lerp(to, 0.45), to, 0.34, "cream")
end

local function _scratch(kit: Kit, frame: CFrame, length: number, degrees: number): ()
	_add(
		kit,
		Vector3.new(length, 0.09, 0.08),
		frame * CFrame.Angles(0, 0, math.rad(degrees)),
		"scratch",
		nil
	)
end

local DETAILS: { [string]: (Kit) -> () } = {}

local function _pair(left: string, right: string, build: (Kit) -> ()): ()
	DETAILS[left] = build
	DETAILS[right] = build
end

-- 10 Teile
function DETAILS.Head(k: Kit): ()
	_box(k, Vector3.new(0.14, 0.1, 3.0), Vector3.new(0, 20.05, 0.2), "dark")
	for _, s in { -1, 1 } do
		_box(k, Vector3.new(0.3, 0.14, 2.6), Vector3.new(1.35 * s, 20.05, 0.2), "orange")
		_rivet(k, Vector3.new(1.6 * s, 18.8, -2.43), "gold")
		-- Ohrlampen: werden in der Wut rot
		_rivet(k, Vector3.new(4.47 * s, 17.4, 0.32), "glow", 0.7)
	end
	_box(k, Vector3.new(4.0, 0.14, 0.14), Vector3.new(0, 17.9, -2.55), "dark")
	_box(k, Vector3.new(0.9, 0.22, 0.14), Vector3.new(0, 19.3, 2.72), "glow")
	_scratch(k, CFrame.new(-1.3, 19.35, 2.76) * CFrame.Angles(math.rad(-7.5), 0, 0), 0.95, 32)
end

-- 25 Teile
function DETAILS.Chest(k: Kit): ()
	_box(k, Vector3.new(9.6, 0.14, 0.1), Vector3.new(0, 13.3, 2.82), "dark")
	_box(k, Vector3.new(5.4, 0.25, 0.16), Vector3.new(0, 14.0, 3.04), "orange")
	_box(k, Vector3.new(0.14, 6.0, 0.1), Vector3.new(0, 10.2, -3.22), "dark")
	for _, s in { -1, 1 } do
		_rivet(k, Vector3.new(5.5 * s, 13.6, 2.8), "gold")
		_rivet(k, Vector3.new(3.9 * s, 13.6, 2.8), "gold")
		_box(k, Vector3.new(0.14, 0.1, 4.0), Vector3.new(2.2 * s, 15.22, -0.1), "dark")
		_rivet(k, Vector3.new(1.2 * s, 12.8, -3.2), "gold")
		-- Warnschlitze: werden in der Wut rot
		_box(k, Vector3.new(1.1, 0.24, 0.14), Vector3.new(4.7 * s, 13.0, 2.79), "glow")
		-- Schulterscheibe mit Nabe
		_disc(k, 1.8, 0.35, Vector3.new(10.4 * s, 10.3, 1.9), "z", "gold")
		_rivet(k, Vector3.new(10.4 * s, 10.3, 2.1), "dark", 0.7)
		-- Ellbogenscheibe mit Nabe
		_disc(k, 1.7, 0.6, Vector3.new(12.15 * s, 9.4, 0.8), "x", "orange")
		_rivet(k, Vector3.new(12.45 * s, 9.4, 0.8), "dark", 0.65)
		_piston(k, Vector3.new(6.0 * s, 12.6, 1.6), Vector3.new(10.0 * s, 10.2, 1.6))
	end
end

-- 12 Teile
function DETAILS.Pelvis(k: Kit): ()
	_box(k, Vector3.new(12.0, 0.14, 0.1), Vector3.new(0, 6.6, 2.72), "dark")
	_box(k, Vector3.new(3.2, 0.14, 0.1), Vector3.new(0, 4.9, 4.02), "dark")
	for _, s in { -1, 1 } do
		-- Hueftscheibe mit Nabe
		_disc(k, 2.4, 0.3, Vector3.new(7.4 * s, 6.2, 0), "x", "gold")
		_rivet(k, Vector3.new(7.55 * s, 6.2, 0), "dark", 0.9)
		_rivet(k, Vector3.new(3.5 * s, 6.1, 3.62), "navy")
		_piston(k, Vector3.new(3.4 * s, 5.4, 0.2), Vector3.new(4.9 * s, 2.4, 0.2))
	end
end

-- 8 Teile je Bein
_pair("LegCore_L", "LegCore_R", function(k: Kit): ()
	local s = k.side
	_disc(k, 2.3, 0.35, Vector3.new(7.55 * s, 6.3, 0), "x", "orange")
	_rivet(k, Vector3.new(7.75 * s, 6.3, 0), "dark", 0.85)
	_disc(k, 3.0, 0.3, Vector3.new(6.0 * s, 2.0, 0), "y", "dark")
	_rivet(k, Vector3.new(4.4 * s, 0.3, 4.3), "gold")
	_rivet(k, Vector3.new(8.0 * s, 0.3, 4.3), "gold")
	_box(k, Vector3.new(0.14, 0.1, 3.2), Vector3.new(7.9 * s, 1.72, 0.6), "dark")
	_piston(k, Vector3.new(7.6 * s, 1.6, -0.9), Vector3.new(7.35 * s, 5.6, -0.6))
end)

-- 5 Teile je Rippe
_pair("RibPlate_FL", "RibPlate_FR", function(k: Kit): ()
	local s = k.side
	local f = CFrame.new(4.0 * s, 10.3, 4.2)
		* CFrame.Angles(0, math.rad(12 * s), 0)
		* CFrame.Angles(0, 0, math.rad(5 * s))
	_rivet(k, f * Vector3.new(1.4 * s, 1.5, 1.08), "navy")
	_rivet(k, f * Vector3.new(1.4 * s, -1.5, 1.08), "navy")
	_rivet(k, f * Vector3.new(-0.2 * s, -1.5, 1.08), "navy")
	_add(k, Vector3.new(3.0, 0.12, 0.08), f * CFrame.new(0, 0.1, 1.12), "dark", nil)
	_scratch(k, f * CFrame.new(0.5 * s, -0.75, 1.12), 1.1, 35 * s)
end)

-- 7 Teile je Schulterpod
_pair("ShoulderPod_L", "ShoulderPod_R", function(k: Kit): ()
	local s = k.side
	local f = CFrame.new(9.6 * s, 13.3, 0) * CFrame.Angles(0, 0, math.rad(-9 * s))
	_add(k, Vector3.new(2.6, 0.22, 0.16), f * CFrame.new(0, -0.55, 2.55), "orange", nil)
	_rivet(k, f * Vector3.new(-1.1, 0.45, 2.45), "navy")
	_rivet(k, f * Vector3.new(1.1, 0.45, 2.45), "navy")
	_scratch(k, f * CFrame.new(0.2 * s, 0.2, 2.53), 1.2, -28 * s)
	-- Schulterscheibe aussen
	_disc(k, 2.3, 0.35, Vector3.new(12.25 * s, 13.0, 0), "x", "dark")
	local cap = CFrame.new(10.4 * s, 14.9, 0) * CFrame.Angles(0, 0, math.rad(-9 * s))
	_add(k, Vector3.new(0.14, 0.1, 4.4), cap * CFrame.new(0, 0.57, 0), "dark", nil)
	_rivet(k, cap * Vector3.new(0, 0, 2.8), "gold")
end)

-- 7 Teile je Greifarm
_pair("Forearm_L", "Forearm_R", function(k: Kit): ()
	local s = k.side
	_box(k, Vector3.new(2.2, 0.25, 0.14), Vector3.new(10.6 * s, 8.2, 2.92), "orange")
	_rivet(k, Vector3.new(9.6 * s, 7.3, 3.0), "navy")
	_rivet(k, Vector3.new(11.6 * s, 7.3, 3.0), "navy")
	_disc(k, 1.2, 0.3, Vector3.new(12.15 * s, 3.9, 1.4), "x", "gold")
	_scratch(k, CFrame.new(10.4 * s, 6.0, 3.06), 1.15, 30 * s)
	_piston(k, Vector3.new(10.6 * s, 8.8, -0.85), Vector3.new(10.6 * s, 4.4, -0.95))
end)

-- 2 Teile je Kniespule: grosse Kniescheibe
_pair("KneeCoil_L", "KneeCoil_R", function(k: Kit): ()
	local s = k.side
	_disc(k, 2.4, 0.35, Vector3.new(7.7 * s, 4.0, -2.2), "x", "cream")
	_rivet(k, Vector3.new(7.9 * s, 4.0, -2.2), "gold", 1.0)
end)

-- 6 Teile je Beinpanzer
_pair("LegArmor_L", "LegArmor_R", function(k: Kit): ()
	local s = k.side
	_disc(k, 1.2, 0.3, Vector3.new(6.0 * s, 6.1, 4.3), "z", "cream")
	_rivet(k, Vector3.new(6.0 * s, 6.1, 4.45), "dark", 0.55)
	_box(k, Vector3.new(3.0, 0.12, 0.1), Vector3.new(6.0 * s, 4.7, 4.02), "dark")
	_rivet(k, Vector3.new(4.65 * s, 2.5, 4.08), "navy")
	_rivet(k, Vector3.new(7.35 * s, 2.5, 4.08), "navy")
	_scratch(k, CFrame.new(5.6 * s, 3.9, 4.06), 1.1, 40 * s)
end)

-- 4 Teile je Tank
_pair("FuelTank_BL", "FuelTank_BR", function(k: Kit): ()
	local x = 3.6 * k.side
	_box(k, Vector3.new(0.14, 1.9, 0.1), Vector3.new(x, 9.6, -6.76), "dark")
	_rivet(k, Vector3.new(x - 0.6, 10.8, -6.75), "dark")
	_rivet(k, Vector3.new(x + 0.6, 8.4, -6.75), "dark")
	_scratch(k, CFrame.new(x + 0.3 * k.side, 9.5, -6.74), 0.8, 50)
end)

-- 6 Teile
function DETAILS.ChestHatch_F(k: Kit): ()
	for i = 0, 4 do
		local a = math.rad(90 + i * 72)
		_rivet(k, Vector3.new(math.cos(a) * 2.55, 10.6 + math.sin(a) * 2.55, 5.57), "navy", 0.4)
	end
	_scratch(k, CFrame.new(-1.9, 9.3, 5.57), 0.9, -40)
end

-- 5 Teile
function DETAILS.VentModule_T(k: Kit): ()
	_box(k, Vector3.new(4.4, 0.18, 0.35), Vector3.new(0, 16.23, -4.6), "orange")
	for _, s in { -1, 1 } do
		_rivet(k, Vector3.new(2.6 * s, 13.7, -5.42), "gold")
		_rivet(k, Vector3.new(2.6 * s, 15.6, -5.42), "gold")
	end
end

-- Zusatzteile: hoechstens 4 je Modul
_pair("GoldWing_L", "GoldWing_R", function(k: Kit): ()
	local s = k.side
	for _, feather in { { 68, 6.6, 0 }, { 24, 6.6, 2 } } do
		local angle, length = math.rad(feather[1]), feather[2]
		local z = -3.2 - feather[3] * 0.14
		local cf = CFrame.new(
			(11.0 + math.cos(angle) * length * 0.55) * s,
			13.6 + math.sin(angle) * length * 0.55,
			z + 0.3
		) * CFrame.Angles(0, 0, angle * s)
		_add(k, Vector3.new(length * 0.65, 0.12, 0.08), cf, "dark", nil)
	end
	_rivet(k, Vector3.new(11.0 * s, 14.75, -2.7), "cream")
	_rivet(k, Vector3.new(11.0 * s, 12.45, -2.7), "cream")
end)

function DETAILS.ClockGear_B(k: Kit): ()
	for i = 0, 3 do
		local a = math.rad(45 + i * 90)
		_rivet(k, Vector3.new(math.cos(a) * 3, 11.5 + math.sin(a) * 3, -6.45), "cream", 0.45)
	end
end

function DETAILS.HaloCondenser(k: Kit): ()
	for i = 0, 3 do
		local a = math.rad(45 + i * 90)
		_rivet(k, Vector3.new(math.cos(a) * 2.2, 23.57, math.sin(a) * 2.2), "cream", 0.36)
	end
end

_pair("DrillPod_L", "DrillPod_R", function(k: Kit): ()
	local x = 12.5 * k.side
	_box(k, Vector3.new(1.6, 0.12, 0.1), Vector3.new(x, 7.8, 5.9), "dark")
	_rivet(k, Vector3.new(x - 0.7, 7.0, 5.93), "cream")
	_rivet(k, Vector3.new(x + 0.7, 7.0, 5.93), "cream")
	_scratch(k, CFrame.new(x, 8.15, 5.88), 0.7, 25 * k.side)
end)

_pair("AbyssalDrum_L", "AbyssalDrum_R", function(k: Kit): ()
	local center = Vector3.new(8.6 * k.side, 17.2, -4)
	for _, dir in
		{
			Vector3.new(0, 0.5, -0.866),
			Vector3.new(0, -0.5, -0.866),
			Vector3.new(0.5, 0, -0.866),
			Vector3.new(-0.5, 0, -0.866),
		}
	do
		_rivet(k, center + dir * 2.35, "gold", 0.4)
	end
end)

function DETAILS.CraneBeacon_T(k: Kit): ()
	_disc(k, 2.1, 0.3, Vector3.new(0, 20.8, -2.6), "y", "dark")
	_rivet(k, Vector3.new(-0.7, 22.7, -1.05), "cream")
	_rivet(k, Vector3.new(0.7, 22.7, -1.05), "cream")
end

function DETAILS.CoreShield_F(k: Kit): ()
	_rivet(k, Vector3.new(-2.3, 6.5, 7.08), "gold")
	_rivet(k, Vector3.new(2.3, 6.5, 7.08), "gold")
	_scratch(k, CFrame.new(-1.3, 8.45, 7.08), 0.8, 30)
	_scratch(k, CFrame.new(1.2, 4.6, 7.08), 0.8, -20)
end

_pair("AbyssalFocus_L", "AbyssalFocus_R", function(k: Kit): ()
	local s = k.side
	_disc(k, 2.0, 0.3, Vector3.new(14.5 * s, 10.5, 2.0), "x", "gold")
	_rivet(k, Vector3.new(14.7 * s, 10.5, 2.0), "dark", 0.75)
	_box(k, Vector3.new(2.6, 0.1, 0.14), Vector3.new(12.6 * s, 12.22, 2.0), "dark")
	_rivet(k, Vector3.new(13.9 * s, 11.6, 3.6), "cream")
end)

_pair("PlasmaConduit_L", "PlasmaConduit_R", function(k: Kit): ()
	for i = 0, 3 do
		_rivet(k, Vector3.new(8.6 * k.side, 15.4 + i * 1.35, -6.14), "cream")
	end
end)

function DETAILS.JuggernautChest_C(k: Kit): ()
	for _, s in { -1, 1 } do
		local f = CFrame.new(1.9 * s, 7.7, 6.8) * CFrame.Angles(0, 0, math.rad(24 * s))
		_rivet(k, f * Vector3.new(1.7 * s, -0.4, 0.72), "gold")
		_scratch(k, f * CFrame.new(0.6 * s, -0.5, 0.72), 0.8, 20 * s)
	end
end

function DETAILS.JuggernautCrown(k: Kit): ()
	_box(k, Vector3.new(3.8, 0.22, 0.12), Vector3.new(0, 20.4, 1.12), "orange")
	_rivet(k, Vector3.new(-2.0, 20.9, 1.12), "gold")
	_rivet(k, Vector3.new(2.0, 20.9, 1.12), "gold")
	_box(k, Vector3.new(3.8, 0.12, 0.1), Vector3.new(0, 20.7, -3.12), "dark")
end

_pair("SolarReactor_L", "SolarReactor_R", function(k: Kit): ()
	local x = 13.0 * k.side
	_disc(k, 2.3, 0.25, Vector3.new(x, 14.05, 3.5), "y", "dark")
	_disc(k, 2.3, 0.25, Vector3.new(x, 7.95, 3.5), "y", "dark")
	_rivet(k, Vector3.new(x, 14.05, 4.65), "gold")
	_rivet(k, Vector3.new(x, 7.95, 4.65), "gold")
end)

_pair("SolarWing_L", "SolarWing_R", function(k: Kit): ()
	local s = k.side
	for i = 0, 2 do
		local f = CFrame.new((12.3 + i * 3.1) * s, 16.0 + i * 1.3, -3.5)
			* CFrame.Angles(0, 0, math.rad(14 * s))
		_add(k, Vector3.new(2.6, 0.14, 0.08), f * CFrame.new(0, 0, -0.27), "dark", nil)
	end
	_rivet(k, Vector3.new(10.4 * s, 15.2, -3.3), "cream", 0.5)
end)

function DETAILS.SolarAegis_F(k: Kit): ()
	for i = 0, 3 do
		local a = math.rad(45 + i * 90)
		_rivet(k, Vector3.new(math.cos(a) * 2.15, 8 + math.sin(a) * 2.15, 7.42), "cream", 0.38)
	end
end

function DETAILS.HeliosCrown_T(k: Kit): ()
	for _, degrees in { 200, 250, 290, 340 } do
		local a = math.rad(degrees)
		_rivet(k, Vector3.new(math.cos(a) * 3.1, 21.6 + math.sin(a) * 3.1, -1.06), "cream", 0.36)
	end
end

local function _decorate(
	slotName: string,
	visual: Model,
	origin: Vector3,
	rig: string,
	colors: { [string]: Color3 }
): ()
	local build = DETAILS[slotName]
	if not build then
		return
	end
	-- Eigenes Untermodell: CutFeelController sucht Treffflaechen nur unter den direkten Kindern
	local folder = Instance.new("Model")
	folder.Name = "TitanTrimParts"
	build({
		folder = folder,
		origin = origin,
		rig = rig,
		side = if string.find(slotName, "_%a?L$") then -1 else 1,
		colors = colors,
	})
	folder.Parent = visual
end

-- Wut (unter 40 %): alle Leuchtteile der Meshes und Details werden rot
local function _watchRage(model: Model): ()
	local connection = Workspace:GetAttributeChangedSignal("TitanEnrageActive"):Connect(function()
		local angry = Workspace:GetAttribute("TitanEnrageActive") == true
		for _, desc in model:GetDescendants() do
			if desc:IsA("BasePart") then
				local calm = desc:GetAttribute("GlowColor")
				if typeof(calm) == "Color3" then
					desc.Color = if angry then RAGE else calm
				end
			end
		end
	end)
	model.Destroying:Connect(function()
		connection:Disconnect()
	end)
end

local function _place(
	slotName: string,
	parent: Instance,
	origin: Vector3,
	colors: { [string]: Color3 }
): Model?
	local slot = SLOTS[slotName] or EXTRA_SLOTS[slotName] or KRAKE_SLOTS[slotName]
	local template = _template(slotName)
	if not slot or not template then
		return nil
	end
	local model = template:Clone()
	for _, desc in model:GetDescendants() do
		if desc:IsA("BasePart") then
			local key = string.match(desc.Name, "__(%a+)") or "cream"
			desc.Anchored = true
			desc.CanCollide = false
			desc.CanQuery = false
			desc.CanTouch = false
			desc.Color = colors[key] or CREAM
			desc.Material = if key == "glow"
				then Enum.Material.Neon
				else Enum.Material.SmoothPlastic
			desc:SetAttribute("RigGroup", slot.rig)
			if key == "glow" then
				desc:SetAttribute("GlowColor", desc.Color)
			end
		end
	end
	local boxCf, boxSize = model:GetBoundingBox()
	model.WorldPivot = CFrame.new(boxCf.Position)
	if boxSize.X > 0.01 then
		model:ScaleTo(model:GetScale() * slot.width / boxSize.X)
	end
	-- Der Import dreht die Meshes um 180 Grad
	model:PivotTo(CFrame.new(origin + slot.center) * CFrame.Angles(0, math.pi, 0))
	_decorate(slotName, model, origin, slot.rig, colors)
	model.Parent = parent
	return model
end

-- Verkleidet das Geruest; alte Zierteile werden in TitanSpawnerService uebersprungen.
function TitanVisuals.dressFrame(
	model: Model,
	origin: Vector3,
	classDef: TitanConfig.TitanClassDef
): ()
	local colors = _palette(classDef)
	for _, desc in model:GetChildren() do
		if desc:IsA("BasePart") and HIDDEN_FRAME[desc.Name] then
			desc.Transparency = 1
		end
	end
	for _, name in if classDef.rig == "Krake" then KRAKE_FRAME_SLOTS else FRAME_SLOTS do
		_place(name, model, origin, colors)
	end
	_watchRage(model)
end

-- Verkleidet ein abschneidbares Teil. false = kein Mesh vorhanden (z. B. Zusatzteile ab MK-II).
function TitanVisuals.dressBreakGroup(
	part: BasePart,
	groupId: string,
	origin: Vector3,
	classDef: TitanConfig.TitanClassDef
): boolean
	local visual = _place(groupId, part, origin, _palette(classDef))
	if not visual then
		return false
	end
	visual.Name = VISUAL_NAME
	visual:SetAttribute("TitanMesh", true)
	part.Transparency = 1
	return true
end

-- Kern-Mesh der Krake: haengt am Trefferkoerper und faellt nach der Ernte mit ihm.
function TitanVisuals.dressCore(core: BasePart, classDef: TitanConfig.TitanClassDef): boolean
	if classDef.rig ~= "Krake" then
		return false
	end
	local visual =
		_place("KrakeCore", core, core.Position - KRAKE_SLOTS.KrakeCore.center, _palette(classDef))
	if not visual then
		return false
	end
	for _, desc in visual:GetDescendants() do
		if desc:IsA("BasePart") then
			desc.Anchored = false
			desc.Massless = true
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = core
			weld.Part1 = desc
			weld.Parent = desc
		end
	end
	core.Transparency = 1
	return true
end

-- Laesst das abgeschnittene Panzerstueck selbst herunterfallen statt eines Ersatzklotzes.
function TitanVisuals.detach(part: BasePart): boolean
	local visual = part:FindFirstChild(VISUAL_NAME)
	if not visual or not visual:IsA("Model") or visual:GetAttribute("TitanMesh") ~= true then
		return false
	end
	local boxCf, boxSize = visual:GetBoundingBox()
	local longest = math.max(boxSize.X, boxSize.Y, boxSize.Z)
	visual.WorldPivot = boxCf
	local maxExtent = if string.find(part:GetAttribute("BreakGroupId") :: string? or "", "^Krake")
		then KRAKE_DEBRIS_MAX_EXTENT
		else DEBRIS_MAX_EXTENT
	if longest > maxExtent then
		visual:ScaleTo(visual:GetScale() * maxExtent / longest)
	end
	visual:PivotTo(part.CFrame)
	for _, desc in visual:GetDescendants() do
		if desc:IsA("BasePart") then
			desc.Anchored = false
			desc.Massless = true
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = part
			weld.Part1 = desc
			weld.Parent = desc
		end
	end
	return true
end

return TitanVisuals
