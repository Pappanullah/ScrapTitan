--!strict
-- Das Luftschiff wirft Pakete ab. Wer zuerst hinlaeuft, oeffnet es: alle in der Naehe bekommen Geld.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AirshipPath = require(Shared:WaitForChild("config"):WaitForChild("AirshipPath"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

local AirshipDropService = {}

local FIRST_AFTER = 45
local EVERY = 110
local FALL_SECONDS = 6
local STAY_SECONDS = 40
local OPEN_REACH = 8
local SHARE_REACH = 26
local REWARD = 120
local LAND_RADII = { 70, 85, 55, 100 }

local ORANGE = Color3.fromRGB(255, 140, 40)
local CREAM = Color3.fromRGB(255, 236, 190)
local GOLD = Color3.fromRGB(255, 214, 70)
local RED = Color3.fromRGB(235, 66, 66)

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
	part:SetAttribute("KeepColor", true)
	part.Parent = model
	return part
end

-- Kiste mit Band, darueber der Fallschirm
local function _crate(): (Model, Model)
	local model = Instance.new("Model")
	model.Name = "AirDrop"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local o = CFrame.new()
	_part(model, Vector3.new(5, 4.4, 5), o * CFrame.new(0, 2.2, 0), ORANGE)
	_part(model, Vector3.new(5.2, 4.6, 1), o * CFrame.new(0, 2.2, 0), GOLD)
	_part(model, Vector3.new(1, 4.6, 5.2), o * CFrame.new(0, 2.2, 0), GOLD)
	_part(model, Vector3.new(2.4, 1, 1.2), o * CFrame.new(0, 5, 0), GOLD)

	local chute = Instance.new("Model")
	chute.Name = "Chute"
	for i, color in { RED, CREAM, RED, CREAM, RED, CREAM } do
		local angle = i * math.pi / 3
		local panel = _part(
			chute,
			Vector3.new(6, 1, 5),
			o
				* CFrame.new(0, 13, 0)
				* CFrame.Angles(0, angle, 0)
				* CFrame.new(0, 0, -3)
				* CFrame.Angles(-0.45, 0, 0),
			color
		)
		panel.CastShadow = false
		_part(
			chute,
			Vector3.new(0.15, 9, 0.15),
			o * CFrame.Angles(0, angle, 0) * CFrame.new(0, 8.4, -2.6) * CFrame.Angles(-0.35, 0, 0),
			CREAM
		)
	end
	chute.Parent = model
	model.WorldPivot = o
	return model, chute
end

local function _landing(angle: number): Vector3?
	local params = RaycastParams.new()
	params.RespectCanCollide = true
	for _, radius in LAND_RADII do
		local x, z = math.cos(angle) * radius, math.sin(angle) * radius
		local hit = Workspace:Raycast(Vector3.new(x, 50, z), Vector3.new(0, -70, 0), params)
		if hit and hit.Position.Y < 4 then
			return hit.Position
		end
	end
	return nil
end

local function _rootOf(player: Player): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function _announce(text: string): ()
	Remotes.get("ActionFeed"):FireAllClients({ text = text, color = GOLD })
end

local function _near(at: Vector3, reach: number): { Player }
	local found: { Player } = {}
	for _, player in Players:GetPlayers() do
		local root = _rootOf(player)
		if root and (root.Position - at).Magnitude < reach and PlayerDataService.get(player) then
			table.insert(found, player)
		end
	end
	return found
end

local function _drop(): ()
	local above = AirshipPath.at(Workspace:GetServerTimeNow()).Position
	local ground = _landing(math.atan2(above.Z, above.X))
	if not ground then
		return
	end
	local model, chute = _crate()
	local from = Vector3.new(above.X, above.Y - 18, above.Z)
	model:PivotTo(CFrame.new(from))
	model.Parent = Workspace
	_announce("★ Luftschiff-Paket! Lauf hin!")

	local started = os.clock()
	while os.clock() - started < FALL_SECONDS do
		local share = (os.clock() - started) / FALL_SECONDS
		local at = from:Lerp(ground, share)
		model:PivotTo(CFrame.new(at) * CFrame.Angles(0, share * 4, math.sin(share * 14) * 0.08))
		task.wait()
	end
	model:PivotTo(CFrame.new(ground))
	chute:Destroy()

	-- Lichtsaeule, damit man es auch hinter Haeusern findet
	local beam =
		_part(model, Vector3.new(1.4, 60, 1.4), CFrame.new(ground + Vector3.new(0, 36, 0)), GOLD)
	beam.Material = Enum.Material.Neon
	beam.Transparency = 0.6
	beam.CastShadow = false

	local landed = os.clock()
	while os.clock() - landed < STAY_SECONDS do
		if #_near(ground, OPEN_REACH) > 0 then
			for _, player in _near(ground, SHARE_REACH) do
				PlayerDataService.addCash(player, REWARD)
				PlayerDataService.sync(player)
				Remotes.get("ActionFeed"):FireClient(player, {
					text = string.format("★ Paket geöffnet! +$%d", REWARD),
					color = GOLD,
				})
			end
			break
		end
		task.wait(0.2)
	end
	model:Destroy()
end

function AirshipDropService.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	task.spawn(function()
		task.wait(FIRST_AFTER)
		while true do
			SafeLoop.step("AirshipDropService", function()
				if #Players:GetPlayers() > 0 then
					_drop()
				end
				task.wait(EVERY)
			end)
		end
	end)
end

return AirshipDropService
