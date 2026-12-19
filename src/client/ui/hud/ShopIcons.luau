--!strict

-- Kleine Bilder fuer Shop, Menue und Skills, aus Formen gebaut (kein Upload noetig).
-- Verstaendlich ohne Lesen.

local ShopIcons = {}

local DARK = Color3.fromRGB(16, 22, 46)
local WHITE = Color3.fromRGB(255, 255, 255)
local STEEL = Color3.fromRGB(214, 222, 240)
local YELLOW = Color3.fromRGB(255, 214, 64)
local BROWN = Color3.fromRGB(150, 92, 44)
local TAN = Color3.fromRGB(226, 160, 84)
local RED = Color3.fromRGB(232, 58, 68)

local function _shape(
	parent: Instance,
	x: number,
	y: number,
	width: number,
	height: number,
	color: Color3,
	round: number,
	rotation: number?
): Frame
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromOffset(x, y)
	f.Size = UDim2.fromOffset(width, height)
	f.BackgroundColor3 = color
	f.BorderSizePixel = 0
	f.Rotation = rotation or 0
	f.ZIndex = 35
	f.Parent = parent
	if round > 0 then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, round)
		corner.Parent = f
	end
	local stroke = Instance.new("UIStroke")
	stroke.Color = DARK
	stroke.Thickness = 2
	stroke.Parent = f
	return f
end

local DRAW: { [string]: (Frame) -> () } = {
	CutterPower = function(box: Frame)
		_shape(box, 46, 44, 12, 26, BROWN, 4, -45)
		for i = 0, 3 do
			_shape(box, 28, 28, 40, 40, STEEL, 3, i * 22.5)
		end
		_shape(box, 28, 28, 36, 36, STEEL, 18)
		_shape(box, 28, 28, 14, 14, YELLOW, 7)
	end,
	CarryCapacity = function(box: Frame)
		_shape(box, 30, 12, 20, 14, TAN, 7)
		_shape(box, 30, 33, 42, 44, TAN, 12)
		_shape(box, 30, 21, 42, 18, BROWN, 8)
		_shape(box, 30, 27, 10, 10, YELLOW, 3)
		_shape(box, 30, 43, 28, 18, BROWN, 6)
	end,
	WalkSpeed = function(box: Frame)
		for i = 0, 2 do
			_shape(box, 9 + i * 2, 22 + i * 12, 16 - i * 3, 5, WHITE, 3)
		end
		_shape(box, 33, 23, 18, 30, RED, 6)
		_shape(box, 39, 39, 36, 17, RED, 8)
		_shape(box, 39, 49, 40, 7, WHITE, 3)
		_shape(box, 33, 13, 22, 8, WHITE, 4)
	end,
	MagnetRadius = function(box: Frame)
		_shape(box, 30, 24, 44, 40, RED, 20)
		_shape(box, 16, 34, 16, 28, RED, 0)
		_shape(box, 44, 34, 16, 28, RED, 0)
		-- Loch in der Mitte: Kartenfarbe nachgezeichnet
		local behind = (box.Parent :: GuiObject).BackgroundColor3
		local hole = _shape(box, 30, 34, 12, 30, behind, 6)
		hole.ZIndex = 36
		_shape(box, 16, 49, 16, 10, STEEL, 0).ZIndex = 37
		_shape(box, 44, 49, 16, 10, STEEL, 0).ZIndex = 37
	end,
}

local BLUE = Color3.fromRGB(62, 146, 255)
local GREEN = Color3.fromRGB(70, 214, 110)
local PINK = Color3.fromRGB(255, 120, 190)

