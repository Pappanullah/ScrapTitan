--!strict

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local WorldBuilderService = require(script.Parent:WaitForChild("WorldBuilderService"))

export type PrestigeSeasonSnapshotEntry = {
	name: string,
	score: number,
}

type LeaderboardEntry = {
	rank: number,
	userId: number,
	name: string,
	cash: number,
}

type PedestalSlot = {
	rank: number,
	position: Vector3,
	topY: number,
	trimColor: Color3,
	statueModel: Model?,
}

-- Teststaende aus Studio gehoeren nicht in die echten Ranglisten
local STORE_SUFFIX = if game:GetService("RunService"):IsStudio() then "_StudioTest" else ""
local ORDERED_STORE_NAME = "ScrapTitan_TopCash_v1" .. STORE_SUFFIX
local PRESTIGE_ORDERED_STORE_NAME = "ScrapTitan_PrestigeSeason_v1" .. STORE_SUFFIX
local REFRESH_INTERVAL_SECONDS = 90
local INITIAL_DELAY_SECONDS = 6
local PEDESTAL_X: { number } = { -38, -28, -18 }
local RANK_COLORS: { Color3 } = {
	Color3.fromRGB(255, 204, 48), -- #1 Gold
	Color3.fromRGB(208, 218, 232), -- #2 Silver
	Color3.fromRGB(205, 127, 50), -- #3 Bronze
}

local LeaderboardService = {}
local _initialized = false
local _orderedStore: OrderedDataStore? = nil
local _prestigeOrderedStore: OrderedDataStore? = nil
local _orderedApiUnavailable = false
local _folder: Folder? = nil
local _pedestals: { PedestalSlot } = {}

local function _isApiUnavailableError(err: unknown): boolean
	local msg = tostring(err)
	return string.find(msg, "StudioAccessToApisNotAllowed", 1, true) ~= nil
		or string.find(msg, "403", 1, true) ~= nil
end

local function _markOrderedApiUnavailable(): ()
	if not _orderedApiUnavailable then
		_orderedApiUnavailable = true
		print("[LeaderboardService] Studio-Fallback aktiv (OrderedDataStore APIs deaktiviert).")
	end
end

local function _formatCash(amount: number): string
	local rounded = math.floor(math.max(0, amount))
	local formatted = tostring(rounded)
	while true do
		local updated, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1,%2")
		formatted = updated
		if k == 0 then
			break
		end
	end
	return "$" .. formatted
end

local function _getOrderedStore(): OrderedDataStore?
	if _orderedApiUnavailable then
		return nil
	end
	if _orderedStore then
		return _orderedStore
	end
	local ok, result = pcall(function()
		return DataStoreService:GetOrderedDataStore(ORDERED_STORE_NAME)
	end)
	if ok and result then
		_orderedStore = result
		return result
	elseif not ok and _isApiUnavailableError(result) then
		_markOrderedApiUnavailable()
	end
	return nil
end

local function _resolvePlayerName(userId: number): string
	local activePlayer = Players:GetPlayerByUserId(userId)
	if activePlayer then
		return activePlayer.DisplayName ~= "" and activePlayer.DisplayName or activePlayer.Name
	end

	if userId <= 0 then
		return "Scrapper #" .. tostring(math.abs(userId))
	end

	local ok, nameResult = pcall(function()
		return Players:GetNameFromUserIdAsync(userId)
	end)
	if ok and typeof(nameResult) == "string" and nameResult ~= "" then
		return nameResult
	end

	return "Scrapper #" .. tostring(userId)
end

local function _createPedestals(parent: Folder): ()
	table.clear(_pedestals)
	local baseY = TitanConfig.HUB_HEIGHT + 1
	local baseZ = TitanConfig.HUB_Z + 12

	for rank = 1, 3 do
		local pos = Vector3.new(PEDESTAL_X[rank], baseY, baseZ)
		local trimColor = RANK_COLORS[rank]

		local pedestalModel = Instance.new("Model")
		pedestalModel.Name = string.format("Pedestal_%d", rank)
		pedestalModel.Parent = parent

		local base = Instance.new("Part")
		base.Name = "Base"
		base.Size = Vector3.new(5.6, 2.0, 5.6)
		base.CFrame = CFrame.new(pos)
		base.Anchored = true
		base.Material = Enum.Material.Metal
		base.Color = Color3.fromRGB(30, 34, 42)
		base.Parent = pedestalModel

		local trim = Instance.new("Part")
		trim.Name = "NeonTrim"
		trim.Size = Vector3.new(5.85, 0.28, 5.85)
		trim.CFrame = CFrame.new(pos + Vector3.new(0, 0.92, 0))
		trim.Anchored = true
		trim.CanCollide = false
		trim.Material = Enum.Material.Neon
		trim.Color = trimColor
		trim.Parent = pedestalModel

		table.insert(_pedestals, {
			rank = rank,
			position = pos,
			topY = pos.Y + 1.0,
			trimColor = trimColor,
			statueModel = nil,
		})
	end
