--!strict

-- Kleine Bilder fuer die vier Shop-Karten, aus Formen gebaut (kein Upload noetig):
-- Saege, Rucksack, Schuh, Magnet. Verstaendlich ohne Lesen.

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
		local hole = _shape(box, 30, 34, 12, 30, Color3.fromRGB(184, 104, 255), 6)
		hole.ZIndex = 36
		_shape(box, 16, 49, 16, 10, STEEL, 0).ZIndex = 37
		_shape(box, 44, 49, 16, 10, STEEL, 0).ZIndex = 37
	end,
}

--- Zeichnet das Bild mittig oben in die Karte. false, wenn es keins gibt.
function ShopIcons.draw(parent: GuiObject, id: string, y: number): boolean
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
