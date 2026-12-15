--!strict

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local RateLimiter = require(Shared:WaitForChild("utils"):WaitForChild("RateLimiter"))

local SecurityAudit = {}

local _transferLocks: { [Player]: boolean } = {}
local _violationCounts: { [Player]: number } = {}

function SecurityAudit.logViolation(player: Player, action: string, reason: string): ()
	local count = (_violationCounts[player] or 0) + 1
	_violationCounts[player] = count
	-- Phase 9: ein Flut-Client darf das Server-Log nicht fuellen. Die ersten 20, danach jede 100.
	if count > 20 and count % 100 ~= 0 then
		return
	end
	warn(
		string.format(
			"[SecurityAudit/WARN] Player=%s (%d) Action=%s Reason=%s Count=%d",
			player.Name,
			player.UserId,
			action,
			reason,
			count
		)
	)
end

function SecurityAudit.createLimiter(actionName: string, maxTokens: number, refillPerSec: number)
	local limiter = RateLimiter.new(maxTokens, refillPerSec)
	return {
		consume = function(player: Player, cost: number?): boolean
			local ok = limiter:consume(player.UserId, cost)
			if not ok then
				SecurityAudit.logViolation(player, actionName, "RateLimitExceeded")
			end
			return ok
		end,
		clear = function(player: Player): ()
			limiter:clear(player.UserId)
		end,
	}
end

function SecurityAudit.isValidFiniteNumber(
	value: unknown,
	minVal: number?,
	maxVal: number?
): boolean
	if typeof(value) ~= "number" then
		return false
	end
	if value ~= value or value == math.huge or value == -math.huge then
		return false
	end
	if minVal and value < minVal then
		return false
	end
	if maxVal and value > maxVal then
		return false
	end
	return true
end

function SecurityAudit.isValidString(value: unknown, maxLen: number): boolean
	if typeof(value) ~= "string" then
		return false
	end
	if #value == 0 or #value > maxLen then
		return false
	end
	return true
end

function SecurityAudit.isAlive(player: Player): (boolean, BasePart?)
	local character = player.Character
	if not character then
		return false, nil
	end
	local hrp = character:FindFirstChild("HumanoidRootPart")
	local hum = character:FindFirstChildOfClass("Humanoid")
	if not hrp or not hrp:IsA("BasePart") or not hum or hum.Health <= 0 then
		return false, nil
	end
	return true, hrp
end

function SecurityAudit.isWithinDistance(
	player: Player,
	targetPos: Vector3,
	maxDist: number,
	actionName: string
): boolean
	local alive, hrp = SecurityAudit.isAlive(player)
	if not alive or not hrp then
		return false
	end
	local dist = (hrp.Position - targetPos).Magnitude
	if dist > maxDist then
		SecurityAudit.logViolation(
			player,
			actionName,
			string.format("DistanceExceeded (%.1f > %.1f)", dist, maxDist)
		)
		return false
	end
	return true
end

-- Verhindert gleichzeitige/reentrante Item-Transfers (Anti-Duplication-Lock)
function SecurityAudit.withTransferLock<T>(player: Player, fn: () -> T): (boolean, T?)
	if _transferLocks[player] then
		SecurityAudit.logViolation(player, "ItemTransfer", "ConcurrentTransferBlocked")
		return false, nil
	end
	_transferLocks[player] = true
	local ok, result = pcall(fn)
	_transferLocks[player] = nil
	if not ok then
		warn(
			string.format(
				"[SecurityAudit/ERROR] TransferLock failed for %s: %s",
				player.Name,
				tostring(result)
			)
		)
		return false, nil
	end
	return true, result
end

function SecurityAudit.ensureUniqueItemId(item: Remotes.CarriedItem): Remotes.CarriedItem
	if not item.id or item.id == "" then
		item.id = HttpService:GenerateGUID(false)
	end
	return item
end

function SecurityAudit.init(): ()
	Players.PlayerRemoving:Connect(function(player: Player)
		_transferLocks[player] = nil
		_violationCounts[player] = nil
	end)
end

return SecurityAudit
