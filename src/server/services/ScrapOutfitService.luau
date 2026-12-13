--!strict

-- Jede Figur traegt die bunte Schrottsammler-Kluft: Overall, Weste, Helm mit Lampe, Rucksack-Gestell.
-- So geht niemand als dunkle Silhouette unter. Abschaltbar mit FeatureFlags.SCRAP_OUTFIT.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))

local ScrapOutfitService = {}

local OUTFIT_NAME = "ScrapOutfit"
local OUTLINE = Color3.fromRGB(32, 40, 68)
local STEEL = Color3.fromRGB(190, 200, 215)

type Palette = { suit: Color3, pants: Color3, helmet: Color3, pack: Color3 }

-- verschiedene Farben je Spieler, damit man sich auseinanderhalten kann
local PALETTES: { Palette } = {
	{
		suit = Color3.fromRGB(255, 140, 30),
		pants = Color3.fromRGB(45, 120, 230),
		helmet = Color3.fromRGB(255, 208, 40),
		pack = Color3.fromRGB(230, 60, 60),
	},
	{
		suit = Color3.fromRGB(30, 200, 190),
		pants = Color3.fromRGB(90, 70, 200),
		helmet = Color3.fromRGB(255, 120, 60),
		pack = Color3.fromRGB(255, 190, 40),
	},
	{
		suit = Color3.fromRGB(235, 70, 130),
		pants = Color3.fromRGB(40, 90, 180),
		helmet = Color3.fromRGB(90, 220, 90),
		pack = Color3.fromRGB(70, 180, 255),
	},
	{
		suit = Color3.fromRGB(120, 200, 60),
		pants = Color3.fromRGB(140, 85, 50),
		helmet = Color3.fromRGB(70, 180, 255),
		pack = Color3.fromRGB(255, 140, 30),
	},
}

