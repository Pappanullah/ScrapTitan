--!strict
-- Goldmuenze ganz oben auf dem Riesenrad: wer mitfaehrt, sammelt sie ein.
-- Der Server prueft selbst, wo die Figur ist; das Geraet meldet nichts.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))

local FerrisRewardService = {}

local REWARD = 50
local COOLDOWN = 180 -- Sekunden je Spieler
local REACH = 6

local _initialized = false
local _nextAt: { [Player]: number } = {}

local function _coin(): BasePart?
	local coin = CollectionService:GetTagged("FerrisCoin")[1]
	return if coin and coin:IsA("BasePart") then coin else nil
end

local function _check(player: Player, coin: BasePart): ()
	if os.clock() < (_nextAt[player] or 0) then
		return
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") or not PlayerDataService.get(player) then
		return
	end
	if (root.Position - coin.Position).Magnitude > REACH then
		return
	end
	_nextAt[player] = os.clock() + COOLDOWN
	-- das Geraet blendet die Muenze solange aus
	player:SetAttribute("FerrisCoinTaken", true)
	PlayerDataService.addCash(player, REWARD)
	PlayerDataService.sync(player)
	PlayerDataService.sendToast(
		player,
		"Riesenrad-Münze: +$" .. tostring(REWARD),
		Color3.fromRGB(255, 208, 56)
	)
	task.delay(COOLDOWN, function()
		if player.Parent then
			player:SetAttribute("FerrisCoinTaken", nil)
		end
	end)
end

function FerrisRewardService.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	Players.PlayerRemoving:Connect(function(player: Player)
		_nextAt[player] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(0.3)
			local coin = _coin()
			if coin then
				for _, player in Players:GetPlayers() do
					_check(player, coin)
				end
			end
		end
	end)
end

return FerrisRewardService
