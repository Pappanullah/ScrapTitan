--!strict
-- O75 "Bright Scrapyard Neon" (docs/VISUAL_BIBLE_O75.md): ein zentraler Farb- und Material-Pass
-- ueber die generierte Welt. Abschalten = den Aufruf in init.server.luau entfernen.

local Workspace = game:GetService("Workspace")

local ArtDirectionService = {}

-- Ab dieser Flaeche (Studs^2) wird Metall/Gestein zu glattem Cartoon-Material
local BIG_SURFACE = 60
-- Neon-Flaechen ab dieser Groesse ueberstrahlen den Bildschirm
local BIG_NEON = 250
local MAX_LABEL_DISTANCE = 90

local DULL_MATERIALS: { [Enum.Material]: boolean } = {
	[Enum.Material.Metal] = true,
	[Enum.Material.CorrodedMetal] = true,
	[Enum.Material.Basalt] = true,
	[Enum.Material.Slate] = true,
	[Enum.Material.Concrete] = true,
}

-- Zonenfarben, Grenzen wie in LightingController._detectZoneId
local function _zoneColor(pos: Vector3): Color3
	if pos.Z < -130 then
		return Color3.fromRGB(70, 150, 235) -- Hub: Blau
	elseif pos.X < -155 and pos.Z <= 130 then
		return Color3.fromRGB(235, 140, 55) -- Rust Canyon: Orange
	elseif pos.X > 155 and pos.Z <= 130 then
		return Color3.fromRGB(230, 70, 100) -- Foundry: Rot-Pink
	elseif pos.X < 0 and pos.Z > 145 then
		return Color3.fromRGB(135, 90, 235) -- Reaktor: Violett
	elseif pos.X >= 0 and pos.Z > 145 then
		return Color3.fromRGB(130, 200, 70) -- Friedhof: Limette
	end
	return Color3.fromRGB(60, 190, 180) -- Grube: Tuerkis
end

local function _brighten(part: BasePart): ()
	local color = part.Color
	local hue, saturation, value = color:ToHSV()
	if value >= 0.55 then
		return
	end
	local lifted = Color3.fromHSV(hue, saturation, 0.45 + value * 0.6)
	-- Graue Flaechen bekommen die Zonenfarbe, bunte behalten ihren Ton
	if saturation < 0.35 then
		lifted = lifted:Lerp(_zoneColor(part.Position), 0.45)
	end
	part.Color = lifted
end

local function _isCharacterPart(instance: Instance): boolean
	local model = instance:FindFirstAncestorOfClass("Model")
	while model do
		if model:FindFirstChildOfClass("Humanoid") then
			return true
		end
		model = model:FindFirstAncestorOfClass("Model")
	end
	return false
end

local function _style(instance: Instance): ()
	if instance:IsA("BillboardGui") then
		if not _isCharacterPart(instance) then
			-- Schilder nicht mehr durch Waende und ueber die halbe Karte zeigen
			instance.AlwaysOnTop = false
			if instance.MaxDistance <= 0 or instance.MaxDistance > MAX_LABEL_DISTANCE then
				instance.MaxDistance = MAX_LABEL_DISTANCE
			end
		end
		return
	end
	if not instance:IsA("BasePart") or instance:IsA("Terrain") or _isCharacterPart(instance) then
		return
	end
	if instance.Transparency >= 0.9 then
		return
	end

	local size = instance.Size
	local area = math.max(size.X * size.Y, size.X * size.Z, size.Y * size.Z)

	if instance.Material == Enum.Material.Neon then
		local hue, saturation, value = instance.Color:ToHSV()
		if area >= BIG_NEON then
			instance.Material = Enum.Material.SmoothPlastic
		else
			instance.Color = Color3.fromHSV(hue, saturation, value * 0.82)
		end
		return
	end

	if area >= BIG_SURFACE and DULL_MATERIALS[instance.Material] then
		instance.Material = Enum.Material.SmoothPlastic
	end
	_brighten(instance)
end

local function _paintTerrain(): ()
	local terrain = Workspace.Terrain
	terrain:SetMaterialColor(Enum.Material.Rock, Color3.fromRGB(196, 132, 92))
	terrain:SetMaterialColor(Enum.Material.Basalt, Color3.fromRGB(122, 98, 150))
	terrain:SetMaterialColor(Enum.Material.Slate, Color3.fromRGB(130, 150, 186))
	terrain:SetMaterialColor(Enum.Material.Ground, Color3.fromRGB(196, 158, 96))
	terrain:SetMaterialColor(Enum.Material.Asphalt, Color3.fromRGB(104, 118, 156))
	terrain:SetMaterialColor(Enum.Material.Concrete, Color3.fromRGB(178, 190, 214))
	terrain:SetMaterialColor(Enum.Material.Mud, Color3.fromRGB(150, 108, 76))
end

-- Einmaliger Pass nach dem Weltaufbau, spaeter erzeugte Objekte einzeln
function ArtDirectionService.init(): ()
	_paintTerrain()
	for _, instance in ipairs(Workspace:GetDescendants()) do
		_style(instance)
	end
	Workspace.DescendantAdded:Connect(function(instance: Instance)
		if instance:IsA("BasePart") or instance:IsA("BillboardGui") then
			-- defer: der Erzeuger setzt Farbe und Material oft erst nach dem Parenten
			task.defer(_style, instance)
		end
	end)
end

return ArtDirectionService