local function _piece(
	folder: Instance,
	anchor: BasePart,
	name: string,
	size: Vector3,
	offset: CFrame,
	color: Color3,
	shape: Enum.PartType?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = shape or Enum.PartType.Block
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = false
	part.Massless = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.CFrame = anchor.CFrame * offset
	part.Parent = folder
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = anchor
	weld.Part1 = part
	weld.Parent = part
	return part
end

local function _paintBody(character: Model, palette: Palette): ()
	for _, child in character:GetChildren() do
		if child:IsA("Shirt") or child:IsA("Pants") or child:IsA("ShirtGraphic") then
			child:Destroy()
		elseif child:IsA("Accessory") then
			-- Haare und Huete wuerden durch den Helm stechen
			local kind = child.AccessoryType
			if kind == Enum.AccessoryType.Hair or kind == Enum.AccessoryType.Hat then
				local handle = child:FindFirstChild("Handle")
				if handle and handle:IsA("BasePart") then
					handle.Transparency = 1
				end
			end
		elseif
			child:IsA("BasePart")
			and child.Name ~= "HumanoidRootPart"
			and child.Name ~= "Head"
		then
			local name = child.Name
			if string.find(name, "Hand") then
				continue
			end
			local isLeg = string.find(name, "Leg") ~= nil or string.find(name, "Foot") ~= nil
			local color = if string.find(name, "Foot")
				then OUTLINE
				elseif isLeg then palette.pants
				else palette.suit
			if child:IsA("MeshPart") then
				child.TextureID = ""
				local surface = child:FindFirstChildOfClass("SurfaceAppearance")
				if surface then
					surface:Destroy()
				end
			end
			child.Color = color
			child.Material = Enum.Material.SmoothPlastic
		end
	end
	-- BodyColors wuerde die Farben sonst wieder ueberschreiben
	local bodyColors = character:FindFirstChildOfClass("BodyColors")
	if bodyColors then
		bodyColors.TorsoColor3 = palette.suit
		bodyColors.LeftArmColor3 = palette.suit
		bodyColors.RightArmColor3 = palette.suit
		bodyColors.LeftLegColor3 = palette.pants
		bodyColors.RightLegColor3 = palette.pants
	end
end

local function _dress(player: Player, character: Model): ()
	if not FeatureFlags.SCRAP_OUTFIT or character:FindFirstChild(OUTFIT_NAME) then
		return
	end
	local head = character:FindFirstChild("Head")
	local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	if not (head and head:IsA("BasePart") and torso and torso:IsA("BasePart")) then
		return
	end
	local palette = PALETTES[player.UserId % #PALETTES + 1]
	_paintBody(character, palette)

	local folder = Instance.new("Folder")
	folder.Name = OUTFIT_NAME

	local w, h, d = torso.Size.X, torso.Size.Y, torso.Size.Z
	local hs = head.Size.Y

	-- Helm: Kuppel, Krempe, Lampe
	_piece(
		folder,
		head,
		"Helmet",
		Vector3.one * (hs * 1.22),
		CFrame.new(0, hs * 0.22, 0.04),
		palette.helmet,
		Enum.PartType.Ball
	)
	_piece(
		folder,
		head,
		"HelmetBrim",
		Vector3.new(0.16, hs * 1.42, hs * 1.42),
		CFrame.new(0, hs * 0.3, -0.02) * CFrame.Angles(0, 0, math.rad(90)),
		OUTLINE,
		Enum.PartType.Cylinder
	)
	_piece(
		folder,
		head,
		"LampHolder",
		Vector3.new(0.42, 0.34, 0.26),
		CFrame.new(0, hs * 0.55, -hs * 0.58),
		OUTLINE
	)
	local lamp = _piece(
		folder,
		head,
		"Lamp",
		Vector3.one * 0.26,
		CFrame.new(0, hs * 0.55, -hs * 0.68),
		Color3.fromRGB(255, 245, 170),
		Enum.PartType.Ball
	)
	lamp.Material = Enum.Material.Neon

	-- Weste: Latz vorne, Guertel, Schulterpolster
	_piece(
		folder,
		torso,
		"Bib",
		Vector3.new(w * 0.62, h * 0.62, 0.14),
		CFrame.new(0, -h * 0.1, -d * 0.5 - 0.06),
		palette.pants
	)
	_piece(
		folder,
		torso,
		"Badge",
		Vector3.new(0.34, 0.34, 0.1),
		CFrame.new(w * 0.14, h * 0.02, -d * 0.5 - 0.17),
		palette.helmet
	)
	_piece(
		folder,
		torso,
		"Belt",
		Vector3.new(w * 1.06, 0.24, d * 1.12),
		CFrame.new(0, -h * 0.46, 0),
		OUTLINE
	)
	for _, side in { -1, 1 } do
		_piece(
			folder,
			torso,
			"Shoulder",
			Vector3.new(0.6, 0.26, d * 1.15),
			CFrame.new(side * w * 0.42, h * 0.5, 0),
			STEEL
		)
		_piece(
			folder,
			torso,
			"Strap",
			Vector3.new(0.22, h * 0.9, 0.12),
			CFrame.new(side * w * 0.3, h * 0.04, -d * 0.5 - 0.08),
			OUTLINE
		)
		-- Gestell des Rucksacks; die eingesammelten Kisten liegen darin
		_piece(
			folder,
			torso,
			"Rail",
			Vector3.new(0.2, 2.3, 0.24),
			CFrame.new(side * 0.98, 0.2, d * 0.5 + 1.28),
			STEEL
		)
		_piece(
			folder,
			torso,
			"RailKnob",
			Vector3.one * 0.34,
			CFrame.new(side * 0.98, 1.42, d * 0.5 + 1.28),
			palette.helmet,
			Enum.PartType.Ball
		)
	end
	-- Rueckwand kommt vom ausgeruesteten Exo-Pack, hier nur der Boden des Gestells
	_piece(
		folder,
		torso,
		"PackTray",
		Vector3.new(2.15, 0.2, 1.15),
		CFrame.new(0, -0.98, d * 0.5 + 0.85),
		OUTLINE
	)

	folder.Parent = character
end

local function _bind(player: Player): ()
	player.CharacterAppearanceLoaded:Connect(function(character: Model)
		_dress(player, character)
	end)
	task.spawn(function()
		local character = player.Character or player.CharacterAdded:Wait()
		local deadline = os.clock() + 8
		while not player:HasAppearanceLoaded() and os.clock() < deadline do
			task.wait(0.2)
		end
		if character.Parent then
			_dress(player, character)
		end
	end)
end

function ScrapOutfitService.init(): ()
	Players.PlayerAdded:Connect(_bind)
	for _, player in Players:GetPlayers() do
		_bind(player)
	end
end

return ScrapOutfitService
