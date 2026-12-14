--!strict

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local MutationConfig = require(Shared:WaitForChild("config"):WaitForChild("MutationConfig"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))

local CarryService = require(script.Parent:WaitForChild("CarryService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))

type CrawlerUnit = {
	id: string,
	model: Model,
	body: BasePart,
	hpBarFill: Frame,
	hp: number,
	maxHp: number,
	orbitAngle: number,
	lastBiteAt: number,
}

local CrawlerAiService = {}
local _active = false
local _crawlers: { CrawlerUnit } = {}
local _heartbeatConn: RBXScriptConnection? = nil

local function _getFolder(): Folder
	local existing = Workspace:FindFirstChild("ActiveCrawlers")
	if existing and existing:IsA("Folder") then
		return existing
	end
	local f = Instance.new("Folder")
	f.Name = "ActiveCrawlers"
	f.Parent = Workspace
	return f
end

local function _isInSmoke(pos: Vector3): boolean
	local gf = Workspace:FindFirstChild("ActiveGadgets")
	if not gf then
		return false
	end
	for _, obj in ipairs(gf:GetChildren()) do
		if obj:IsA("BasePart") and obj:GetAttribute("IsSmokeCloud") == true then
			local r = (obj:GetAttribute("SmokeRadius") :: number?) or 18
			if (pos - obj.Position).Magnitude <= r then
				return true
			end
		end
	end
	return false
end

local function _spawnCrawler(index: number): CrawlerUnit
	local id = HttpService:GenerateGUID(false)
	local model = Instance.new("Model")
	model.Name = "ScrapCrawler_" .. tostring(index)
	model.Parent = _getFolder()

	local angle = index * math.pi
	local startPos = TitanConfig.PIT_CENTER
		+ Vector3.new(math.cos(angle) * 22, 1.8, math.sin(angle) * 22)

	local body = Instance.new("Part")
	body.Name = "CrawlerBody"
	body.Size = Vector3.new(2.8, 1.4, 3.2)
	body.Position = startPos
	body.Anchored = true
	body.Material = Enum.Material.Metal
	body.Color = Color3.fromRGB(45, 48, 56)
	body:SetAttribute("IsCrawler", true)
	body:SetAttribute("CrawlerId", id)
	body.Parent = model

	local eye = Instance.new("Part")
	eye.Name = "CrawlerEye"
	eye.Shape = Enum.PartType.Ball
	eye.Size = Vector3.new(0.8, 0.8, 0.8)
	eye.CFrame = body.CFrame * CFrame.new(0, 0.25, -1.5)
	eye.Anchored = true
	eye.CanCollide = false
	eye.Material = Enum.Material.Neon
	eye.Color = Color3.fromRGB(255, 45, 55)
	eye.Parent = model

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = body
	weld.Part1 = eye
	weld.Parent = eye

	for _, ox in ipairs({ -1.7, 1.7 }) do
		for _, oz in ipairs({ -1.0, 1.0 }) do
			local leg = Instance.new("Part")
			leg.Name = "Leg"
			leg.Size = Vector3.new(0.4, 1.8, 0.4)
			leg.CFrame = body.CFrame
				* CFrame.new(ox, -0.5, oz)
				* CFrame.Angles(0, 0, math.rad(if ox < 0 then 28 else -28))
			leg.Anchored = true
			leg.CanCollide = false
			leg.Material = Enum.Material.Metal
			leg.Color = Color3.fromRGB(196, 90, 50)
			leg.Parent = model
		end
	end

	local crawlerVis = AssetRegistry.attachVisualToPart(AssetRegistry.NAMES.ScrapCrawler, body)
	if crawlerVis then
		for _, desc in ipairs(model:GetChildren()) do
			if desc:IsA("BasePart") and desc ~= body then
				desc.Transparency = 1
			end
		end
	end

	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(100, 26)
	bb.StudsOffset = Vector3.new(0, 2.2, 0)
	bb.MaxDistance = 55
	bb.LightInfluence = 0
	bb.Parent = body

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
	bg.Parent = bb
	Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 4)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 0.45)
	fill.Position = UDim2.fromScale(0, 0.5)
	fill.BackgroundColor3 = Color3.fromRGB(255, 65, 65)
	fill.BorderSizePixel = 0
	fill.Parent = bg

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 0.5)
	lbl.BackgroundTransparency = 1
	lbl.Text = "KRABBLER [E]"
	lbl.TextColor3 = Color3.fromRGB(255, 195, 195)
	lbl.TextScaled = true
	lbl.Font = Enum.Font.GothamBold
	lbl.Parent = bg

	model.PrimaryPart = body
	return {
		id = id,
		model = model,
		body = body,
		hpBarFill = fill,
		hp = 50,
		maxHp = 50,
		orbitAngle = angle,
		lastBiteAt = 0,
	}
end

