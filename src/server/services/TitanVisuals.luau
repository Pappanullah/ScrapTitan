--!strict
-- Neues Aussehen des Titans (Meshes aus tools/titan/titan_mk1.py, Vorlagen in ReplicatedStorage.Assets).
-- Nur Optik: Trefferflaechen, Lebenspunkte und Werte bleiben in TitanSpawnerService/TitanConfig.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TitanConfig = require(
	ReplicatedStorage:WaitForChild("Shared"):WaitForChild("config"):WaitForChild("TitanConfig")
)

local TitanVisuals = {}

local VISUAL_NAME = "BreakGroupVisual"
local DEBRIS_MAX_EXTENT = 4.2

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

local FRAME_SLOTS = { "Head", "Chest", "Pelvis", "LegCore_L", "LegCore_R" }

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

local function _palette(classDef: TitanConfig.TitanClassDef): { [string]: Color3 }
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

function TitanVisuals.isAvailable(): boolean
	for name in SLOTS do
		if not _template(name) then
			return false
		end
	end
	return true
end

local function _place(
	slotName: string,
	parent: Instance,
	origin: Vector3,
	colors: { [string]: Color3 }
): Model?
	local slot = SLOTS[slotName] or EXTRA_SLOTS[slotName]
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
		end
	end
	local boxCf, boxSize = model:GetBoundingBox()
	model.WorldPivot = CFrame.new(boxCf.Position)
	if boxSize.X > 0.01 then
		model:ScaleTo(model:GetScale() * slot.width / boxSize.X)
	end
	-- Der Import dreht die Meshes um 180 Grad
	model:PivotTo(CFrame.new(origin + slot.center) * CFrame.Angles(0, math.pi, 0))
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
	for _, name in FRAME_SLOTS do
		_place(name, model, origin, colors)
	end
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

-- Laesst das abgeschnittene Panzerstueck selbst herunterfallen statt eines Ersatzklotzes.
function TitanVisuals.detach(part: BasePart): boolean
	local visual = part:FindFirstChild(VISUAL_NAME)
	if not visual or not visual:IsA("Model") or visual:GetAttribute("TitanMesh") ~= true then
		return false
	end
	local boxCf, boxSize = visual:GetBoundingBox()
	local longest = math.max(boxSize.X, boxSize.Y, boxSize.Z)
	visual.WorldPivot = boxCf
	if longest > DEBRIS_MAX_EXTENT then
		visual:ScaleTo(visual:GetScale() * DEBRIS_MAX_EXTENT / longest)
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
