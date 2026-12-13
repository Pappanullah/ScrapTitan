--!strict
-- Fertige Kleinmodelle von Kenney (CC0, siehe assets/kenney/LICENSE.txt).
-- Eine hochgeladene Datei; jedes Teil heisst "<modell>__<farbe>__<nr>".
-- Laedt die Datei nicht, liefert place() nil und die Aufrufer bauen wie bisher aus Bloecken.

local InsertService = game:GetService("InsertService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KenneyProps = {}

local ASSET_ID = 120686630271648

export type Options = {
	height: number?, -- Zielhoehe in Studs
	length: number?, -- oder: groesste Ausdehnung am Boden
	solid: boolean?, -- man kann nicht hindurchlaufen
	noShadow: boolean?,
	tint: Color3?, -- ersetzt das Laub bei Baeumen, die Blueten bei Blumen
}

-- Die Natur-Farben von Kenney sind sehr blass, deshalb eigene
local NATURE: { [string]: Color3 } = {
	["78f0d8"] = Color3.fromRGB(58, 168, 78),
	["78d8d8"] = Color3.fromRGB(32, 126, 92),
	["f0c0a8"] = Color3.fromRGB(150, 98, 58),
	["f0f0d8"] = Color3.fromRGB(236, 200, 140),
	["f09090"] = Color3.fromRGB(232, 72, 72),
	["ffd890"] = Color3.fromRGB(255, 214, 64),
	["ffffff"] = Color3.fromRGB(246, 251, 255),
}
local ROCK: { [string]: Color3 } = {
	["78f0d8"] = Color3.fromRGB(94, 165, 82),
	["f0c0a8"] = Color3.fromRGB(170, 178, 196),
	["ffffff"] = Color3.fromRGB(134, 142, 164),
}
local LEAF_KEYS = { ["78f0d8"] = true, ["78d8d8"] = true }

local _templates: { [string]: Model }? = nil

-- Die Maschinen sind im Original blaugrau und gingen auf dem Kai unter
local function _factory(color: Color3): Color3
	if color.B <= color.R then
		return color
	end
	local light = (color.R + color.G + color.B) / 3 * 255
	if light > 140 then
		return Color3.fromRGB(255, 190, 40)
	elseif light > 110 then
		return Color3.fromRGB(226, 110, 44)
	end
	return Color3.fromRGB(44, 52, 84)
end

local function _source(): Instance?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local stored = assets and assets:FindFirstChild("KenneyProps")
	if stored then
		return stored
	end
	local ok, loaded = pcall(function()
		return InsertService:LoadAsset(ASSET_ID)
	end)
	if not ok or not loaded then
		warn("[KenneyProps] Modelle nicht geladen, es bleibt bei den Blockformen.")
		return nil
	end
	return loaded
end

local function _bounds(model: Model): (Vector3, Vector3)
	local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			local cf, size = part.CFrame, part.Size
			local half = Vector3.new(
				math.abs(cf.XVector.X) * size.X
					+ math.abs(cf.YVector.X) * size.Y
					+ math.abs(cf.ZVector.X) * size.Z,
				math.abs(cf.XVector.Y) * size.X
					+ math.abs(cf.YVector.Y) * size.Y
					+ math.abs(cf.ZVector.Y) * size.Z,
				math.abs(cf.XVector.Z) * size.X
					+ math.abs(cf.YVector.Z) * size.Y
					+ math.abs(cf.ZVector.Z) * size.Z
			) / 2
			low = low:Min(part.Position - half)
			high = high:Max(part.Position + half)
		end
	end
	return low, high
end

local function _build(): { [string]: Model }
	local templates: { [string]: Model } = {}
	local source = _source()
	if not source then
		return templates
	end
	for _, item in source:GetDescendants() do
		if not item:IsA("BasePart") then
			continue
		end
		local kind, hex = string.match(item.Name, "^(.-)__(%x%x%x%x%x%x)__%d+$")
		if not kind or not hex then
			continue
		end
		local model = templates[kind]
		if not model then
			model = Instance.new("Model")
			model.Name = kind
			templates[kind] = model
		end
		local part = item:Clone()
		local palette = if string.find(kind, "nature_rock", 1, true)
			then ROCK
			elseif string.sub(kind, 1, 7) == "nature_" then NATURE
			else nil
		local color: Color3 = (palette and palette[hex]) or Color3.fromHex(hex)
		if string.sub(kind, 1, 8) == "factory_" then
			color = _factory(color)
		elseif kind == "pirate_tower_complete_small" and color.B > color.R then
			-- blassblauer Turm: warmer Stein, damit er zum Hafen passt
			local light = (color.R + color.G + color.B) / 3
			color = Color3.fromRGB(236, 206, 164):Lerp(Color3.fromRGB(112, 76, 60), 1 - light)
		end
		part.Color = color
		part.Material = Enum.Material.SmoothPlastic
		part.Anchored = true
		part.CanQuery = false
		part.CanTouch = false
		part:SetAttribute("KeepColor", true)
		-- "Leaf" = darf umgefaerbt werden: Laub bei Baeumen, Bluete bei Blumen
		local crown = LEAF_KEYS[hex] and string.find(kind, "nature_tree", 1, true) ~= nil
		local blossom = not LEAF_KEYS[hex] and string.find(kind, "nature_flower", 1, true) ~= nil
		if crown or blossom then
			part:SetAttribute("Leaf", true)
		end
		part.Parent = model
	end
	-- Ursprung jedes Modells: Mitte der Unterseite
	for _, model in templates do
		local low, high = _bounds(model)
		model.WorldPivot = CFrame.new((low.X + high.X) / 2, low.Y, (low.Z + high.Z) / 2)
		local size = high - low
		model:SetAttribute("Height", size.Y)
		model:SetAttribute("Length", math.max(size.X, size.Z))
	end
	return templates
end

-- base: Mitte der Unterseite; die Drehung wird uebernommen
function KenneyProps.place(parent: Instance, kind: string, base: CFrame, options: Options): Model?
	local templates = _templates
	if not templates then
		templates = _build()
		_templates = templates
	end
	local template = (templates :: { [string]: Model })[kind]
	if not template then
		return nil
	end
	local model = template:Clone()
	local factor = 1
	if options.height then
		factor = options.height / (model:GetAttribute("Height") :: number)
	elseif options.length then
		factor = options.length / (model:GetAttribute("Length") :: number)
	end
	model:ScaleTo(factor)
	model:PivotTo(base)
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			part.CanCollide = options.solid == true
			part.CastShadow = options.noShadow ~= true
			if options.tint and part:GetAttribute("Leaf") then
				part.Color = options.tint
			end
		end
	end
	model.Parent = parent
	return model
end

return KenneyProps