function CrawlerAiService.damageCrawler(
	player: Player,
	part: BasePart,
	damage: number
): (boolean, boolean, number)
	local cid = part:GetAttribute("CrawlerId")
	if typeof(cid) ~= "string" then
		return false, false, 1
	end

	for idx, unit in ipairs(_crawlers) do
		if unit.id == cid then
			unit.hp = math.max(0, unit.hp - damage)
			local ratio = math.clamp(unit.hp / unit.maxHp, 0, 1)
			unit.hpBarFill.Size = UDim2.fromScale(ratio, 0.45)

			local detached = unit.hp <= 0
			if detached then
				local dropPos = unit.body.Position + Vector3.new(0, 1.5, 0)
				unit.model:Destroy()
				table.remove(_crawlers, idx)

				local mut = MutationConfig.roll(1.6, "Verrostet")
				CarryService.spawnDropAtPosition({
					id = HttpService:GenerateGUID(false),
					name = mut.prefix .. "Krabbler-Kernschrott",
					value = math.round(55 * mut.multiplier),
					weight = 6,
					isCore = false,
					passiveCashPerSec = 0,
					mutationId = mut.id,
					mutationColor = mut.color,
				}, dropPos)
				PlayerDataService.sendToast(
					player,
					"Schrott-Krabbler zerlegt! Extra-Beute!",
					Color3.fromRGB(255, 195, 75)
				)
			end
			return true, detached, ratio
		end
	end
	return false, false, 1
end

function CrawlerAiService.startSwarm(): ()
	CrawlerAiService.stopSwarm()
	_active = true
	for i = 1, 2 do
		table.insert(_crawlers, _spawnCrawler(i))
	end

	_heartbeatConn = RunService.Heartbeat:Connect(function(dt: number)
		if not _active or #_crawlers == 0 then
			return
		end

		local now = os.clock()
		for _, unit in ipairs(_crawlers) do
			if unit.body.Parent then
				local pos = unit.body.Position
				local targetPlayer: Player? = nil
				local targetPos: Vector3? = nil
				local bestDist = 32

				for _, p in ipairs(Players:GetPlayers()) do
					local char = p.Character
					local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
					local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
					if
						hrp
						and hrp:IsA("BasePart")
						and hum
						and hum.Health > 0
						and not _isInSmoke(hrp.Position)
					then
						local d = (hrp.Position - pos).Magnitude
						if d < bestDist then
							bestDist = d
							targetPlayer = p
							targetPos = hrp.Position
						end
					end
				end

				if targetPlayer and targetPos then
					local flatDir = Vector3.new(targetPos.X - pos.X, 0, targetPos.Z - pos.Z)
					if flatDir.Magnitude > 0.2 then
						local nextPos = pos + flatDir.Unit * (14 * dt)
						nextPos = Vector3.new(
							nextPos.X,
							1.8 + math.abs(math.sin(now * 9)) * 0.4,
							nextPos.Z
						)
						unit.model:PivotTo(
							CFrame.lookAt(nextPos, Vector3.new(targetPos.X, nextPos.Y, targetPos.Z))
						)
					end
					if bestDist <= 6.5 and now - unit.lastBiteAt >= 2.8 then
						unit.lastBiteAt = now
						local char = targetPlayer.Character
						local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
						if hrp and hrp:IsA("BasePart") then
							local push =
								Vector3.new(hrp.Position.X - pos.X, 0, hrp.Position.Z - pos.Z)
							local dir = if push.Magnitude > 0.1
								then push.Unit
								else Vector3.new(1, 0, 0)
							hrp.AssemblyLinearVelocity = dir * 28 + Vector3.new(0, 16, 0)
						end
						CarryService.dropLastItem(targetPlayer)
						PlayerDataService.sendToast(
							targetPlayer,
							"SCHROTT-KRABBLER! 1 Teil verloren!",
							Color3.fromRGB(255, 75, 75)
						)
					end
				else
					unit.orbitAngle += dt * 0.9
					local nextPos = TitanConfig.PIT_CENTER
						+ Vector3.new(
							math.cos(unit.orbitAngle) * 22,
							1.8,
							math.sin(unit.orbitAngle) * 22
						)
					local look = TitanConfig.PIT_CENTER
						+ Vector3.new(
							math.cos(unit.orbitAngle + 0.2) * 22,
							1.8,
							math.sin(unit.orbitAngle + 0.2) * 22
						)
					unit.model:PivotTo(CFrame.lookAt(nextPos, look))
				end
			end
		end
	end)
end

function CrawlerAiService.stopSwarm(): ()
	_active = false
	if _heartbeatConn then
		_heartbeatConn:Disconnect()
		_heartbeatConn = nil
	end
	for _, unit in ipairs(_crawlers) do
		if unit.model.Parent then
			unit.model:Destroy()
		end
	end
	table.clear(_crawlers)
end

function CrawlerAiService.init(): ()
	_getFolder()
end

return CrawlerAiService
