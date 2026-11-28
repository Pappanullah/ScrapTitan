--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GadgetConfig = require(Shared:WaitForChild("config"):WaitForChild("GadgetConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local FeedbackController = require(script.Parent:WaitForChild("FeedbackController"))

local GadgetController = {}

local _localPlayer = Players.LocalPlayer
local _ownedGadgets: { [string]: boolean } = {}

local KEY_TO_GADGET: { [Enum.KeyCode]: GadgetConfig.GadgetId } = {
	[Enum.KeyCode.One] = "GrappleHook",
	[Enum.KeyCode.Two] = "EmpGrenade",
	[Enum.KeyCode.Three] = "SmokeLauncher",
	[Enum.KeyCode.Four] = "HoloDecoy",
	[Enum.KeyCode.Five] = "MagnetDrone",
}

local function _getAimPosition(): Vector3
	local camera = Workspace.CurrentCamera
	local char = _localPlayer.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	local fallback = if hrp and hrp:IsA("BasePart")
		then hrp.Position + hrp.CFrame.LookVector * 30
		else Vector3.new(0, 5, 0)

	if not camera then
		return fallback
	end

	local vp = camera.ViewportSize
	local ray = camera:ViewportPointToRay(vp.X * 0.5, vp.Y * 0.5)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	if char then
		params.FilterDescendantsInstances = { char }
	end

	local result = Workspace:Raycast(ray.Origin, ray.Direction * 120, params)
	return if result then result.Position else ray.Origin + ray.Direction * 45
end

function GadgetController.useOrBuyGadget(gadgetId: GadgetConfig.GadgetId): ()
	if _ownedGadgets[gadgetId] then
		Remotes.get("UseGadget"):FireServer(gadgetId, _getAimPosition())
	else
		Remotes.get("BuyGadget"):FireServer(gadgetId)
	end
end

local function _renderGadgetVfx(payload: Remotes.GadgetVfxPayload): ()
	if payload.kind == "Grapple" or payload.kind == "TurretLaser" then
		local p0 = Instance.new("Part")
		p0.Anchored = true
		p0.CanCollide = false
		p0.CanQuery = false
		p0.Transparency = 1
		p0.Size = Vector3.new(0.2, 0.2, 0.2)
		p0.Position = payload.origin
		p0.Parent = Workspace

		local p1 = p0:Clone()
		p1.Position = payload.target
		p1.Parent = Workspace

		local a0 = Instance.new("Attachment")
		a0.Parent = p0
		local a1 = Instance.new("Attachment")
		a1.Parent = p1

		local beam = Instance.new("Beam")
		beam.Attachment0 = a0
		beam.Attachment1 = a1
		beam.Color = ColorSequence.new(payload.color)
		beam.Width0 = if payload.kind == "Grapple" then 0.22 else 0.3
		beam.Width1 = if payload.kind == "Grapple" then 0.22 else 0.12
		beam.LightEmission = 1
		beam.FaceCamera = true
		beam.Parent = p0

		if payload.kind == "Grapple" then
			FeedbackController.playSfx("ZIPLINE_WHOOSH")
		end

		task.delay(0.32, function()
			p0:Destroy()
			p1:Destroy()
		end)
	elseif payload.kind == "Emp" then
		local sphere = Instance.new("Part")
		sphere.Shape = Enum.PartType.Ball
		sphere.Size = Vector3.new(4, 4, 4)
		sphere.Position = payload.target
		sphere.Anchored = true
		sphere.CanCollide = false
		sphere.CanQuery = false
		sphere.Material = Enum.Material.Neon
		sphere.Color = payload.color
		sphere.Transparency = 0.25
		sphere.Parent = Workspace

		FeedbackController.shake(0.35, 0.25)
		local tw = TweenService:Create(
			sphere,
			TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = Vector3.new(52, 52, 52), Transparency = 1 }
		)
		tw:Play()
		tw.Completed:Connect(function()
			sphere:Destroy()
		end)
	end
end

function GadgetController.init(): ()
	Remotes.get("StateSync").OnClientEvent:Connect(function(payload: Remotes.PlayerStatePayload)
		_ownedGadgets = payload.ownedGadgets or {}
	end)

	Remotes.get("GadgetVfx").OnClientEvent:Connect(function(payload: Remotes.GadgetVfxPayload)
		_renderGadgetVfx(payload)
	end)

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		local gadgetId = KEY_TO_GADGET[input.KeyCode]
		if gadgetId then
			GadgetController.useOrBuyGadget(gadgetId)
		end
	end)
end

return GadgetController
