--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local CoreAlarmService = require(script.Parent:WaitForChild("CoreAlarmService"))

type PartHealthUI = {
	fill: Frame,
	text: TextLabel,
}

local TitanSpawnerService = {}

local _activeTitanModel: Model? = nil
local _partUIs: { [BasePart]: PartHealthUI } = {}
local _titanActive = false
local _totalBreakGroups = #TitanConfig.BREAK_GROUPS
local _detachedCount = 0
local _coreExposed = false
local _coreHarvested = false
local _spawnTimestamp = 0
local _nextSpawnAt = 0
local _corePart: BasePart? = nil
local _eyeParts: { BasePart } = {}

local function _attachPartGui(part: BasePart, title: string, hp: number, maxHp: number): PartHealthUI
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(130, 36)
	bb.StudsOffset = Vector3.new(0, part.Size.Y * 0.5 + 1.8, 0)
	bb.AlwaysOnTop = false
	bb.MaxDistance = 65
	bb.Parent = part

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(22, 24, 28)
	bg.BackgroundTransparency = 0.25
	bg.Parent = bb

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = bg

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -6, 0.55, 0)
	label.Position = UDim2.fromOffset(3, 1)
	label.BackgroundTransparency = 1
	label.Text = title
	label.TextColor3 = Color3.fromRGB(240, 240, 245)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Parent = bg

	local barBg = Instance.new("Frame")
	barBg.Size = UDim2.new(1, -8, 0.3, 0)
	barBg.Position = UDim2.new(0, 4, 0.62, 0)
	barBg.BackgroundColor3 = Color3.fromRGB(45, 48, 54)
	barBg.BorderSizePixel = 0
	barBg.Parent = bg

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(math.clamp(hp / maxHp, 0, 1), 1)
	fill.BackgroundColor3 = Color3.fromRGB(255, 165, 50)
	fill.BorderSizePixel = 0
	fill.Parent = barBg

	return {
		fill = fill,
		text = label,
	}
end

local function _broadcastTitanState(): ()
	local remaining = math.max(0, _totalBreakGroups - _detachedCount)
	local integrity = if _totalBreakGroups > 0
		then math.round((remaining / _totalBreakGroups) * 100)
		else 0

	local nextSpawnIn = if not _titanActive and _nextSpawnAt > 0
		then math.max(0, math.ceil(_nextSpawnAt - os.clock()))
		else 0

	local payload: Remotes.TitanStatePayload = {
		active = _titanActive,
		titanName = "ROST-KOLOSS MK-I",
		integrityPercent = integrity,
		remainingBreakGroups = remaining,
		totalBreakGroups = _totalBreakGroups,
		coreExposed = _coreExposed,
		coreHarvested = _coreHarvested,
		nextSpawnIn = nextSpawnIn,
	}

	Remotes.get("TitanStateSync"):FireAllClients(payload)
end

local function _exposeCore(): ()
	if _coreExposed then
		return
	end
	_coreExposed = true

	if _corePart and _corePart.Parent then
		_corePart:SetAttribute("CoreLocked", false)
		_corePart.Color = Color3.fromRGB(0, 235, 255)
		_corePart.Material = Enum.Material.Neon
		local ui = _partUIs[_corePart]
		if ui then
			ui.text.Text = "CORE EXPOSED! [E]"
			ui.text.TextColor3 = Color3.fromRGB(90, 255, 255)
			ui.fill.BackgroundColor3 = Color3.fromRGB(0, 235, 255)
		end
	end

	for _, eye in ipairs(_eyeParts) do
		if eye.Parent then
			eye.Color = Color3.fromRGB(255, 45, 45)
		end
	end

	for _, player in ipairs(Players:GetPlayers()) do
		PlayerDataService.sendToast(
			player,
			"CORE EXPOSED! Der Titan-Kern kann jetzt abgetrennt werden!",
			Color3.fromRGB(255, 90, 90)
		)
	end

	CoreAlarmService.startAlarm()
	_broadcastTitanState()
end

