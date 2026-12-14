--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local Trove = require(Shared:WaitForChild("utils"):WaitForChild("Trove"))
local FeatureFlags = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("config")
		:WaitForChild("FeatureFlags")
)
local CoopEventConfig = require(Shared:WaitForChild("config"):WaitForChild("CoopEventConfig"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local BadgeAwardService = require(script.Parent:WaitForChild("BadgeAwardService"))

local RaidRewardService = {}

type DamageRecord = {
	player: Player,
	damage: number,
}

local BONUS_PCT_BY_RANK: { number } = { 35, 20, 10 }

local _damageByPlayer: { [Player]: number } = {}
local _totalDamage = 0
local _trove: any = nil
local _reachedMilestoneTier = 0
local MAX_HIT_DAMAGE = 50000

local function _getSortedEntries(): { DamageRecord }
	local list: { DamageRecord } = {}
	for player, dmg in pairs(_damageByPlayer) do
		if player.Parent == Players and dmg > 0 then
			table.insert(list, {
				player = player,
				damage = dmg,
			})
		else
			_damageByPlayer[player] = nil
		end
	end
	table.sort(list, function(a: DamageRecord, b: DamageRecord): boolean
		return a.damage > b.damage
	end)
	return list
end

local function _buildSummaryText(entries: { DamageRecord }): string
	if #entries == 0 then
		return "Bereit — Schaden am Titan verursachen"
	end
	local parts: { string } = {}
	local maxShow = math.min(3, #entries)
	for i = 1, maxShow do
		local e = entries[i]
		table.insert(
			parts,
			string.format("#%d %s (%d)", i, e.player.DisplayName, math.round(e.damage))
		)
	end
	return table.concat(parts, " | ")
end

local function _publishLiveAttributes(): ()
	local entries = _getSortedEntries()
	Workspace:SetAttribute("RaidTopSummary", _buildSummaryText(entries))
	Workspace:SetAttribute("RaidTotalDamage", math.round(_totalDamage))
end

local function _awardMilestone(milestone: CoopEventConfig.RaidMilestoneSpec): ()
	for participant, dmg in pairs(_damageByPlayer) do
		if participant.Parent == Players and dmg > 0 then
			PlayerDataService.addCash(participant, milestone.cashBonus)
			PlayerDataService.addSeasonXp(participant, milestone.xpBonus)
			PlayerDataService.sync(participant)
		end
	end
	Remotes.get("ActionFeed"):FireAllClients({
		text = string.format("★ %s! +$%d FÜR ALLE!", milestone.label, milestone.cashBonus),
		color = milestone.color,
	})
end

local function _checkMilestones(): ()
	for _, milestone in ipairs(CoopEventConfig.RAID_MILESTONES) do
		if milestone.tier > _reachedMilestoneTier and _totalDamage >= milestone.threshold then
			_reachedMilestoneTier = milestone.tier
			_awardMilestone(milestone)
		end
	end
	Workspace:SetAttribute("RaidMilestoneTier", _reachedMilestoneTier)
end

function RaidRewardService.recordDamage(player: Player, amount: number): ()
	if player.Parent ~= Players then
		return
	end
	if type(amount) ~= "number" or amount ~= amount or amount <= 0 or amount == math.huge then
		return
	end
	amount = math.min(amount, MAX_HIT_DAMAGE)
	_damageByPlayer[player] = (_damageByPlayer[player] or 0) + amount
	_totalDamage += amount
	_publishLiveAttributes()
	_checkMilestones()
end

function RaidRewardService.payoutAndReset(killed: boolean?): ()
	local entries = _getSortedEntries()
	local totalSnapshot = math.round(_totalDamage)
	table.clear(_damageByPlayer)
	_totalDamage = 0
	_reachedMilestoneTier = 0
	Workspace:SetAttribute("RaidMilestoneTier", _reachedMilestoneTier)

	if #entries == 0 or totalSnapshot <= 0 then
		Workspace:SetAttribute("RaidTotalDamage", 0)
		Workspace:SetAttribute("RaidTopSummary", "Bereit — Schaden am Titan verursachen")
		return
	end

	-- jeder, der mitgeschnitten hat, nicht nur die ersten drei
	-- das Abzeichen gibt es nur, wenn er wirklich besiegt wurde
	if killed then
		for _, entry in entries do
			BadgeAwardService.titanDefeated(entry.player)
		end
	end

	local basePool = math.clamp(math.round(totalSnapshot * 0.18), 120, 20000)
	local winners: { Remotes.RaidMvpEntry } = {}
	local mvp = entries[1]

	for rank = 1, math.min(3, #entries) do
		local entry = entries[rank]
		local targetPlayer = entry.player
		local bonusPct = BONUS_PCT_BY_RANK[rank] or 10
		local bonusCash = math.max(25, math.round(basePool * (bonusPct / 100)))
		-- ohne Kisten gibt es auch keine Gratis-Kiste
		local freeSpinGranted = rank == 1 and FeatureFlags.CRATES

		PlayerDataService.addCash(targetPlayer, bonusCash)
		if freeSpinGranted then
			local session = PlayerDataService.get(targetPlayer)
			if session then
				session.profile.freeSpins = (session.profile.freeSpins or 0) + 1
			end
		end
		PlayerDataService.sync(targetPlayer)

		-- die Meldung uebernimmt das Abschluss-Schild weiter unten
		local toastColor = if rank == 1
			then Color3.fromRGB(255, 210, 60)
			else Color3.fromRGB(0, 235, 255)

		local char = targetPlayer.Character
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if hrp and hrp:IsA("BasePart") then
			local orbPayload: Remotes.LootOrbBurstPayload = {
				origin = hrp.Position + Vector3.new(0, 4, 0),
				count = if rank == 1 then 12 else 7,
				color = toastColor,
				cashAmount = bonusCash,
				rarityLabel = if rank == 1 then "RAID MVP" else string.format("RAID #%d", rank),
			}
			Remotes.get("LootOrbBurst"):FireClient(targetPlayer, orbPayload)
		end

		table.insert(winners, {
			rank = rank,
			userId = targetPlayer.UserId,
			displayName = targetPlayer.DisplayName,
			damage = math.round(entry.damage),
			bonusPercent = bonusPct,
			bonusCash = bonusCash,
			freeSpinGranted = freeSpinGranted,
		})
	end

	Workspace:SetAttribute("LastRaidMvpName", mvp.player.DisplayName)
	Workspace:SetAttribute("RaidTotalDamage", 0)
	Workspace:SetAttribute("RaidTopSummary", "Bereit — Schaden am Titan verursachen")

	-- jeder Helfer sieht seine eigene Beute
	for _, entry in entries do
		if entry.player.Parent ~= Players then
			continue
		end
		local cash = 0
		for _, winner in winners do
			if winner.userId == entry.player.UserId then
				cash = winner.bonusCash
			end
		end
		local share = math.clamp(math.round(entry.damage / totalSnapshot * 100), 1, 100)
		local bannerPayload: Remotes.RaidMvpBannerPayload = {
			mvpName = mvp.player.DisplayName,
			mvpDamage = math.round(mvp.damage),
			totalDamage = totalSnapshot,
			winners = winners,
			isTest = false,
			title = if killed then "TITAN BESIEGT!" else "TITAN IST WEG!",
			subtitle = if cash > 0
				then string.format("Dein Anteil: %d%%  ·  +$%d", share, cash)
				else string.format("Dein Anteil: %d%%", share),
		}
		Remotes.get("RaidMvpBanner"):FireClient(entry.player, bannerPayload)
	end
end

-- Reine Threshold-Aufloesung, 0 DataStore-Writes, State/Attribute werden wiederhergestellt.
function RaidRewardService.simulateMilestonesForTest(player: Player): boolean
	local ms = CoopEventConfig.RAID_MILESTONES
	if #ms ~= 3 then
		return false
	end
	local function resolveTier(total: number): number
		local tier = 0
		for _, m in ipairs(ms) do
			if total >= m.threshold then
				tier = m.tier
			end
		end
		return tier
	end
	local ok = resolveTier(0) == 0
		and resolveTier(ms[1].threshold - 1) == 0
		and resolveTier(ms[1].threshold) == 1
		and resolveTier(ms[2].threshold) == 2
		and resolveTier(ms[3].threshold) == 3
		and resolveTier(ms[3].threshold * 10) == 3
	local prevAttr = Workspace:GetAttribute("RaidMilestoneTier")
	Workspace:SetAttribute("RaidMilestoneTier", _reachedMilestoneTier)
	Workspace:SetAttribute("RaidMilestoneTier", prevAttr)
	return ok and player.Parent == Players
end

function RaidRewardService.triggerMvpTest(player: Player): ()
	local summary = string.format("#1 %s (12500)", player.DisplayName)
	Workspace:SetAttribute("LastRaidMvpName", player.DisplayName)
	Workspace:SetAttribute("RaidTopSummary", summary)

	local bannerPayload: Remotes.RaidMvpBannerPayload = {
		mvpName = player.DisplayName,
		mvpDamage = 12500,
		totalDamage = 12500,
		winners = {
			{
				rank = 1,
				userId = player.UserId,
				displayName = player.DisplayName,
				damage = 12500,
				bonusPercent = 35,
				bonusCash = 750,
				freeSpinGranted = true,
			},
		},
		isTest = true,
	}
	Remotes.get("RaidMvpBanner"):FireAllClients(bannerPayload)
end

function RaidRewardService.init(): ()
	if _trove then
		_trove:Destroy()
		_trove = nil
	end

	local trove = Trove.new()
	_trove = trove

	trove:Connect(Players.PlayerRemoving, function(player: Player)
		_damageByPlayer[player] = nil
		_publishLiveAttributes()
	end)

	Workspace:SetAttribute("RaidTotalDamage", 0)
	Workspace:SetAttribute("RaidTopSummary", "Bereit — Schaden am Titan verursachen")
	Workspace:SetAttribute("RaidMilestoneTier", 0)
end

return RaidRewardService
