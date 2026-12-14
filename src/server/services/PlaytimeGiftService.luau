--!strict

-- Geschenke fuer Spielzeit: nach 5, 10, 20, 30 und 45 Minuten Geld, ohne Knopf.
-- Nur wer sich bewegt, sammelt Zeit (AFK zaehlt nicht).

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

local PlaytimeGiftService = {}

local STEPS = {
	{ minutes = 5, cash = 100 },
	{ minutes = 10, cash = 200 },
	{ minutes = 20, cash = 350 },
	{ minutes = 30, cash = 500 },
	{ minutes = 45, cash = 750 },
}
local TICK = 5
local MOVE_STUDS = 8
local IDLE_LIMIT = 60

type Track = { seconds: number, step: number, lastPosition: Vector3, lastMoveAt: number }

local _tracks: { [Player]: Track } = {}

-- der Client zaehlt daraus den Countdown; 0 = pausiert oder alles geholt
local function _publish(player: Player, track: Track, active: boolean): ()
	local step = STEPS[track.step]
	if not step then
		player:SetAttribute("GiftSecondsLeft", -1)
		return
	end
	player:SetAttribute("GiftSecondsLeft", math.max(0, step.minutes * 60 - track.seconds))
	player:SetAttribute("GiftCash", step.cash)
	player:SetAttribute("GiftRunning", active)
end

local function _tick(player: Player): ()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return
	end
	local now = os.clock()
	local track = _tracks[player]
	if not track then
		track = { seconds = 0, step = 1, lastPosition = root.Position, lastMoveAt = now }
		_tracks[player] = track
	end
	if (root.Position - track.lastPosition).Magnitude >= MOVE_STUDS then
		track.lastPosition = root.Position
		track.lastMoveAt = now
	end
	local active = now - track.lastMoveAt < IDLE_LIMIT
	local step = STEPS[track.step]
	if step and active then
		track.seconds += TICK
		if track.seconds >= step.minutes * 60 then
			track.step += 1
			PlayerDataService.addCash(player, step.cash)
			AnalyticsService.logEconomySource(player, step.cash, "PlaytimeGift", "Step")
			PlayerDataService.sync(player)
			PlayerDataService.sendToast(
				player,
				string.format("★ Spielzeit-Bonus: +$%d", step.cash),
				Color3.fromRGB(255, 215, 70)
			)
			Workspace:SetAttribute("LastPlaytimeGift", player.UserId)
		end
	end
	_publish(player, track, active)
end

function PlaytimeGiftService.init(): ()
	Players.PlayerRemoving:Connect(function(player: Player)
		_tracks[player] = nil
	end)
	task.spawn(function()
		while true do
			SafeLoop.step("PlaytimeGiftService", function()
				task.wait(TICK)
				for _, player in Players:GetPlayers() do
					_tick(player)
				end
			end)
		end
	end)
end

return PlaytimeGiftService
