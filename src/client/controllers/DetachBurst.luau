--!strict
-- Ein Teil ist ab: Funken, Zahnraeder und ein grosses "AB!" mit dem Wert.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local MAX_PIECES = 24
local PIECES_PER_BURST = 14
local GOLD = Color3.fromRGB(255, 205, 60)
local OUTLINE = Color3.fromRGB(24, 31, 61)

local DetachBurst = {}

local _live = 0
local _rng = Random.new()

local function _piece(position: Vector3, color: Color3): ()
	if _live >= MAX_PIECES then
		return
	end
	_live += 1
	local part = Instance.new("Part")
	part.Name = "DetachPiece"
	part.Size = Vector3.one * _rng:NextNumber(0.6, 1.3)
	part.Color = color
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.CFrame = CFrame.new(position)
	part.Parent = Workspace

	local angle = _rng:NextNumber(0, math.pi * 2)
	local reach = _rng:NextNumber(5, 11)
	local out = Vector3.new(math.cos(angle) * reach, _rng:NextNumber(2, 9), math.sin(angle) * reach)
	local turn = CFrame.Angles(_rng:NextNumber(-3, 3), _rng:NextNumber(-3, 3), 0)
	local fly = TweenService:Create(
		part,
		TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{
			CFrame = CFrame.new(position + out) * turn,
			Size = Vector3.one * 0.15,
			Transparency = 0.4,
		}
	)
	fly.Completed:Once(function()
		_live -= 1
		part:Destroy()
	end)
	fly:Play()
end

-- Teile, die kurz nacheinander abfallen, zaehlen in EINER Zahl hoch: drei uebereinander
-- gestapelte Zahlen verdeckten die Figur und waren nicht zu lesen.
local COMBINE_SECONDS = 1.1
local _gui: ScreenGui? = nil
local _total = 0
local _token = 0

local function _pop(label: TextLabel, value: number): ()
	_total += value
	label.Text = string.format("AB! +$%d", _total)
	local scale = label:FindFirstChildOfClass("UIScale")
	if scale then
		scale.Scale = 0.6
		TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	end
	_token += 1
	local mine = _token
	task.delay(COMBINE_SECONDS, function()
		if mine == _token and _gui then
			_gui:Destroy()
			_gui = nil
			_total = 0
		end
	end)
end

-- Auf dem Schirm statt in der Welt: so rutscht der Text bei hohen Teilen nie aus dem Bild
local function _popup(position: Vector3, value: number): ()
	if _gui and _gui.Parent then
		local shown = _gui:FindFirstChildOfClass("TextLabel")
		if shown then
			_pop(shown, value)
			return
		end
	end
	local camera = Workspace.CurrentCamera
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not camera or not playerGui then
		return
	end
	local point, onScreen = camera:WorldToViewportPoint(position)
	if point.Z < 0 or (not onScreen and point.Z > 80) then
		return
	end
	local view = camera.ViewportSize
	local x = math.clamp(point.X / view.X, 0.22, 0.78)
	-- die Bildmitte gehoert der Figur und dem Titan: der Text rueckt zur Seite
	if x > 0.34 and x < 0.66 then
		x = if x < 0.5 then 0.34 else 0.66
	end
	local y = math.clamp(point.Y / view.Y, 0.43, 0.52)
	-- am Handy ist links und rechts alles voll: ueber dem Kopf der Figur
	if view.Y < 500 then
		-- unter den Kampf-Bannern, ueber den Meldungen
		x, y = 0.5, 0.52
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "DetachPopupGui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = -1
	gui.Parent = playerGui
	_gui = gui
	_total = 0

	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(x, y)
	label.Size = UDim2.fromOffset(200, 48)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextSize = 30
	label.TextColor3 = GOLD
	label.Parent = gui
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Color = OUTLINE
	stroke.Parent = label
	local pop = Instance.new("UIScale")
	pop.Parent = label
	TweenService:Create(label, TweenInfo.new(1.4), { Position = UDim2.fromScale(x, y - 0.06) })
		:Play()
	_pop(label, value)
end

function DetachBurst.init(): ()
	Remotes.get("PartBurst").OnClientEvent:Connect(function(payload: any)
		if type(payload) ~= "table" or typeof(payload.position) ~= "Vector3" then
			return
		end
		local low = Players.LocalPlayer:GetAttribute("LowVfxMode") == true
		local color = if typeof(payload.color) == "Color3" then payload.color else GOLD
		for i = 1, if low then 5 else PIECES_PER_BURST do
			_piece(payload.position, if i % 2 == 0 then GOLD else color)
		end
		if type(payload.value) == "number" then
			_popup(payload.position, payload.value)
		end
	end)
end

return DetachBurst
