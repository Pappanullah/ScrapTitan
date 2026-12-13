--!strict
-- Zeigt das Luftschiff (nur Optik, fliegt ueberall gleich nach der Serverzeit).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AirshipPath = require(Shared:WaitForChild("config"):WaitForChild("AirshipPath"))

local AirshipController = {}

local RED = Color3.fromRGB(235, 66, 66)
local CREAM = Color3.fromRGB(255, 236, 190)
local GOLD = Color3.fromRGB(255, 196, 40)
local WOOD = Color3.fromRGB(150, 92, 52)
local DARK = Color3.fromRGB(40, 48, 84)

local _initialized = false

local function _part(model: Model, size: Vector3, cf: CFrame, color: Color3): Part
	local part = Instance.new("Part")
	part.Size = size
	part.CFrame = cf
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Parent = model
	return part
end

local function _ellipsoid(model: Model, size: Vector3, cf: CFrame, color: Color3): Part
	local part = _part(model, size, cf, color)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = part
	return part
end

local function _sign(board: Part, face: Enum.NormalId): ()
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 20
	gui.LightInfluence = 0
	gui.MaxDistance = 600
	gui.Parent = board
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.FredokaOne
	label.Text = "SCRAP TITAN"
	label.TextScaled = true
	label.TextColor3 = DARK
	label.Parent = gui
end

-- Bug zeigt nach -Z (LookVector)
local function _build(): (Model, { { part: Part, offset: CFrame } })
	local model = Instance.new("Model")
	model.Name = "Airship"
	local o = CFrame.new()
	_ellipsoid(model, Vector3.new(22, 20, 52), o, RED)
	for _, z in { -12, 0, 12 } do
		local squeeze = 1 - (z / 30) ^ 2
		_ellipsoid(
			model,
			Vector3.new(22.6 * math.sqrt(squeeze), 20.6 * math.sqrt(squeeze), 4),
			o * CFrame.new(0, 0, z),
			CREAM
		)
	end
	_ellipsoid(model, Vector3.new(7, 6.4, 6), o * CFrame.new(0, 0, -24), GOLD)
	-- Leitwerk
	_part(model, Vector3.new(1, 10, 9), o * CFrame.new(0, 10, 22), GOLD)
	_part(model, Vector3.new(1, 10, 9), o * CFrame.new(0, -9, 22), GOLD)
	_part(model, Vector3.new(26, 1, 9), o * CFrame.new(0, 0, 22), GOLD)
	-- Gondel
	_part(model, Vector3.new(8, 5, 16), o * CFrame.new(0, -14.5, 0), WOOD)
	_part(model, Vector3.new(9, 1, 17), o * CFrame.new(0, -12, 0), DARK)
	_part(model, Vector3.new(8.4, 2, 13), o * CFrame.new(0, -13.6, 0), CREAM)
	for _, z in { -6, 6 } do
		_part(model, Vector3.new(0.5, 4, 0.5), o * CFrame.new(0, -10.5, z), DARK)
	end
	for _, side in { -1, 1 } do
		local board =
			_part(model, Vector3.new(0.4, 6, 26), o * CFrame.new(side * 12, 0, -1), CREAM)
		_sign(board, if side > 0 then Enum.NormalId.Right else Enum.NormalId.Left)
	end
	local blades: { { part: Part, offset: CFrame } } = {}
	local hub = CFrame.new(0, -14.5, 9)
	for i = 0, 2 do
		local offset = CFrame.Angles(0, 0, i * math.pi / 3)
		local blade = _part(model, Vector3.new(7, 0.9, 0.4), hub * offset, DARK)
		table.insert(blades, { part = blade, offset = offset })
	end
	model.WorldPivot = o
	return model, blades
end

function AirshipController.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	local model, blades = _build()
	model.Parent = Workspace
	local spin = 0
	RunService.RenderStepped:Connect(function(dt: number)
		local cf = AirshipPath.at(Workspace:GetServerTimeNow())
		model:PivotTo(cf)
		spin += dt * 14
		local hub = cf * CFrame.new(0, -14.5, 9)
		for _, blade in blades do
			blade.part.CFrame = hub * CFrame.Angles(0, 0, spin) * blade.offset
		end
	end)
end

return AirshipController
