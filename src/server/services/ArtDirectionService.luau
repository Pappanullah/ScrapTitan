--!strict
-- O76 "Spielzeug-Schrottplatz am Sommertag": ein Farb-, Material- und Licht-Pass ueber die
-- alte Welt. Uebergangsloesung, bis die neue Insel (P3) ihre Farben selbst mitbringt.

local MaterialService = game:GetService("MaterialService")
local Workspace = game:GetService("Workspace")

local ArtDirectionService = {}

local GROUND = Color3.fromRGB(151, 164, 196) -- #97A4C4
local GROUND_EDGE = Color3.fromRGB(122, 134, 168)
local METAL = Color3.fromRGB(143, 160, 189) -- #8FA0BD
local ROCK = Color3.fromRGB(196, 146, 108)
local ROCK_DARK = Color3.fromRGB(166, 122, 98)
-- Titan: helle Panzerung, dunkle Gelenke, damit er sich vom Boden abhebt
local TITAN_ARMOR = Color3.fromRGB(237, 232, 218) -- #EDE8DA
local TITAN_JOINT = Color3.fromRGB(59, 63, 74) -- #3B3F4A
local TITAN_ACCENT = Color3.fromRGB(255, 138, 31) -- #FF8A1F
local DANGER = Color3.fromRGB(255, 59, 48) -- #FF3B30

local MAX_LABEL_DISTANCE = 90
-- Kleine Leuchtpunkte bleiben Neon, alles Groessere wird glatt
local MAX_NEON_EDGE = 3

local KEEP_MATERIALS: { [Enum.Material]: boolean } = {
	[Enum.Material.Neon] = true,
	[Enum.Material.Glass] = true,
	[Enum.Material.ForceField] = true,
	[Enum.Material.SmoothPlastic] = true,
}

local DECOR_BEAMS = { "^TowerGodray", "^SkylineCable" }

local function _hasModelAncestor(instance: Instance, predicate: (Model) -> boolean): boolean
	local model = instance:FindFirstAncestorOfClass("Model")
	while model do
		if predicate(model) then
			return true
		end
		model = model:FindFirstAncestorOfClass("Model")
	end
	return false
end

local function _isCharacterPart(instance: Instance): boolean
	return _hasModelAncestor(instance, function(model: Model): boolean
		return model:FindFirstChildOfClass("Humanoid") ~= nil
	end)
end

local function _isTitanPart(instance: Instance): boolean
	return _hasModelAncestor(instance, function(model: Model): boolean
		return model.Name == "ActiveTitan"
	end)
end

local function _recolorTitan(part: BasePart): ()
	-- O76: Titan-Meshes haben schon ihre Stufenfarbe (TitanVisuals)
	if part:GetAttribute("RigGroup") ~= nil then
		return
	end
	local hue, saturation, value = part.Color:ToHSV()
	if saturation < 0.35 then
		part.Color = if value >= 0.3 then TITAN_ARMOR else TITAN_JOINT
	elseif hue < 0.03 or hue > 0.95 then
		part.Color = DANGER
	else
		part.Color = TITAN_ACCENT
	end
end

local function _recolor(part: BasePart): ()
	if part:GetAttribute("KeepColor") == true then
		return
	end
	local name = part.Name
	if name == "PitFloor" then
		part.Color = GROUND
		return
	elseif string.find(name, "^PitRim") then
		part.Color = GROUND_EDGE
		return
	end

	local hue, saturation, value = part.Color:ToHSV()
	if value >= 0.7 then
		return
	end
	if saturation < 0.35 then
		part.Color = METAL:Lerp(Color3.new(0, 0, 0), math.clamp((0.3 - value) * 0.5, 0, 0.15))
	else
		part.Color = Color3.fromHSV(hue, math.min(saturation, 0.75), 0.7 + value * 0.25)
	end
end

local function _styleNeon(part: BasePart): ()
	local size = part.Size
	if math.max(size.X, size.Y, size.Z) <= MAX_NEON_EDGE or _isTitanPart(part) then
		return
	end
	part.Material = Enum.Material.SmoothPlastic
	local hue, saturation, value = part.Color:ToHSV()
	part.Color = Color3.fromHSV(hue, math.min(saturation, 0.7), math.min(value, 0.85))
