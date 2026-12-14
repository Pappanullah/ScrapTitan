--!strict
-- Goldmuenzen in der Luft (Riesenrad oben, ueber den Trampolinen): wer hinkommt, sammelt sie ein.
-- Der Server prueft selbst, wo die Figur ist; das Geraet meldet nichts.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

local BonusCoinService = {}

local COOLDOWN = 180 -- Sekunden je Spieler und Muenze
local REACH = 6

local _initialized = false
local _nextAt: { [Player]: { [string]: number } } = {}

local function _check(player: Player, root: BasePart, coin: BasePart): ()
	local id = coin:GetAttribute("CoinId")
	local reward = coin:GetAttribute("Reward")
	if type(id) ~= "string" or type(reward) ~= "number" then
		return
	end
	local times = _nextAt[player]
	if os.clock() < (times[id] or 0) or (root.Position - coin.Position).Magnitude > REACH then
		return
	end
	times[id] = os.clock() + COOLDOWN
	-- das Geraet blendet die Muenze solange aus
	player:SetAttribute("Coin_" .. id, true)
	PlayerDataService.addCash(player, reward)
	PlayerDataService.sync(player)
	PlayerDataService.sendToast(
		player,
		"Münze: +$" .. tostring(reward),
		Color3.fromRGB(255, 208, 56)
	)
	task.delay(COOLDOWN, function()
		if player.Parent then
			player:SetAttribute("Coin_" .. id, nil)
		end
	end)
end

function BonusCoinService.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	Players.PlayerRemoving:Connect(function(player: Player)
		_nextAt[player] = nil
	end)
	task.spawn(function()
		while true do
			SafeLoop.step("BonusCoinService", function()
				-- oft genug, um auch den Scheitelpunkt eines Sprungs zu treffen
				task.wait(0.1)
				local coins = CollectionService:GetTagged("BonusCoin")
				for _, player in Players:GetPlayers() do
					local character = player.Character
					local root = character and character:FindFirstChild("HumanoidRootPart")
					if
						not root
						or not root:IsA("BasePart")
						or not PlayerDataService.get(player)
					then
						continue
					end
					_nextAt[player] = _nextAt[player] or {}
					for _, coin in coins do
						if coin:IsA("BasePart") then
							_check(player, root, coin)
						end
					end
				end
			end)
		end
	end)
end

return BonusCoinService