function TitanSpawnerService.spawnTitan(): ()
	CoreAlarmService.stopAlarm()
	if _activeTitanModel then
		_activeTitanModel:Destroy()
		_activeTitanModel = nil
	end

	table.clear(_partUIs)
	table.clear(_eyeParts)
	_corePart = nil
	_detachedCount = 0
	_coreExposed = false
	_coreHarvested = false
	_titanActive = true
	_spawnTimestamp = os.clock()
	_nextSpawnAt = 0

	local model = Instance.new("Model")
	model.Name = "ActiveTitan"
	model.Parent = Workspace

	local origin = TitanConfig.PIT_CENTER

	-- Statischer Greybox-Rahmen (Beine, Torso-Gerüst, Kopf)
	local frameSpecs = {
		{ name = "LeftLegCore", pos = Vector3.new(-6, 3.5, 0), size = Vector3.new(3.2, 7, 3.2) },
		{ name = "RightLegCore", pos = Vector3.new(6, 3.5, 0), size = Vector3.new(3.2, 7, 3.2) },
		{ name = "Pelvis", pos = Vector3.new(0, 6.2, 0), size = Vector3.new(14, 2.4, 7) },
		{ name = "BackSpine", pos = Vector3.new(0, 10.5, -2.8), size = Vector3.new(6, 7.5, 2.4) },
		{ name = "TopBridge", pos = Vector3.new(0, 14, 0), size = Vector3.new(12, 2.2, 6.5) },
		{ name = "Head", pos = Vector3.new(0, 17, 0.5), size = Vector3.new(5.5, 4.5, 5.5) },
	}

	for _, spec in ipairs(frameSpecs) do
		local framePart = Instance.new("Part")
		framePart.Name = spec.name
		framePart.Size = spec.size
		framePart.Position = origin + spec.pos
		framePart.Anchored = true
		framePart.Material = Enum.Material.Concrete
		framePart.Color = Color3.fromRGB(62, 66, 74)
		framePart.Parent = model
	end

	-- 2 Titan-Augen (leuchten rot bei Core-Expose)
	for _, xEye in ipairs({ -1.3, 1.3 }) do
		local eye = Instance.new("Part")
		eye.Name = "TitanEye"
		eye.Size = Vector3.new(1.1, 0.8, 0.5)
		eye.Position = origin + Vector3.new(xEye, 17.3, 3.35)
		eye.Anchored = true
		eye.Material = Enum.Material.Neon
		eye.Color = Color3.fromRGB(255, 185, 65)
		eye.Parent = model
		table.insert(_eyeParts, eye)
	end

	-- 14 abtrennbare Break-Groups
	for _, cfg in ipairs(TitanConfig.BREAK_GROUPS) do
		local part = Instance.new("Part")
		part.Name = cfg.id
		part.Size = cfg.size
		part.Position = origin + cfg.offset
		part.Anchored = true
		part.Material = Enum.Material.Metal
		part.Color = cfg.color
		part:SetAttribute("IsBreakGroup", true)
		part:SetAttribute("BreakGroupId", cfg.id)
		part:SetAttribute("DisplayName", cfg.name)
		part:SetAttribute("Hp", cfg.maxHp)
		part:SetAttribute("MaxHp", cfg.maxHp)
		part:SetAttribute("Value", cfg.value)
		part:SetAttribute("Weight", cfg.weight)
		part.Parent = model

		_partUIs[part] = _attachPartGui(part, cfg.name, cfg.maxHp, cfg.maxHp)
	end

	-- Versiegelter Titan-Kern im Brustkorb
	local coreCfg = TitanConfig.CORE_CONFIG
	local core = Instance.new("Part")
	core.Name = "TitanCore"
	core.Size = coreCfg.size
	core.Position = origin + coreCfg.offset
	core.Anchored = true
	core.Material = Enum.Material.ForceField
	core.Color = Color3.fromRGB(115, 130, 150)
	core:SetAttribute("IsTitanCore", true)
	core:SetAttribute("CoreLocked", true)
	core:SetAttribute("Hp", coreCfg.maxHp)
	core:SetAttribute("MaxHp", coreCfg.maxHp)
	core:SetAttribute("Value", coreCfg.value)
	core:SetAttribute("Weight", coreCfg.weight)
	core:SetAttribute("PassiveCash", coreCfg.passiveCashPerSec)
	core.Parent = model

	local needed = math.ceil(_totalBreakGroups * TitanConfig.CORE_EXPOSE_RATIO)
	_partUIs[core] = _attachPartGui(core, string.format("LOCKED (0/%d)", needed), coreCfg.maxHp, coreCfg.maxHp)
	_corePart = core

	_activeTitanModel = model
	_broadcastTitanState()
end

