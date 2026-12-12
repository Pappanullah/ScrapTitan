--!strict
-- O76 Paket A: ein Welt-Schild, das hinter einer Anzeige liegen wuerde, wird kurz ausgeblendet.
-- Ein halb verdecktes Schild kann am Handy niemand lesen.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local SignController = {}

local TAG = "WorldSign"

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

local function _isCovered(playerGui: PlayerGui, camera: Camera, sign: BillboardGui): boolean
	local parent = sign.Adornee or sign.Parent
	if not parent or not parent:IsA("BasePart") then
		return false
	end
	local world = parent.Position + sign.StudsOffsetWorldSpace + sign.StudsOffset
	local point, onScreen = camera:WorldToScreenPoint(world)
	if not onScreen then
		return false
	end
	-- etwas Abstand, damit ein Schild die Anzeigen auch nicht beruehrt
	local halfW = sign.Size.X.Offset / 2 + 8
	local halfH = sign.Size.Y.Offset / 2 + 8
	for _, dx in { -halfW, 0, halfW } do
		for _, dy in { -halfH, halfH } do
			if _isHudAt(playerGui, point.X + dx, point.Y + dy) then
				return true
			end
		end
	end
	return false
end

local function _step(): ()
	local camera = workspace.CurrentCamera
	local playerGui = _localPlayer:FindFirstChildOfClass("PlayerGui")
	if not camera or not playerGui then
		return
	end
	for sign in _signs do
		local enabled = not _isCovered(playerGui, camera, sign)
		if sign.Enabled ~= enabled then
			sign.Enabled = enabled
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
		end
	end
	CollectionService:GetInstanceAddedSignal(TAG):Connect(add)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(instance: Instance)
		_signs[instance :: any] = nil
	end)
	for _, instance in CollectionService:GetTagged(TAG) do
		add(instance)
	end
	task.spawn(function()
		while true do
			task.wait(0.15)
			_step()
		end
	end)
end

return SignController