end

local function _createDummyRig(rank: number, trimColor: Color3): Model
	local model = Instance.new("Model")
	model.Name = string.format("DummyStatue_%d", rank)

	local function makePart(
		name: string,
		size: Vector3,
		offset: Vector3,
		color: Color3,
		material: Enum.Material
	): Part
		local part = Instance.new("Part")
		part.Name = name
		part.Size = size
		part.CFrame = CFrame.new(offset)
		part.Anchored = true
		part.CanCollide = false
		part.Material = material
		part.Color = color
		part.Parent = model
		return part
	end

	local metalDark = Color3.fromRGB(58, 64, 74)
	local metalLight = Color3.fromRGB(115, 122, 134)

	makePart(
		"LeftLeg",
		Vector3.new(0.9, 2.0, 0.95),
		Vector3.new(-0.55, 1.0, 0),
		metalDark,
		Enum.Material.Metal
	)
	makePart(
		"RightLeg",
		Vector3.new(0.9, 2.0, 0.95),
		Vector3.new(0.55, 1.0, 0),
		metalDark,
		Enum.Material.Metal
	)
	local torso = makePart(
		"Torso",
		Vector3.new(2.0, 2.1, 1.1),
		Vector3.new(0, 3.05, 0),
		metalLight,
		Enum.Material.Metal
	)
	makePart(
		"LeftArm",
		Vector3.new(0.85, 2.0, 0.85),
		Vector3.new(-1.55, 3.0, 0),
		metalDark,
		Enum.Material.Metal
	)
	makePart(
		"RightArm",
		Vector3.new(0.85, 2.0, 0.85),
		Vector3.new(1.55, 3.0, 0),
		metalDark,
		Enum.Material.Metal
	)
	local head = makePart(
		"Head",
		Vector3.new(1.25, 1.25, 1.25),
		Vector3.new(0, 4.85, 0),
		metalLight,
		Enum.Material.SmoothPlastic
	)
	makePart(
		"Visor",
		Vector3.new(0.95, 0.32, 0.2),
		Vector3.new(0, 4.92, 0.6),
		trimColor,
		Enum.Material.Neon
	)

	model.PrimaryPart = torso
	head.Name = "Head"
	return model
end

local function _attachBillboard(rig: Model, entry: LeaderboardEntry, trimColor: Color3): ()
	local adornee: BasePart? = rig:FindFirstChild("Head") :: BasePart?
	if not adornee or not adornee:IsA("BasePart") then
		adornee = rig.PrimaryPart or rig:FindFirstChildWhichIsA("BasePart", true)
	end
	if not adornee then
		return
	end

	local bb = Instance.new("BillboardGui")
	bb.Name = "LeaderboardPlate"
	bb.Size = UDim2.fromOffset(220, 68)
	bb.StudsOffset = Vector3.new(0, 2.6, 0)
	bb.MaxDistance = 85
	bb.AlwaysOnTop = false
	bb.LightInfluence = 0
	bb.Adornee = adornee
	bb.Parent = adornee

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.fromRGB(16, 19, 25)
	frame.BackgroundTransparency = 0.15
	frame.BorderSizePixel = 0
	frame.Parent = bb

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Color = trimColor
	stroke.Thickness = 2
	stroke.Parent = frame

	local rankLabel = Instance.new("TextLabel")
	rankLabel.Size = UDim2.new(1, -12, 0.52, 0)
	rankLabel.Position = UDim2.fromOffset(6, 2)
	rankLabel.BackgroundTransparency = 1
	rankLabel.Font = Enum.Font.GothamBold
	rankLabel.TextScaled = true
	rankLabel.TextColor3 = trimColor
	rankLabel.Text = string.format("#%d  %s", entry.rank, entry.name)
	rankLabel.Parent = frame

	local cashLabel = Instance.new("TextLabel")
	cashLabel.Size = UDim2.new(1, -12, 0.44, 0)
	cashLabel.Position = UDim2.new(0, 6, 0.52, 0)
	cashLabel.BackgroundTransparency = 1
	cashLabel.Font = Enum.Font.GothamMedium
	cashLabel.TextScaled = true
	cashLabel.TextColor3 = Color3.fromRGB(120, 245, 155)
	cashLabel.Text = _formatCash(entry.cash)
	cashLabel.Parent = frame
end

