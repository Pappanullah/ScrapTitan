--!strict
-- Spielplatz auf der Schrottinsel: drei Trampoline mit Muenzen in der Luft.
-- Nur Aufbau; Huepfen macht das Geraet (PlayFun), Muenzen prueft BonusCoinService.

local CollectionService = game:GetService("CollectionService")

local Scenery = require(script.Parent:WaitForChild("SceneryKit"))

local Playground = {}

-- Mitte des Spielplatzes (auch IslandDecor haelt ihn frei)
Playground.X = 106
Playground.Z = -28

local YELLOW = Color3.fromRGB(255, 208, 56)
local DARK = Color3.fromRGB(44, 52, 82)
local WHITE = Color3.fromRGB(255, 255, 255)
local RIMS = {
	Color3.fromRGB(235, 66, 74),
	Color3.fromRGB(56, 140, 255),
	Color3.fromRGB(70, 206, 110),
}
local SPOTS = { Vector2.new(-8, -6), Vector2.new(8, -4), Vector2.new(-1, 9) }
local MAT_RADIUS = 5
local COIN_HEIGHT = 24 -- erst der dritte Sprung reicht so hoch

--- Goldmuenze, die der BonusCoinService vergibt
function Playground.coin(
	parent: Instance,
	id: string,
	reward: number,
	at: Vector3,
	facing: Vector3
): ()
	local coin = Scenery.disc(parent, "Muenze", 1.8, 0.6, at, at.Y + 0.3, YELLOW)
	coin.CFrame = CFrame.lookAt(at, at + facing) * CFrame.Angles(0, math.rad(90), 0)
	coin.Material = Enum.Material.Neon
	coin.CanCollide = false
	coin:SetAttribute("CoinId", id)
	coin:SetAttribute("Reward", reward)
	-- Dollar-Zeichen auf beiden Seiten: sonst nur eine gelbe Scheibe am Himmel
	for _, face in { Enum.NormalId.Left, Enum.NormalId.Right } do
		local gui = Instance.new("SurfaceGui")
		gui.Name = "CoinMark"
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 30
		gui.LightInfluence = 0
		local mark = Instance.new("TextLabel")
		mark.BackgroundTransparency = 1
		mark.Size = UDim2.fromScale(1, 1)
		mark.Font = Enum.Font.FredokaOne
		mark.TextScaled = true
		mark.TextColor3 = Color3.fromRGB(150, 96, 8)
		mark.Text = "$"
		mark.Parent = gui
		gui.Parent = coin
	end
	Scenery.spin(coin, Vector3.new(0, 90, 0))
	CollectionService:AddTag(coin, "BonusCoin")
end

local function _sign(anchor: BasePart): ()
	local gui = Instance.new("BillboardGui")
	gui.Name = "PlaygroundSign"
	gui.Size = UDim2.fromScale(18, 4)
	gui.MaxDistance = 220
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = YELLOW
	label.TextStrokeColor3 = DARK
	label.TextStrokeTransparency = 0
	label.Text = "TRAMPOLINE"
	label.Parent = gui
	gui.Parent = anchor
end

function Playground.build(folder: Instance, top: number): ()
	local root = Instance.new("Folder")
	root.Name = "Spielplatz"
	root.Parent = folder
	local center = Vector3.new(Playground.X, top, Playground.Z)

	for i, spot in SPOTS do
		local at = center + Vector3.new(spot.X, 0, spot.Y)
		for leg = 0, 5 do
			local angle = leg / 6 * math.pi * 2
			local foot = at + Vector3.new(math.cos(angle), 0, math.sin(angle)) * (MAT_RADIUS + 0.4)
			local post = Scenery.deco(
				root,
				"Stuetze",
				Vector3.new(0.6, 1.2, 0.6),
				CFrame.new(foot + Vector3.new(0, 0.6, 0)),
				DARK
			)
			post.CanCollide = false
		end
		Scenery.disc(root, "Rand", MAT_RADIUS + 0.9, 0.5, at, top + 1.1, RIMS[i])
		local mat = Scenery.disc(root, "Sprungtuch", MAT_RADIUS, 0.4, at, top + 1.3, DARK)
		CollectionService:AddTag(mat, "Trampoline")
		local ring = Scenery.disc(root, "Mitte", 1.6, 0.1, at, top + 1.36, WHITE)
		ring.CanCollide = false
		Playground.coin(
			root,
			"Sprung" .. tostring(i),
			15,
			at + Vector3.new(0, COIN_HEIGHT, 0),
			Vector3.zAxis
		)
	end

	local post = Scenery.deco(
		root,
		"Schildpfosten",
		Vector3.new(1, 9, 1),
		CFrame.new(center + Vector3.new(-14, 4.5, 0)),
		RIMS[1]
	)
	local board = Scenery.deco(
		root,
		"Schildhalter",
		Vector3.new(1, 1, 8),
		CFrame.new(post.Position + Vector3.new(0, 5, 0)),
		WHITE
	)
	board.CanCollide = false
	_sign(board)
end

return Playground