function TitanSpawnerService.damagePart(player: Player, part: BasePart, damage: number): boolean
	if not _titanActive or not _activeTitanModel or not part:IsDescendantOf(_activeTitanModel) then
		return false
	end

	if part:GetAttribute("IsBreakGroup") == true then
		local hp = (part:GetAttribute("Hp") :: number?) or 0
		local maxHp = (part:GetAttribute("MaxHp") :: number?) or 1
		local newHp = math.max(0, hp - damage)
		part:SetAttribute("Hp", newHp)

		local ui = _partUIs[part]
		if ui then
			ui.fill.Size = UDim2.fromScale(math.clamp(newHp / maxHp, 0, 1), 1)
		end

		if newHp <= 0 then
			part:SetAttribute("IsBreakGroup", nil)
			_partUIs[part] = nil
			_detachedCount += 1

			local dropItem: CarryService.CarriedItem = {
				id = (part:GetAttribute("BreakGroupId") :: string?) or part.Name,
				name = (part:GetAttribute("DisplayName") :: string?) or part.Name,
				value = (part:GetAttribute("Value") :: number?) or 20,
				weight = (part:GetAttribute("Weight") :: number?) or 8,
				isCore = false,
				passiveCashPerSec = 0,
			}

			-- Größe leicht handlicher für aufsammelbaren Drop skalieren
			part.Size = Vector3.new(
				math.min(part.Size.X, 3.2),
				math.min(part.Size.Y, 2.5),
				math.min(part.Size.Z, 3.2)
			)
			CarryService.registerDrop(part, dropItem)

			-- Kleiner physikalischer Impuls nach außen
			local outward = (part.Position - TitanConfig.PIT_CENTER)
			if outward.Magnitude > 0.1 then
				part.AssemblyLinearVelocity = outward.Unit * 16 + Vector3.new(0, 14, 0)
			end

			local needed = math.ceil(_totalBreakGroups * TitanConfig.CORE_EXPOSE_RATIO)
			if not _coreExposed and _corePart and _partUIs[_corePart] then
				_partUIs[_corePart].text.Text = string.format("LOCKED (%d/%d)", _detachedCount, needed)
			end

			if _detachedCount >= needed then
				_exposeCore()
			else
				_broadcastTitanState()
			end
		end

		return true
	end

	if part:GetAttribute("IsTitanCore") == true then
		if part:GetAttribute("CoreLocked") == true then
			PlayerDataService.sendToast(
				player,
				"Kern noch versiegelt! Zuerst mehr Panzerung abtrennen.",
				Color3.fromRGB(255, 195, 80)
			)
			return false
		end

		local hp = (part:GetAttribute("Hp") :: number?) or 0
		local maxHp = (part:GetAttribute("MaxHp") :: number?) or 1
		local newHp = math.max(0, hp - damage)
		part:SetAttribute("Hp", newHp)

		local ui = _partUIs[part]
		if ui then
			ui.fill.Size = UDim2.fromScale(math.clamp(newHp / maxHp, 0, 1), 1)
		end

		if newHp <= 0 then
			part:SetAttribute("IsTitanCore", nil)
			_partUIs[part] = nil
			_coreHarvested = true
			_titanActive = false
			_nextSpawnAt = os.clock() + TitanConfig.COLLAPSE_RESPAWN_DELAY

			local coreCfg = TitanConfig.CORE_CONFIG
			local coreDrop: CarryService.CarriedItem = {
				id = "TitanCore",
				name = coreCfg.name,
				value = coreCfg.value,
				weight = coreCfg.weight,
				isCore = true,
				passiveCashPerSec = coreCfg.passiveCashPerSec,
			}

			part.Size = Vector3.new(2.8, 2.8, 2.8)
			CarryService.registerDrop(part, coreDrop)
			part.AssemblyLinearVelocity = Vector3.new(0, 18, 12)

			for _, p in ipairs(Players:GetPlayers()) do
				PlayerDataService.sendToast(
					p,
					"TITAN-KERN ABGETRENNT! Schnapp ihn dir!",
					Color3.fromRGB(0, 240, 255)
				)
			end

			_broadcastTitanState()

			task.delay(TitanConfig.COLLAPSE_RESPAWN_DELAY, function()
				TitanSpawnerService.spawnTitan()
			end)
		end

		return true
	end

	return false
end

function TitanSpawnerService.init(): ()
	TitanSpawnerService.spawnTitan()

	Players.PlayerAdded:Connect(function()
		task.defer(_broadcastTitanState)
	end)

	task.spawn(function()
		while true do
			task.wait(1)
			if _titanActive and os.clock() - _spawnTimestamp >= TitanConfig.MAX_TITAN_LIFETIME then
				TitanSpawnerService.spawnTitan()
			else
				_broadcastTitanState()
			end
		end
	end)
end

return TitanSpawnerService
