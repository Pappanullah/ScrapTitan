--!strict

-- Goldregen: alle paar Minuten regnet es Goldzahnraeder rund um den Titan.
-- Ankuendigung, langsamer Fall mit Leuchtspur, Markierung am Boden, der Magnet sammelt ein.
-- Niemand wird getroffen oder verletzt.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local CarryService = require(script.Parent:WaitForChild("CarryService"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

local ScrapRainService = {}

local GOLD = Color3.fromRGB(255, 205, 40)
local FIRST_AFTER = 100
local EVERY = 240
local WARN_SECONDS = 8
local PIECES = 24
local BETWEEN = 0.5
local INNER, OUTER = 32, 56
local HEIGHT = 60
local VALUE = 20
local FALL_SHARE = 0.85 -- so viel der Schwerkraft wird aufgehoben

local _rng = Random.new()
local _initialized = false

local function _announce(text: string): ()
	local payload: Remotes.ActionFeedPayload = { text = text, color = GOLD }
	Remotes.get("ActionFeed"):FireAllClients(payload)
end

local function _marker(position: Vector3): ()
	local disc = Instance.new("Part")
	disc.Name = "GoldMarker"
	disc.Shape = Enum.PartType.Cylinder
	disc.Anchored = true
	disc.CanCollide = false
	disc.CanQuery = false
	disc.CanTouch = false
	disc.CastShadow = false
	disc.Material = Enum.Material.Neon
	disc.Color = GOLD
	disc.Transparency = 0.35
	disc.Size = Vector3.new(0.2, 1, 1)
	disc.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
	disc.Parent = Workspace
	TweenService
		:Create(disc, TweenInfo.new(1.6), { Size = Vector3.new(0.2, 6, 6), Transparency = 0.8 })
		:Play()
	task.delay(1.8, function()
		disc:Destroy()
	end)
end

local function _gear(): ()
	local angle = _rng:NextNumber(0, math.pi * 2)
	local distance = _rng:NextNumber(INNER, OUTER)
	local ground = Vector3.new(math.cos(angle) * distance, 1.2, math.sin(angle) * distance)
	_marker(ground)

	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(0.9, 3, 3)
	part.Color = GOLD
	part.Material = Enum.Material.Neon
	part.CFrame = CFrame.new(ground + Vector3.new(0, HEIGHT, 0))

	for i = 0, 2 do
		local tooth = Instance.new("Part")
		tooth.Name = "Tooth"
		tooth.Size = Vector3.new(0.7, 3.9, 0.8)
		tooth.Color = GOLD
		tooth.Material = Enum.Material.Neon
		tooth.CanCollide = false
		tooth.CanQuery = false
		tooth.CanTouch = false
		tooth.Massless = true
		tooth.CFrame = part.CFrame * CFrame.Angles(math.rad(i * 60), 0, 0)
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = part
		weld.Part1 = tooth
		weld.Parent = tooth
		tooth.Parent = part
	end

	local top = Instance.new("Attachment")
	top.Position = Vector3.new(0, 1.2, 0)
	top.Parent = part
	local bottom = Instance.new("Attachment")
	bottom.Position = Vector3.new(0, -1.2, 0)
	bottom.Parent = part
	local trail = Instance.new("Trail")
	trail.Attachment0 = top
	trail.Attachment1 = bottom
	trail.Color = ColorSequence.new(GOLD)
	trail.Transparency = NumberSequence.new(0.2, 1)
	trail.Lifetime = 0.45
	trail.LightEmission = 0.8
	trail.FaceCamera = true
	trail.Parent = part

	CarryService.registerDrop(part, {
		id = HttpService:GenerateGUID(false),
		name = "Goldzahnrad",
		value = VALUE,
		weight = 1,
		isCore = false,
		passiveCashPerSec = 0,
		mutationId = "Normal",
		mutationColor = GOLD,
	}, 1.8)

	local float = Instance.new("VectorForce")
	float.Attachment0 = top
	float.RelativeTo = Enum.ActuatorRelativeTo.World
	float.ApplyAtCenterOfMass = true
	float.Force = Vector3.new(0, part.AssemblyMass * Workspace.Gravity * FALL_SHARE, 0)
	float.Parent = part
	part.AssemblyAngularVelocity = Vector3.new(0, 6, 3)
	task.delay(3, function()
		float:Destroy()
		trail.Enabled = false
	end)
end

local function _rain(): ()
	_announce("★ Goldregen gleich! Lauf zum Titan!")
	task.wait(WARN_SECONDS)
	_announce("★ GOLDREGEN! Sammle die Goldzahnräder!")
	for _ = 1, PIECES do
		_gear()
		task.wait(BETWEEN)
	end
end

local _raining = false

-- Regen auf Wunsch (Team-Ziel); nie zwei gleichzeitig
function ScrapRainService.rainNow(): ()
	if _raining then
		return
	end
	_raining = true
	_rain()
	_raining = false
end

function ScrapRainService.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	task.spawn(function()
		task.wait(FIRST_AFTER)
		while true do
			SafeLoop.step("ScrapRainService", function()
				if #Players:GetPlayers() > 0 then
					ScrapRainService.rainNow()
				end
				task.wait(EVERY)
			end)
		end
	end)
end

return ScrapRainService
