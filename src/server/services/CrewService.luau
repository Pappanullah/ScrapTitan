--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local CoopEventConfig = require(Shared:WaitForChild("config"):WaitForChild("CoopEventConfig"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

type CrewRecord = {
	leader: Player,
	members: { Player },
}

local MAX_CREW_SIZE = 3
local COOP_CUT_WINDOW = 4.0

local CrewService = {}

local _crewsByLeaderId: { [number]: CrewRecord } = {}
local _playerCrewLeaderId: { [Player]: number } = {}
local _lastCutAt: { [Player]: number } = {}
local _limiter = SecurityAudit.createLimiter("CrewAction", 4, 2)

local function _syncBadge(player: Player): ()
	local char = player.Character
	local head = if char then char:FindFirstChild("Head") else nil
	if not head then
		return
	end

	local existing = head:FindFirstChild("CrewSquadBadge")
	local leaderId = _playerCrewLeaderId[player]
	local crew = if leaderId then _crewsByLeaderId[leaderId] else nil

	if crew then
		if not existing then
			local bb = Instance.new("BillboardGui")
			bb.Name = "CrewSquadBadge"
			bb.Size = UDim2.fromOffset(90, 22)
			bb.StudsOffset = Vector3.new(0, 2.2, 0)
			bb.MaxDistance = 75
			bb.LightInfluence = 0
			bb.Parent = head

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.fromScale(1, 1)
			lbl.BackgroundColor3 = Color3.fromRGB(25, 110, 55)
			lbl.BackgroundTransparency = 0.2
			lbl.Text = "CREW"
			lbl.TextColor3 = Color3.fromRGB(130, 255, 165)
			lbl.TextScaled = true
			lbl.Font = Enum.Font.GothamBold
			lbl.Parent = bb
			Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 6)
		end
	elseif existing then
		existing:Destroy()
	end
end

function CrewService.getSquadSynergyMultiplier(player: Player): number
	local leaderId = _playerCrewLeaderId[player]
	local crew = if leaderId then _crewsByLeaderId[leaderId] else nil
	local size = if crew then #crew.members else 1
	return CoopEventConfig.computeSquadSynergyMult(size)
end

local function _broadcastAll(): ()
	local summaries: { Remotes.CrewSummary } = {}
	for leaderId, crew in pairs(_crewsByLeaderId) do
		table.insert(summaries, {
			leaderUserId = leaderId,
			leaderName = crew.leader.DisplayName,
			count = #crew.members,
		})
	end

	for _, player in ipairs(Players:GetPlayers()) do
		local leaderId = _playerCrewLeaderId[player]
		local crew = if leaderId then _crewsByLeaderId[leaderId] else nil
		local memberNames: { string } = {}
		if crew then
			for _, m in ipairs(crew.members) do
				table.insert(memberNames, m.DisplayName)
			end
		end
		local payload: Remotes.CrewUpdatePayload = {
			inCrew = crew ~= nil,
			leaderName = if crew then crew.leader.DisplayName else "",
			memberNames = memberNames,
			availableCrews = summaries,
		}
		Remotes.get("CrewUpdate"):FireClient(player, payload)
		_syncBadge(player)
		player:SetAttribute("SquadSynergyMult", CrewService.getSquadSynergyMultiplier(player))
	end
end

local function _removeFromCrew(player: Player): ()
	local leaderId = _playerCrewLeaderId[player]
	if not leaderId then
		return
	end
	_playerCrewLeaderId[player] = nil
	local crew = _crewsByLeaderId[leaderId]
	if not crew then
		return
	end

	for i, m in ipairs(crew.members) do
		if m == player then
			table.remove(crew.members, i)
			break
		end
	end

	if #crew.members == 0 then
		_crewsByLeaderId[leaderId] = nil
	elseif crew.leader == player then
		local newLeader = crew.members[1]
		_crewsByLeaderId[leaderId] = nil
		crew.leader = newLeader
		_crewsByLeaderId[newLeader.UserId] = crew
		for _, m in ipairs(crew.members) do
			_playerCrewLeaderId[m] = newLeader.UserId
		end
	end
end

function CrewService.areCrewmates(p1: Player, p2: Player): boolean
	if p1 == p2 then
		return true
	end
	local c1 = _playerCrewLeaderId[p1]
	local c2 = _playerCrewLeaderId[p2]
	return c1 ~= nil and c1 == c2
end

function CrewService.notifyCrewDockAlarm(victim: Player, thiefName: string, socketIndex: number): ()
	local leaderId = _playerCrewLeaderId[victim]
	local crew = if leaderId then _crewsByLeaderId[leaderId] else nil
	if not crew then
		return
	end
	for _, member in ipairs(crew.members) do
		if member ~= victim and member.Parent == Players then
			Remotes.get("SabotageFeedback"):FireClient(member, {
				isDockAlarm = true,
			})
			PlayerDataService.sendToast(
				member,
				string.format(
					"CREW-ALARM! %s klaut bei %s (Sockel %d)!",
					thiefName,
					victim.DisplayName,
					socketIndex
				),
				Color3.fromRGB(255, 65, 65)
			)
		end
	end
end

function CrewService.recordTitanCut(player: Player): ()
	_lastCutAt[player] = os.clock()
end

function CrewService.getCoopCutMultiplier(player: Player): number
	local leaderId = _playerCrewLeaderId[player]
	local crew = if leaderId then _crewsByLeaderId[leaderId] else nil
	if not crew or #crew.members < 2 then
		return 1.0
	end
	local now = os.clock()
	for _, member in ipairs(crew.members) do
		if
			member ~= player
			and _lastCutAt[member]
			and now - _lastCutAt[member] <= COOP_CUT_WINDOW
		then
			return 1.15
		end
	end
	return 1.0
end

function CrewService.init(): ()
	Remotes.get("CrewAction").OnServerEvent
		:Connect(function(player: Player, action: unknown, arg: unknown)
			if not _limiter.consume(player) then
				return
			end
			if typeof(action) ~= "string" then
				SecurityAudit.logViolation(player, "CrewAction", "InvalidActionType")
				return
			end

			if action == "Create" then
				_removeFromCrew(player)
				_crewsByLeaderId[player.UserId] = {
					leader = player,
					members = { player },
				}
				_playerCrewLeaderId[player] = player.UserId
				_broadcastAll()
				PlayerDataService.sendToast(
					player,
					"Team gegründet (höchstens 3 Spieler)!",
					Color3.fromRGB(110, 255, 145)
				)
			elseif action == "Leave" then
				_removeFromCrew(player)
				_broadcastAll()
				PlayerDataService.sendToast(player, "Team verlassen.", Color3.fromRGB(255, 200, 90))
			elseif action == "Join" then
				if not SecurityAudit.isValidFiniteNumber(arg, 1, nil) then
					SecurityAudit.logViolation(player, "CrewAction", "InvalidLeaderId")
					return
				end
				local targetId = math.floor(arg :: number)
				local crew = _crewsByLeaderId[targetId]
				if not crew then
					PlayerDataService.sendToast(
						player,
						"Dieses Team gibt es nicht mehr.",
						Color3.fromRGB(255, 100, 100)
					)
					return
				end
				if #crew.members >= MAX_CREW_SIZE then
					PlayerDataService.sendToast(
						player,
						"Das Team ist voll (3/3)!",
						Color3.fromRGB(255, 100, 100)
					)
					return
				end
				_removeFromCrew(player)
				table.insert(crew.members, player)
				_playerCrewLeaderId[player] = crew.leader.UserId
				_broadcastAll()
				PlayerDataService.sendToast(
					player,
					string.format(
						"Team von %s beigetreten (+15%% Schnittkraft)!",
						crew.leader.DisplayName
					),
					Color3.fromRGB(110, 255, 145)
				)
			end
		end)

	for _, existing in ipairs(Players:GetPlayers()) do
		existing:SetAttribute("SquadSynergyMult", CrewService.getSquadSynergyMultiplier(existing))
	end

	Players.PlayerAdded:Connect(function(player: Player)
		player:SetAttribute("SquadSynergyMult", CrewService.getSquadSynergyMultiplier(player))
		player.CharacterAdded:Connect(function()
			task.defer(function()
				_syncBadge(player)
			end)
		end)
		task.defer(_broadcastAll)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_lastCutAt[player] = nil
		_limiter.clear(player)
		_removeFromCrew(player)
		_broadcastAll()
	end)
end

return CrewService
