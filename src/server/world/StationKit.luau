--!strict
-- O76 P3: gemeinsame Bausteine fuer Insel und Stationen

local StationKit = {}

StationKit.OUTLINE = Color3.fromRGB(20, 24, 36) -- #141824
StationKit.METAL = Color3.fromRGB(143, 160, 189) -- #8FA0BD
StationKit.WOOD = Color3.fromRGB(216, 154, 91) -- #D89A5B
StationKit.PATH = Color3.fromRGB(255, 233, 176) -- #FFE9B0
StationKit.ORANGE = Color3.fromRGB(255, 138, 31) -- #FF8A1F
StationKit.BLUE = Color3.fromRGB(30, 167, 255) -- #1EA7FF
StationKit.MONEY = Color3.fromRGB(53, 201, 74) -- #35C94A
StationKit.LIGHT = Color3.fromRGB(237, 232, 218) -- #EDE8DA

function StationKit.part(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cf
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Anchored = true
	part.Parent = parent
	return part
end

-- Flache Scheibe, deren Oberseite auf der Hoehe "top" liegt
function StationKit.disc(
	parent: Instance,
	name: string,
	radius: number,
	thickness: number,
	center: Vector3,
	top: number,
	color: Color3
): Part
	local cf = CFrame.new(center.X, top - thickness / 2, center.Z)
		* CFrame.Angles(0, 0, math.pi / 2)
	local size = Vector3.new(thickness, radius * 2, radius * 2)
	local part = StationKit.part(parent, name, size, cf, color)
	part.Shape = Enum.PartType.Cylinder
	return part
end

-- Ein Schild je Station: Symbol und ein Wort, nur in der Naehe sichtbar
function StationKit.sign(
	adornee: BasePart,
	text: string,
	color: Color3,
	height: number,
	maxDistance: number,
	icon: string?
): ()
	local sign = Instance.new("BillboardGui")
	sign.Name = "StationSign"
	-- feste Pixelgroesse: aus der Naehe wird das Schild nicht riesig
	sign.Size = UDim2.fromOffset(140, 34)
	sign.StudsOffsetWorldSpace = Vector3.new(0, height, 0)
	sign.LightInfluence = 0
	-- nur in der Naehe, damit die Schilder den Titan nicht verdecken
	sign.MaxDistance = math.min(maxDistance, 55)
	sign.Parent = adornee
	-- SignController blendet verdeckte Schilder aus
	sign:AddTag("WorldSign")
	-- das Bild dazu zeichnet der Client (SignController)
	sign:SetAttribute("Icon", icon)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	-- Schild in der Stationsfarbe mit dunklem Rand statt schwarzem Kasten
	label.BackgroundColor3 = color
	label.Text = text
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeColor3 = StationKit.OUTLINE
	label.TextStrokeTransparency = 0
	label.TextScaled = true
	label.Font = Enum.Font.GothamBlack
	label.Parent = sign

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.3, 0)
	corner.Parent = label

	local border = Instance.new("UIStroke")
	border.Thickness = 3
	border.Color = StationKit.OUTLINE
	border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	border.Parent = label

	local inset = Instance.new("UIPadding")
	inset.PaddingLeft = UDim.new(0.06, 0)
	inset.PaddingRight = UDim.new(0.06, 0)
	inset.PaddingTop = UDim.new(0.12, 0)
	inset.PaddingBottom = UDim.new(0.12, 0)
	inset.Parent = label
end

return StationKit
