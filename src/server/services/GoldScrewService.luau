--!strict
-- Versteckte Goldschrauben: der Server prueft die Naehe, jede zaehlt pro Spielstand einmal.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GoldScrews = require(Shared:WaitForChild("config"):WaitForChild("GoldScrews"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

local GoldScrewService = {}

local REACH = 6
local KEY = "_screws"
local GOLD = Color3.fromRGB(255, 205, 50)
local _initialized = false

local function _collect(player: Player, mask: number): ()
	local found = GoldScrews.countMask(mask)
	local total = #GoldScrews.POSITIONS
	local text = string.format("★ Goldschraube %d/%d! +$%d", found, total, GoldScrews.REWARD)
	PlayerDataService.addCash(player, GoldScrews.REWARD)
	if found == total then
		PlayerDataService.addCash(player, GoldScrews.ALL_REWARD)
		text = string.format("★ ALLE GOLDSCHRAUBEN! +$%d", GoldScrews.ALL_REWARD)
	end
	Remotes.get("ActionFeed"):FireClient(player, { text = text, color = GOLD })
	if table.find(GoldScrews.PET_AT, found) then
		local news = if found == GoldScrews.PET_AT[1]
			then "★ NEUER ROBOTER-FREUND!"
			else "★ Dein Roboter wird stärker!"
		Remotes.get("ActionFeed"):FireClient(player, { text = news, color = GOLD })
	end
	PlayerDataService.sync(player)
end

local function _check(player: Player): ()
	local session = PlayerDataService.get(player)
	if not session then
		return
	end
	local progress = session.profile.questProgress
	local mask = progress[KEY] or 0
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 then
		for i, position in GoldScrews.POSITIONS do
			local bit = bit32.lshift(1, i - 1)
			if not bit32.btest(mask, bit) and (root.Position - position).Magnitude < REACH then
				mask = bit32.bor(mask, bit)
				progress[KEY] = mask
				_collect(player, mask)
			end
		end
	end
	if player:GetAttribute("Screws") ~= mask then
		player:SetAttribute("Screws", mask)
	end
end

function GoldScrewService.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	task.spawn(function()
		while true do
			SafeLoop.step("GoldScrewService", function()
				task.wait(0.2)
				for _, player in Players:GetPlayers() do
					_check(player)
				end
			end)
		end
	end)
end

return GoldScrewService