-- Muenze mit Glanz
local function _coin(box: Frame, x: number, y: number, size: number)
	_shape(box, x, y, size, size, YELLOW, size // 2)
	_shape(box, x, y, size // 2, size // 2, Color3.fromRGB(255, 240, 150), size // 4)
end

-- Krabbe: Panzer, Augen, zwei Scheren
local function _crab(box: Frame, color: Color3)
	for _, side in { -1, 1 } do
		_shape(box, 30 + side * 21, 18, 16, 16, color, 8)
		_shape(box, 30 + side * 17, 30, 7, 18, color, 3, side * 35)
		_shape(box, 30 + side * 16, 46, 7, 14, color, 3, side * -30)
		_shape(box, 30 + side * 8, 20, 9, 9, WHITE, 5)
	end
	_shape(box, 30, 36, 38, 24, color, 12)
end

-- Fuenfzackiger Stern aus drei gedrehten Balken
local function _star(box: Frame, x: number, y: number, size: number, color: Color3)
	for i = 0, 3 do
		_shape(box, x, y, size, size // 4, color, size // 8, i * 45)
	end
	_shape(box, x, y, size // 2, size // 2, color, size // 4)
end

DRAW.Scav_CutSpeed = function(box: Frame)
	-- Blitz ueber Saegeblatt: schneller schneiden
	for i = 0, 3 do
		_shape(box, 30, 30, 46, 10, STEEL, 3, i * 45)
	end
	_shape(box, 30, 30, 32, 32, STEEL, 16)
	_shape(box, 35, 19, 12, 30, YELLOW, 2, 30)
	_shape(box, 26, 39, 12, 30, YELLOW, 2, 30)
end
DRAW.Phan_StealthDur = function(box: Frame)
	-- Wirbel: Ringe ziehen die Beute nach innen
	_shape(box, 30, 30, 52, 52, BLUE, 26)
	_shape(box, 30, 30, 38, 38, WHITE, 19)
	_shape(box, 30, 30, 26, 26, BLUE, 13)
	_shape(box, 30, 30, 14, 14, YELLOW, 7)
	_shape(box, 49, 11, 14, 14, YELLOW, 3, 45)
end
DRAW.Phan_CoreSpeed = function(box: Frame)
	-- Kern mit Fluegeln: tragen ohne Gewicht
	for _, side in { -1, 1 } do
		for i = 0, 2 do
			_shape(box, 30 + side * (19 - i * 2), 17 + i * 10, 22 - i * 4, 8, WHITE, 4, side * -20)
		end
	end
	_shape(box, 30, 34, 26, 26, GREEN, 13)
	_shape(box, 30, 34, 12, 12, YELLOW, 6)
end
DRAW.Scav_CritChance = function(box: Frame)
	-- Zielscheibe: Volltreffer
	_shape(box, 30, 28, 50, 50, RED, 25)
	_shape(box, 30, 28, 34, 34, WHITE, 17)
	_shape(box, 30, 28, 18, 18, RED, 9)
	_shape(box, 41, 17, 30, 6, YELLOW, 3, -45)
end
DRAW.Scav_MutationLuck = function(box: Frame)
	_shape(box, 36, 44, 6, 22, GREEN, 3, -35)
	for _, leaf in { { 20, 18 }, { 40, 18 }, { 20, 36 }, { 40, 36 } } do
		_shape(box, leaf[1], leaf[2], 22, 22, GREEN, 11)
	end
	_shape(box, 30, 27, 10, 10, YELLOW, 5)
end
DRAW.Scav_DoubleDrop = function(box: Frame)
	_shape(box, 22, 22, 30, 30, BLUE, 6, -10)
	_shape(box, 38, 36, 30, 30, YELLOW, 6, 8)
	_shape(box, 38, 36, 30, 7, BROWN, 0, 8)
end
DRAW.Phan_Cooldown = function(box: Frame)
	for i = 0, 1 do
		local y = 18 + i * 20
		_shape(box, 20, y, 30, 11, GREEN, 5, -40)
		_shape(box, 40, y, 30, 11, GREEN, 5, 40)
	end
end
DRAW.Phan_VaultBreak = function(box: Frame)
	-- Krabbe mit Treffer-Stern
	_crab(box, RED)
	_star(box, 46, 15, 24, YELLOW)
end
DRAW.Tyc_Overcharge = function(box: Frame)
	-- Krabbe mit Muenze: Praemie
	_crab(box, RED)
	_coin(box, 44, 44, 28)
end
DRAW.Tyc_Passive = function(box: Frame)
	for i = 0, 2 do
		_shape(box, 22, 46 - i * 9, 34, 10, YELLOW, 5)
	end
	_coin(box, 42, 20, 28)
end
DRAW.Tyc_TurretPower = function(box: Frame)
	_coin(box, 30, 28, 46)
	_shape(box, 45, 13, 22, 8, GREEN, 3)
	_shape(box, 45, 13, 8, 22, GREEN, 3)
end
DRAW.Tyc_BonusSocket = function(box: Frame)
	_shape(box, 30, 30, 46, 46, BLUE, 12)
	_shape(box, 30, 30, 28, 10, WHITE, 4)
	_shape(box, 30, 30, 10, 28, WHITE, 4)
end

DRAW.GoldScrew = function(box: Frame)
	-- schraege Goldschraube mit Glitzer
	for i = 0, 3 do
		_shape(box, 24 + i * 5, 32 + i * 5, 20 - i * 2, 6, WHITE, 2, -45)
	end
	_shape(box, 25, 33, 12, 26, YELLOW, 3, -45)
	_shape(box, 19, 18, 30, 30, YELLOW, 15)
	_shape(box, 19, 18, 20, 5, BROWN, 2, 45)
	_shape(box, 19, 18, 20, 5, BROWN, 2, -45)
	_star(box, 46, 14, 18, WHITE)
end

-- Menue-Kacheln
DRAW.Index = function(box: Frame)
	_shape(box, 30, 29, 44, 48, BLUE, 8)
	_shape(box, 12, 29, 7, 48, WHITE, 3)
	-- vier Sammelbilder, eins fehlt noch
	for i, color in { YELLOW, GREEN, RED, DARK } do
		_shape(box, 27 + ((i - 1) % 2) * 15, 21 + ((i - 1) // 2) * 17, 11, 13, color, 2)
	end
end
DRAW.Quests = function(box: Frame)
	_shape(box, 30, 30, 42, 50, TAN, 8)
	_shape(box, 30, 32, 32, 40, WHITE, 4)
	_shape(box, 30, 7, 20, 10, STEEL, 4)
	for i = 0, 2 do
		_shape(box, 20, 21 + i * 11, 7, 7, GREEN, 2)
		_shape(box, 35, 21 + i * 11, 18, 5, DARK, 2)
	end
end
DRAW.Daily = function(box: Frame)
	_shape(box, 30, 38, 40, 30, PINK, 6)
	_shape(box, 30, 22, 48, 13, PINK, 4)
	_shape(box, 30, 34, 10, 38, YELLOW, 0)
	_shape(box, 22, 11, 16, 12, YELLOW, 6, 25)
	_shape(box, 38, 11, 16, 12, YELLOW, 6, -25)
end
DRAW.Style = function(box: Frame)
	_shape(box, 38, 20, 12, 36, BROWN, 4, 45)
	_shape(box, 24, 34, 18, 14, STEEL, 3, 45)
	_shape(box, 16, 43, 22, 18, PINK, 9, 45)
end
DRAW.Skills = function(box: Frame)
	-- kleiner Baum aus Punkten: Skillbaum
	_shape(box, 21, 25, 6, 26, WHITE, 2, 38)
	_shape(box, 39, 25, 6, 26, WHITE, 2, -38)
	_shape(box, 30, 14, 22, 22, YELLOW, 11)
	_shape(box, 13, 42, 20, 20, GREEN, 10)
	_shape(box, 47, 42, 20, 20, BLUE, 10)
end
DRAW.Invite = function(box: Frame)
	for _, friend in { { 19, BLUE }, { 41, GREEN } } do
		local x = friend[1] :: number
		local color = friend[2] :: Color3
		_shape(box, x, 40, 24, 24, color, 10)
		_shape(box, x, 18, 20, 20, TAN, 10)
	end
end

DRAW.Drone = function(box: Frame)
	for _, x in { 12, 48 } do
		_shape(box, x, 18, 22, 6, STEEL, 3)
		_shape(box, x, 25, 6, 12, DARK, 2)
	end
	_shape(box, 30, 32, 44, 10, BLUE, 5)
	_shape(box, 30, 36, 26, 24, BLUE, 10)
	_shape(box, 30, 36, 12, 12, YELLOW, 6)
end

DRAW.Shop = function(box: Frame)
	-- Einkaufswagen
	_shape(box, 10, 12, 18, 7, WHITE, 3)
	_shape(box, 34, 26, 40, 26, WHITE, 7)
	_shape(box, 34, 26, 26, 6, BLUE, 3)
	_shape(box, 22, 46, 13, 13, STEEL, 7)
	_shape(box, 45, 46, 13, 13, STEEL, 7)
end
DRAW.Gear = function(box: Frame)
	for i = 0, 3 do
		_shape(box, 30, 28, 52, 12, STEEL, 3, i * 45)
	end
	_shape(box, 30, 28, 38, 38, STEEL, 19)
	_shape(box, 30, 28, 14, 14, DARK, 7)
end
DRAW.More = function(box: Frame)
	for i, color in { RED, YELLOW, GREEN, BLUE } do
		_shape(box, 18 + ((i - 1) % 2) * 24, 16 + ((i - 1) // 2) * 24, 20, 20, color, 6)
	end
end

--- Zeichnet das Bild mittig oben in die Karte. false, wenn es keins gibt.
DRAW.GiftCoin = function(box: Frame)
	_coin(box, 30, 28, 44)
end
DRAW.GiftCoins = function(box: Frame)
	_coin(box, 18, 34, 32)
	_coin(box, 42, 34, 32)
	_coin(box, 30, 20, 36)
end
DRAW.GiftCore = function(box: Frame)
	_shape(box, 30, 28, 50, 50, DARK, 25)
	_shape(box, 30, 28, 42, 42, YELLOW, 21)
	_shape(box, 30, 28, 24, 24, BLUE, 4, 45)
	_shape(box, 26, 24, 8, 8, WHITE, 2, 45)
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AsphaltUiAssets = require(
	ReplicatedStorage:WaitForChild("Shared"):WaitForChild("config"):WaitForChild("AsphaltUiAssets")
)

local ASPHALT_ICON_MAP: { [string]: string } = {
	CutterPower = "icon_cutter_t1",
	CarryCapacity = "icon_backpack",
	WalkSpeed = "icon_boost_speed",
	MagnetRadius = "icon_magnet",
	Shop = "icon_shop",
	More = "icon_settings",
	Index = "icon_index",
	Quests = "icon_quests",
	Daily = "icon_daily",
	Style = "icon_vip_crown",
	Skills = "icon_rebirth",
	Invite = "icon_trade",
	Drones = "icon_pets",
	Map = "icon_map",
	Gear = "icon_gear",
	Pass = "icon_pass",
	Codes = "icon_codes",
	Leaderboard = "icon_leaderboard",
	Playtime = "icon_playtime",
	Core = "icon_titan_core",
	Boss = "icon_boss_kraken",
}

function ShopIcons.draw(parent: GuiObject, id: string, y: number): boolean
	local asphaltKey = ASPHALT_ICON_MAP[id]
	if asphaltKey then
		local assetId = AsphaltUiAssets.get(asphaltKey)
		if assetId ~= "" then
			local holder = Instance.new("Frame")
			holder.Name = "Icon"
			holder.AnchorPoint = Vector2.new(0.5, 0)
			holder.Position = UDim2.new(0.5, 0, 0, y)
			holder.Size = UDim2.fromOffset(60, 56)
			holder.BackgroundTransparency = 1
			holder.ZIndex = 36
			holder.Parent = parent

			local img = Instance.new("ImageLabel")
			img.Name = "AsphaltImg"
			img.AnchorPoint = Vector2.new(0.5, 0.5)
			img.Position = UDim2.fromScale(0.5, 0.5)
			img.Size = UDim2.fromOffset(56, 56)
			img.BackgroundTransparency = 1
			img.Image = assetId
			img.ScaleType = Enum.ScaleType.Fit
			img.ZIndex = 36
			img.Active = false
			img.Parent = holder
			return true
		end
	end

	local draw = DRAW[id]
	if not draw then
		return false
	end
	local box = Instance.new("Frame")
	box.Name = "Icon"
	box.AnchorPoint = Vector2.new(0.5, 0)
	box.Position = UDim2.new(0.5, 0, 0, y)
	box.Size = UDim2.fromOffset(60, 56)
	box.BackgroundTransparency = 1
	box.ZIndex = 35
	box.Parent = parent
	draw(box)
	return true
end

return ShopIcons
