--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local CutterController = {}

local _localPlayer = Players.LocalPlayer
local _keyCutting = false
local _mobileCutting = false
local _currentTarget: BasePart? = nil
local _lastCutSent = 0
local _highlight: Highlight? = nil

local function _isValidTarget(part: Instance?): boolean
	if not part or not part:IsA("BasePart") then
		return false
	end
	if part:GetAttribute("IsBreakGroup") == true or part:GetAttribute("IsCrawler") == true then
		return true
	end
	if part:GetAttribute("IsTitanCore") == true and part:GetAttribute("CoreLocked") ~= true then
		return true
	end
	return false
end

local function _findBestTarget(): BasePart?
	local character = _localPlayer.Character
	local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not hrp or not hrp:IsA("BasePart") then
		return nil
	end

	local titan = Workspace:FindFirstChild("ActiveTitan")
	if not titan then
		return nil
	end

	local camera = Workspace.CurrentCamera
	if camera then
		local viewport = camera.ViewportSize
		local unitRay = camera:ViewportPointToRay(viewport.X * 0.5, viewport.Y * 0.5)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { titan }

		local result = Workspace:Raycast(unitRay.Origin, unitRay.Direction * 120, params)
		if result and _isValidTarget(result.Instance) then
			local hitPart = result.Instance :: BasePart
			if (hrp.Position - hitPart.Position).Magnitude <= TitanConfig.MAX_CUT_REACH then
				return hitPart
			end
		end
	end

	-- Fallback: nächstgelegenes gültiges Teil in Reichweite
	local bestPart: BasePart? = nil
	local bestDist = TitanConfig.MAX_CUT_REACH

	for _, desc in ipairs(titan:GetDescendants()) do
		if _isValidTarget(desc) then
			local candidate = desc :: BasePart
			local dist = (hrp.Position - candidate.Position).Magnitude
			if dist <= bestDist then
				bestDist = dist
				bestPart = candidate
			end
		end
	end

	local crawlers = Workspace:FindFirstChild("ActiveCrawlers")
	if crawlers then
		for _, desc in ipairs(crawlers:GetDescendants()) do
			if _isValidTarget(desc) then
				local candidate = desc :: BasePart
				local dist = (hrp.Position - candidate.Position).Magnitude
				if dist <= bestDist then
					bestDist = dist
					bestPart = candidate
				end
			end
		end
	end

	return bestPart
end

local function _updateHighlight(target: BasePart?): ()
	if not _highlight then
		local h = Instance.new("Highlight")
		h.Name = "CutterTargetHighlight"
		h.FillColor = Color3.fromRGB(255, 195, 70)
		h.FillTransparency = 0.65
		h.OutlineColor = Color3.fromRGB(255, 235, 130)
		h.OutlineTransparency = 0
		h.Parent = _localPlayer:WaitForChild("PlayerGui")
		_highlight = h
	end

	local h = _highlight :: Highlight
	if target then
		h.Adornee = target
		h.Enabled = true
	else
		h.Adornee = nil
		h.Enabled = false
	end
end

function CutterController.setMobileCutting(active: boolean): ()
	_mobileCutting = active
end

function CutterController.getCurrentTarget(): BasePart?
	return _currentTarget
end

function CutterController.isCutting(): boolean
	return (_keyCutting or _mobileCutting) and _currentTarget ~= nil
end

function CutterController.init(): ()
	local cutRemote = Remotes.get("CutBreakGroup")

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		if input.KeyCode == Enum.KeyCode.E then
			_keyCutting = true
		end
	end)

	UserInputService.InputEnded:Connect(function(input: InputObject)
		if input.KeyCode == Enum.KeyCode.E then
			_keyCutting = false
		end
	end)

	RunService.RenderStepped:Connect(function()
		local target = _findBestTarget()
		_currentTarget = target
		_updateHighlight(target)

		if (_keyCutting or _mobileCutting) and target then
			local now = os.clock()
			if now - _lastCutSent >= TitanConfig.CUT_COOLDOWN then
				_lastCutSent = now
				cutRemote:FireServer(target)
			end
		end
	end)
end

return CutterController