end

local function _style(instance: Instance): ()
	if instance:IsA("BillboardGui") then
		if not _isCharacterPart(instance) then
			instance.AlwaysOnTop = false
			if instance.MaxDistance <= 0 or instance.MaxDistance > MAX_LABEL_DISTANCE then
				instance.MaxDistance = MAX_LABEL_DISTANCE
			end
		end
		return
	end
	if instance:IsA("Light") then
		-- Sonne und Umgebungslicht reichen; nur der Titan leuchtet selbst
		if not _isCharacterPart(instance) and not _isTitanPart(instance) then
			instance.Enabled = false
		end
		return
	end
	if instance:IsA("Beam") then
		for _, pattern in ipairs(DECOR_BEAMS) do
			if string.find(instance.Name, pattern) then
				instance.Enabled = false
			end
		end
		return
	end
	if instance:IsA("ParticleEmitter") then
		if instance.Name == "AmbientSmoke" then
			instance.Enabled = false
		end
		return
	end
	if instance:IsA("SurfaceAppearance") then
		-- Fotoreale Texturen machen die Spielzeug-Formen dunkel und unruhig
		if not _isCharacterPart(instance) then
			instance:Destroy()
		end
		return
	end
	if not instance:IsA("BasePart") or instance:IsA("Terrain") or _isCharacterPart(instance) then
		return
	end
	if instance.Name == "PitHologramRing" then
		instance.Transparency = 1
		return
	end
	if instance.Transparency >= 0.9 then
		return
	end

	-- Erzeugte Gegner-Modelle (Studio generate_mesh) bringen ihre Bemalung mit
	if instance:IsA("MeshPart") and not instance:GetAttribute("KeepTexture") then
		instance.TextureID = ""
	end

	if instance.Material == Enum.Material.Neon then
		_styleNeon(instance)
		return
	end

	if not KEEP_MATERIALS[instance.Material] then
		instance.Material = Enum.Material.SmoothPlastic
	end
	instance.MaterialVariant = ""
	if _isTitanPart(instance) then
		_recolorTitan(instance)
	else
		_recolor(instance)
	end
end

local function _paintTerrain(): ()
	local terrain = Workspace.Terrain
	local colors: { [Enum.Material]: Color3 } = {
		[Enum.Material.Rock] = ROCK,
		[Enum.Material.Sandstone] = ROCK,
		[Enum.Material.Limestone] = ROCK,
		[Enum.Material.Basalt] = ROCK_DARK,
		[Enum.Material.Slate] = ROCK_DARK,
		[Enum.Material.CrackedLava] = ROCK_DARK,
		[Enum.Material.Ground] = ROCK,
		[Enum.Material.Mud] = ROCK_DARK,
		[Enum.Material.Asphalt] = GROUND_EDGE,
		[Enum.Material.Concrete] = GROUND,
	}
	for material, color in pairs(colors) do
		terrain:SetMaterialColor(material, color)
	end
end

local function _isStyled(instance: Instance): boolean
	return instance:IsA("BasePart")
		or instance:IsA("BillboardGui")
		or instance:IsA("Light")
		or instance:IsA("Beam")
		or instance:IsA("ParticleEmitter")
		or instance:IsA("SurfaceAppearance")
end

-- Einmaliger Pass nach dem Weltaufbau, spaeter erzeugte Objekte einzeln
function ArtDirectionService.init(): ()
	-- Die Basalt-Ueberschreibung ist fast schwarz und machte die Felswaende zu Loechern
	MaterialService:SetBaseMaterialOverride(Enum.Material.Basalt, "Basalt")
	_paintTerrain()
	for _, instance in ipairs(Workspace:GetDescendants()) do
		_style(instance)
	end
	Workspace.DescendantAdded:Connect(function(instance: Instance)
		if _isStyled(instance) then
			-- defer: der Erzeuger setzt Farbe und Material oft erst nach dem Parenten
			task.defer(_style, instance)
		end
	end)
end

return ArtDirectionService
