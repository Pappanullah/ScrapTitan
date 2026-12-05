--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local WorldBuilderService = require(script.Parent:WaitForChild("WorldBuilderService"))

local FinisherChainService = {}

local CHAIN_WINDOW_SECONDS = 10.0
local MAX_CHAIN_STACKS = 5
local CRIT_BONUS_PER_STACK = 0.08
local CASH_BONUS_PER_STACK = 0.06

local _chainCount = 0
local _chainUntil = 0
local _initialized = false

local function _computeCritMult(count: number): number
	return 1.0 + count * CRIT_BONUS_PER_STACK
end

local function _syncState(): ()
	local mult = _computeCritMult(_chainCount)
	Workspace:SetAttribute("FinisherChainCount", _chainCount)
	Workspace:SetAttribute("FinisherChainUntil", _chainUntil)
	Workspace:SetAttribute("FinisherChainMult", mult)

	local setPylonState = (WorldBuilderService :: any).setFinisherChainPylonState
	if type(setPylonState) == "function" then
		setPylonState(_chainCount)
	end
end

function FinisherChainService.resetFinisherChainState(): ()
	_chainCount = 0
	_chainUntil = 0
	_syncState()
end

function FinisherChainService.getCashMultiplier(): number
	if _chainCount > 0 and os.clock() >= _chainUntil then
		FinisherChainService.resetFinisherChainState()
	end
	return 1.0 + _chainCount * CASH_BONUS_PER_STACK
end

function FinisherChainService.recordWeakpointBreak(_player: Player?): ()
	local now = os.clock()
	if _chainCount > 0 and now >= _chainUntil then
		_chainCount = 0
	end

	local prevCount = _chainCount
	_chainCount = math.min(MAX_CHAIN_STACKS, _chainCount + 1)
	_chainUntil = now + CHAIN_WINDOW_SECONDS
	_syncState()

	if _chainCount == MAX_CHAIN_STACKS and prevCount < MAX_CHAIN_STACKS then
		Remotes.get("ActionFeed"):FireAllClients({
			text = "⚡ APEX FINISHER CHAIN ×5! +40% CRIT",
			color = Color3.fromRGB(255, 210, 65),
		})
	end
end

function FinisherChainService.registerChainHitForTest(player: Player?): ()
	FinisherChainService.recordWeakpointBreak(player)
end

function FinisherChainService.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	FinisherChainService.resetFinisherChainState()

	RunService.Heartbeat:Connect(function()
		if _chainCount <= 0 then
			return
		end
		if os.clock() >= _chainUntil then
			FinisherChainService.resetFinisherChainState()
		end
	end)
end

return FinisherChainService