local function _anchorAndPlaceRig(rig: Model, slot: PedestalSlot): ()
	for _, desc in ipairs(rig:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.Anchored = true
			desc.CanCollide = false
		elseif desc:IsA("Humanoid") then
			desc.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
	end

	local facingTarget = Vector3.new(slot.position.X, slot.topY, slot.position.Z + 1)
	local basePivot =
		CFrame.lookAt(Vector3.new(slot.position.X, slot.topY, slot.position.Z), facingTarget)
	rig:PivotTo(basePivot)

	local bboxCf, bboxSize = rig:GetBoundingBox()
	local currentBottomY = bboxCf.Position.Y - (bboxSize.Y * 0.5)
	local deltaY = slot.topY - currentBottomY
	rig:PivotTo(rig:GetPivot() + Vector3.new(0, deltaY, 0))
end

local function _pushActivePlayersCash(store: OrderedDataStore): ()
	if _orderedApiUnavailable then
		return
	end
	for _, player in ipairs(Players:GetPlayers()) do
		if _orderedApiUnavailable then
			return
		end
		if player.UserId > 0 then
			local session = PlayerDataService.get(player)
			if session then
				local cashInt = math.floor(math.max(0, session.cash))
				local ok, err = pcall(function()
					store:SetAsync(tostring(player.UserId), cashInt)
				end)
				if not ok and _isApiUnavailableError(err) then
					_markOrderedApiUnavailable()
					return
				end
			end
		end
	end
end

local function _getConnectedFallbackTop3(): { LeaderboardEntry }
	local entries: { LeaderboardEntry } = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local session = PlayerDataService.get(player)
		local cash = if session then session.cash else 0
		table.insert(entries, {
			rank = 0,
			userId = player.UserId,
			name = player.DisplayName ~= "" and player.DisplayName or player.Name,
			cash = math.floor(math.max(0, cash)),
		})
	end

	table.sort(entries, function(a: LeaderboardEntry, b: LeaderboardEntry): boolean
		if a.cash == b.cash then
			return a.userId < b.userId
		end
		return a.cash > b.cash
	end)

	local top3: { LeaderboardEntry } = {}
	for i = 1, math.min(3, #entries) do
		local item = entries[i]
		item.rank = i
		table.insert(top3, item)
	end
	return top3
end

local function _queryTop3(): { LeaderboardEntry }
	if _orderedApiUnavailable then
		return _getConnectedFallbackTop3()
	end

	local store = _getOrderedStore()
	if store then
		_pushActivePlayersCash(store)
		if _orderedApiUnavailable then
			return _getConnectedFallbackTop3()
		end

		local ok, pages = pcall(function()
			return store:GetSortedAsync(false, 3)
		end)
		if not ok then
			if _isApiUnavailableError(pages) then
				_markOrderedApiUnavailable()
			end
			return _getConnectedFallbackTop3()
		end

		if pages then
			local pageOk, currentPage = pcall(function()
				return pages:GetCurrentPage()
			end)
			if not pageOk then
				if _isApiUnavailableError(currentPage) then
					_markOrderedApiUnavailable()
				end
			elseif typeof(currentPage) == "table" and #currentPage > 0 then
				local entries: { LeaderboardEntry } = {}
				for index, row in ipairs(currentPage) do
					if index > 3 then
						break
					end
					local userId = tonumber(row.key) or 0
					local cash = tonumber(row.value) or 0
					table.insert(entries, {
						rank = index,
						userId = userId,
						name = _resolvePlayerName(userId),
						cash = cash,
					})
				end
				if #entries > 0 then
					return entries
				end
			end
		end
	end

	return _getConnectedFallbackTop3()
end

local function _getPrestigeOrderedStore(): OrderedDataStore?
	if _orderedApiUnavailable then
		return nil
	end
	if _prestigeOrderedStore then
		return _prestigeOrderedStore
	end
	local ok, result = pcall(function()
		return DataStoreService:GetOrderedDataStore(PRESTIGE_ORDERED_STORE_NAME)
	end)
	if ok and result then
		_prestigeOrderedStore = result
		return result
	elseif not ok and _isApiUnavailableError(result) then
		_markOrderedApiUnavailable()
	end
	return nil
end

local function _computePlayerPrestigeScore(player: Player): number
	local session = PlayerDataService.get(player)
	if not session then
		return 0
	end
	local rebirths = if session.profile and type(session.profile.rebirths) == "number"
		then session.profile.rebirths
		else 0
	local seasonXp = if session.profile and type(session.profile.seasonXp) == "number"
		then session.profile.seasonXp
		else 0
	local cash = math.max(0, session.cash or 0)
	return math.floor(math.max(0, (rebirths * 1000) + seasonXp + math.floor(cash / 100)))
end

local function _getConnectedFallbackPrestigeTop5(): { PrestigeSeasonSnapshotEntry }
	local entries: { PrestigeSeasonSnapshotEntry } = {}
	for _, player in ipairs(Players:GetPlayers()) do
		table.insert(entries, {
			name = if player.DisplayName ~= "" then player.DisplayName else player.Name,
			score = _computePlayerPrestigeScore(player),
		})
	end

	table.sort(
		entries,
		function(a: PrestigeSeasonSnapshotEntry, b: PrestigeSeasonSnapshotEntry): boolean
			if a.score == b.score then
				return a.name < b.name
			end
			return a.score > b.score
		end
	)

	local top5: { PrestigeSeasonSnapshotEntry } = {}
	for i = 1, math.min(5, #entries) do
		table.insert(top5, entries[i])
	end
	return top5
end

function LeaderboardService.getPrestigeSeasonSnapshot(): { PrestigeSeasonSnapshotEntry }
	if _orderedApiUnavailable then
		return _getConnectedFallbackPrestigeTop5()
	end

	local store = _getPrestigeOrderedStore()
	if store then
		for _, player in ipairs(Players:GetPlayers()) do
			if _orderedApiUnavailable then
				return _getConnectedFallbackPrestigeTop5()
			end
			if player.UserId > 0 then
				local score = _computePlayerPrestigeScore(player)
				local ok, err = pcall(function()
					store:SetAsync(tostring(player.UserId), score)
				end)
				if not ok and _isApiUnavailableError(err) then
					_markOrderedApiUnavailable()
					return _getConnectedFallbackPrestigeTop5()
				end
			end
		end

		local ok, pages = pcall(function()
			return store:GetSortedAsync(false, 5)
		end)
		if not ok then
			if _isApiUnavailableError(pages) then
				_markOrderedApiUnavailable()
			end
			return _getConnectedFallbackPrestigeTop5()
		end

		if pages then
			local pageOk, currentPage = pcall(function()
				return pages:GetCurrentPage()
			end)
			if not pageOk then
				if _isApiUnavailableError(currentPage) then
					_markOrderedApiUnavailable()
				end
			elseif typeof(currentPage) == "table" and #currentPage > 0 then
				local entries: { PrestigeSeasonSnapshotEntry } = {}
				for index, row in ipairs(currentPage) do
					if index > 5 then
						break
					end
					local userId = tonumber(row.key) or 0
					local score = tonumber(row.value) or 0
					table.insert(entries, {
						name = _resolvePlayerName(userId),
						score = math.floor(math.max(0, score)),
					})
				end
				if #entries > 0 then
					return entries
				end
			end
		end
	end

	return _getConnectedFallbackPrestigeTop5()
end

local function _pushPrestigeSeasonBoard(): ()
	if type((WorldBuilderService :: any).updatePrestigeSeasonBoard) ~= "function" then
		return
	end
	local snapshot = LeaderboardService.getPrestigeSeasonSnapshot()
	WorldBuilderService.updatePrestigeSeasonBoard(snapshot, nil)
end

local function _refreshStatues(): ()
	local folder = _folder
	if not folder then
		return
	end

	local top3 = _queryTop3()

	for i, slot in ipairs(_pedestals) do
		if slot.statueModel then
			slot.statueModel:Destroy()
			slot.statueModel = nil
		end

		local entry = top3[i]
		-- Auf der Insel stehen die alten Sockel nicht mehr: die Figuren haetten in der Luft gehangen
		local island =
			require(ReplicatedStorage:WaitForChild("Shared").config.FeatureFlags).NEW_ISLAND
		if not entry or island then
			continue
		end

		local rig: Model? = nil
		if entry.userId > 0 then
			local ok, modelOrErr =
				pcall(Players.CreateHumanoidModelFromUserId, Players, entry.userId)
			if ok and typeof(modelOrErr) == "Instance" and modelOrErr:IsA("Model") then
				rig = modelOrErr
			end
		end

		if not rig then
			rig = _createDummyRig(slot.rank, slot.trimColor)
		end

		rig.Name = string.format("Rank%d_%s", slot.rank, entry.name)
		rig.Parent = folder
		_anchorAndPlaceRig(rig, slot)
		_attachBillboard(rig, entry, slot.trimColor)
		slot.statueModel = rig
	end

	_pushPrestigeSeasonBoard()
end

function LeaderboardService.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	local existing = Workspace:FindFirstChild("HubLeaderboardStatues")
	if existing then
		existing:Destroy()
	end

	local folder = Instance.new("Folder")
	folder.Name = "HubLeaderboardStatues"
	folder.Parent = Workspace
	_folder = folder

	_createPedestals(folder)

	task.spawn(function()
		task.wait(INITIAL_DELAY_SECONDS)
		while _initialized do
			_refreshStatues()
			task.wait(REFRESH_INTERVAL_SECONDS)
		end
	end)
end

return LeaderboardService
