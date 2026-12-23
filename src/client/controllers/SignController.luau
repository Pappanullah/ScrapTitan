--!strict
-- O76 Paket A: ein Welt-Schild, das hinter einer Anzeige liegen wuerde, wird kurz ausgeblendet.
-- Ein halb verdecktes Schild kann am Handy niemand lesen.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local SignController = {}

local TAG = "WorldSign"

local ShopIcons =
	require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("hud"):WaitForChild("ShopIcons"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

local _localPlayer = Players.LocalPlayer
local _signs: { [BillboardGui]: boolean } = {}
local _initialized = false

-- Trifft der Punkt auf etwas Sichtbares im HUD?
local function _isHudAt(playerGui: PlayerGui, x: number, y: number): boolean
	for _, object in playerGui:GetGuiObjectsAtPosition(x, y) do
		if
			object:IsA("TextButton")
			or object:IsA("ImageButton")
			or object.BackgroundTransparency < 0.9
		then
			-- ganzflaechige Schleier zaehlen nicht
			local screen = object:FindFirstAncestorWhichIsA("ScreenGui")
			local camera = workspace.CurrentCamera
			if screen and camera and object.AbsoluteSize.X < camera.ViewportSize.X * 0.9 then
				return true
			end
		end
	end
	return false
end

type Rect = { left: number, top: number, right: number, bottom: number }

-- Die Pixelgroesse, mit der das Schild gebaut wurde (auf kleinen Schirmen wird sie verkleinert)
local _baseSizes: { [BillboardGui]: UDim2 } = {}

-- Stationsschild mit Bild links neben dem Wort
local function _decorate(sign: BillboardGui): ()
	local icon = sign:GetAttribute("Icon")
	local label = sign:FindFirstChildOfClass("TextLabel")
	if type(icon) ~= "string" or not label or label:FindFirstChild("IconHolder") then
		return
	end
	local inset = label:FindFirstChildOfClass("UIPadding")
	if inset then
		inset.PaddingLeft = UDim.new(0.3, 0)
	end
	local holder = Instance.new("Frame")
	holder.Name = "IconHolder"
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Size = UDim2.fromOffset(60, 56)
	holder.BackgroundColor3 = Color3.fromRGB(24, 31, 61)
	holder.ZIndex = 35
	Instance.new("UICorner", holder).CornerRadius = UDim.new(0.3, 0)
	Instance.new("UIScale", holder).Name = "Fit"
	-- Padding des Labels verschiebt Kinder mit: deshalb am Schild selbst befestigen
	holder.Position = UDim2.new(0, 16, 0.5, 0)
	holder.Parent = sign
	ShopIcons.draw(holder, icon, 0)
end

local function _fit(sign: BillboardGui, camera: Camera): ()
	local base = _baseSizes[sign]
	if not base then
		base = sign.Size
		_baseSizes[sign] = base
	end
	local factor = if camera.ViewportSize.Y < 500 then 0.72 else 1
	local holder = sign:FindFirstChild("IconHolder")
	local scale = holder and holder:FindFirstChild("Fit")
	if scale and scale:IsA("UIScale") then
		scale.Scale = 0.7 * factor
	end
	local wanted =
		UDim2.fromOffset(math.round(base.X.Offset * factor), math.round(base.Y.Offset * factor))
	if sign.Size ~= wanted then
		sign.Size = wanted
	end
end

-- Platz des Schilds auf dem Schirm; nil, wenn es nicht zu sehen waere
local function _screenRect(camera: Camera, sign: BillboardGui): (Rect?, number)
	local parent = sign.Adornee or sign.Parent
	if not parent or not parent:IsA("BasePart") then
		return nil, 0
	end
	local world = parent.Position + sign.StudsOffsetWorldSpace + sign.StudsOffset
	local distance = (world - camera.CFrame.Position).Magnitude
	if distance > sign.MaxDistance then
		return nil, distance
	end
	local point, onScreen = camera:WorldToScreenPoint(world)
	if not onScreen then
		return nil, distance
	end
	local halfW = sign.Size.X.Offset / 2
	local halfH = sign.Size.Y.Offset / 2
	return {
		left = point.X - halfW,
		top = point.Y - halfH,
		right = point.X + halfW,
		bottom = point.Y + halfH,
	},
		distance
end

local function _isCovered(playerGui: PlayerGui, rect: Rect): boolean
	-- etwas Abstand, damit ein Schild die Anzeigen auch nicht beruehrt
	local middle = (rect.left + rect.right) / 2
	for _, x in { rect.left - 8, middle, rect.right + 8 } do
		for _, y in { rect.top - 8, rect.bottom + 8 } do
			if _isHudAt(playerGui, x, y) then
				return true
			end
		end
	end
	return false
end

local function _overlaps(a: Rect, b: Rect): boolean
	return a.left < b.right and b.left < a.right and a.top < b.bottom and b.top < a.bottom
end

local function _step(): ()
	local camera = workspace.CurrentCamera
	local playerGui = _localPlayer:FindFirstChildOfClass("PlayerGui")
	if not camera or not playerGui then
		return
	end
	local width = camera.ViewportSize.X
	local visible: { { sign: BillboardGui, rect: Rect, distance: number } } = {}
	for sign in _signs do
		-- Die Bossleiste zeigt den Namen schon: dieses Schild bleibt aus (Attribut HudHidden)
		if sign:GetAttribute("HudHidden") == true then
			if sign.Enabled then
				sign.Enabled = false
			end
			continue
		end
		_fit(sign, camera)
		local rect, distance = _screenRect(camera, sign)
		if rect then
			table.insert(visible, { sign = sign, rect = rect, distance = distance })
		elseif not sign.Enabled then
			sign.Enabled = true
		end
	end
	-- das naechste Schild gewinnt, weiter entfernte weichen
	table.sort(visible, function(a, b)
		return a.distance < b.distance
	end)
	local taken: { Rect } = {}
	for _, entry in visible do
		local rect = entry.rect
		local slack = (rect.right - rect.left) * 0.2
		local enabled = rect.left > -slack
			and rect.right < width + slack
			and not _isCovered(playerGui, rect)
		if enabled then
			for _, other in taken do
				if _overlaps(rect, other) then
					enabled = false
					break
				end
			end
		end
		if enabled then
			table.insert(taken, rect)
		end
		if entry.sign.Enabled ~= enabled then
			entry.sign.Enabled = enabled
		end
	end
end

function SignController.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	local function add(instance: Instance): ()
		if instance:IsA("BillboardGui") then
			_signs[instance] = true
			_decorate(instance)
		end
	end
	CollectionService:GetInstanceAddedSignal(TAG):Connect(add)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(instance: Instance)
		_signs[instance :: any] = nil
		_baseSizes[instance :: any] = nil
	end)
	for _, instance in CollectionService:GetTagged(TAG) do
		add(instance)
	end
	task.spawn(function()
		while true do
			SafeLoop.step("SignController", function()
				task.wait(0.15)
				_step()
			end)
		end
	end)
end

return SignController
