--!strict
-- Riesenrad mitfahren: auf den Steg stellen, die naechste Gondel nimmt mit.
-- Springen steigt aus, nach einer Runde ist man von selbst wieder unten.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local UiTheme = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("UiTheme"))

local FerrisRide = {}

local ROUND_SECONDS = 40
local SEAT_HEIGHT = 0.5 -- Huefte ueber der Gondelmitte

local _localPlayer = Players.LocalPlayer
local _initialized = false
local _gondola: Instance? = nil
local _since = 0
-- erst den Steg verlassen, bevor die naechste Fahrt beginnt
local _mustLeave = false
local _exitGui: ScreenGui? = nil

local function _character(): (Humanoid?, BasePart?)
	local character = _localPlayer.Character
	if not character then
		return nil, nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
		return nil, nil
	end
	return humanoid, root
end

local function _station(): BasePart?
	local tagged = CollectionService:GetTagged("FerrisStation")[1]
	return if tagged and tagged:IsA("BasePart") then tagged else nil
end

-- Der Boden der Gondel sagt, wo sie gerade ist (der Modell-Pivot bleibt stehen)
local function _center(gondola: Instance): Vector3?
	local floor = gondola:FindFirstChild("Boden")
	return if floor and floor:IsA("BasePart") then floor.Position + Vector3.new(0, 2.2, 0) else nil
end

local function _showExit(visible: boolean): ()
	if _exitGui then
		_exitGui.Enabled = visible
	end
end

local function _leave(): ()
	if not _gondola then
		return
	end
	_showExit(false)
	_gondola = nil
	_mustLeave = true
	local humanoid, root = _character()
	local station = _station()
	if not humanoid or not root or not station then
		return
	end
	humanoid.Sit = false
	local forward = station:GetAttribute("Forward")
	if typeof(forward) == "Vector3" then
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.new(station.Position + forward * 10 + Vector3.new(0, 4, 0))
	end
end

-- Eigener Knopf: am Handy findet man so sicher wieder heraus
local function _buildExit(): ()
	local gui = Instance.new("ScreenGui")
	gui.Name = "FerrisExitGui"
	gui.ResetOnSpawn = false
	gui.Enabled = false
	local button = UiTheme.createTacticalButton(
		gui,
		"FerrisExit",
		"AUSSTEIGEN",
		UiTheme.COLORS.ACCENT_DANGER,
		UiTheme.COLORS.TEXT_MAIN,
		UDim2.fromOffset(150, 46),
		UiTheme.COLORS.OUTLINE
	)
	button.AnchorPoint = Vector2.new(0, 0.5)
	button.Position = UDim2.new(0, 10, 0.6, 0)
	button.Activated:Connect(_leave)
	gui.Parent = _localPlayer:WaitForChild("PlayerGui")
	_exitGui = gui
end

-- Muenze oben: ausblenden, solange sie fuer mich eingesammelt ist
local function _showCoin(): ()
	local coin = CollectionService:GetTagged("FerrisCoin")[1]
	if coin and coin:IsA("BasePart") then
		coin.LocalTransparencyModifier = if _localPlayer:GetAttribute("FerrisCoinTaken")
			then 1
			else 0
	end
end

local function _step(): ()
	_showCoin()
	local humanoid, root = _character()
	local station = _station()
	if not humanoid or not root or not station then
		_gondola = nil
		_showExit(false)
		return
	end

	local gondola = _gondola
	if gondola then
		local center = _center(gondola)
		if not center or os.clock() - _since >= ROUND_SECONDS then
			_leave()
			return
		end
		local forward = station:GetAttribute("Forward")
		local look = if typeof(forward) == "Vector3" then forward else Vector3.zAxis
		local seat = center + Vector3.new(0, SEAT_HEIGHT, 0)
		humanoid.Sit = true
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		root.CFrame = CFrame.lookAt(seat, seat + look)
		return
	end

	local offset = root.Position - station.Position
	local onStation = Vector2.new(offset.X, offset.Z).Magnitude < 6 and math.abs(offset.Y) < 8
	if not onStation then
		_mustLeave = false
		return
	end
	if _mustLeave then
		return
	end
	for _, tagged in CollectionService:GetTagged("FerrisGondola") do
		local at = _center(tagged)
		if at then
			local gap = Vector2.new(at.X - station.Position.X, at.Z - station.Position.Z).Magnitude
			if gap < 2.5 and at.Y - station.Position.Y < 6 then
				_gondola = tagged
				_since = os.clock()
				_showExit(true)
				return
			end
		end
	end
end

function FerrisRide.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	_buildExit()
	RunService.Heartbeat:Connect(_step)
	UserInputService.JumpRequest:Connect(function()
		-- kurz warten: wer beim Einsteigen noch die Sprungtaste haelt, bleibt sitzen
		if _gondola and os.clock() - _since > 1 then
			_leave()
		end
	end)
end

return FerrisRide
