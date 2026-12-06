--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))

local CHECK_INTERVAL = 2.0
local MIN_CORE_PASSIVE = 10
local BOUNTY_MULTIPLIER = 25
local MIN_BOUNTY = 250
local MAX_BOUNTY = 1000
local CLAIM_SEASON_XP = 35
local GOLD_COLOR = Color3.fromRGB(255, 215, 65)

local BountyService = {}

local _initialized = false
local _removingConn: RBXScriptConnection? = nil

local function _removeBountyTag(player: Player): ()
	local character = player.Character
	if not character then
		return
	end
	local head = character:FindFirstChild("Head")
	if not head then
		return
	end
	local tag = head:FindFirstChild("BountyTag")
	if tag then
		tag:Destroy()
	end
end

local function _attachBountyTag(player: Player, amount: number): ()
	local character = player.Character
	if not character then
		return
	end
	local head = character:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") then
		return
	end

	local existing = head:FindFirstChild("BountyTag")
	if existing and existing:IsA("BillboardGui") then
		local label = existing:FindFirstChildOfClass("TextLabel")
		if label then
			label.Text = "BOUNTY: $" .. tostring(amount)
		end
		return
	end

	local gui = Instance.new("BillboardGui")
	gui.Name = "BountyTag"
	gui.Adornee = head
	gui.Size = UDim2.fromOffset(160, 36)
	gui.StudsOffset = Vector3.new(0, 3.2, 0)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 120
	gui.LightInfluence = 0

	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(28, 22, 8)
	label.BackgroundTransparency = 0.2
	label.Text = "BOUNTY: $" .. tostring(amount)
	label.TextColor3 = GOLD_COLOR
	label.TextStrokeTransparency = 0.2
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = label

	local stroke = Instance.new("UIStroke")
	stroke.Color = GOLD_COLOR
	stroke.Thickness = 1.5
	stroke.Parent = label

	gui.Parent = head
end

local function _clearBounty(player: Player): ()
	if player:GetAttribute("BountyAmount") ~= nil then
		player:SetAttribute("BountyAmount", nil)
	end
	_removeBountyTag(player)
end

local function _getQualifyingCorePassive(player: Player): number?
	if not PlayerDataService.isCarryingCore(player) then
		return nil
	end
	local session = PlayerDataService.get(player)
	if not session then
		return nil
	end

	local bestPassive = 0
	for _, item in ipairs(session.carriedItems) do
		if item.isCore and item.passiveCashPerSec > bestPassive then
			bestPassive = item.passiveCashPerSec
		end
	end

	if bestPassive >= MIN_CORE_PASSIVE then
		return bestPassive
	end
	return nil
end

function BountyService.claimBounty(attacker: Player, victim: Player): ()
	if attacker == victim then
		return
	end

	local rawBounty = victim:GetAttribute("BountyAmount")
	if typeof(rawBounty) ~= "number" or rawBounty <= 0 then
		return
	end

	local bounty = math.floor(rawBounty)
	_clearBounty(victim)

	PlayerDataService.addCash(attacker, bounty)
	PlayerDataService.addSeasonXp(attacker, CLAIM_SEASON_XP)
	PlayerDataService.sync(attacker)

	PlayerDataService.sendToast(
		attacker,
		string.format("KOPFGELD KASSIERT! +$%d (+%d Season XP)", bounty, CLAIM_SEASON_XP),
		GOLD_COLOR
	)

	Remotes.get("ActionFeed"):FireAllClients({
		text = string.format(
			"%s hat $%d Kopfgeld auf %s kassiert!",
			attacker.DisplayName,
			bounty,
			victim.DisplayName
		),
		color = GOLD_COLOR,
	})
end

function BountyService.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	_removingConn = Players.PlayerRemoving:Connect(function(player: Player)
		_clearBounty(player)
	end)

	task.spawn(function()
		while _initialized do
			for _, player in ipairs(Players:GetPlayers()) do
				local corePassive = _getQualifyingCorePassive(player)
				if corePassive then
					local existing = player:GetAttribute("BountyAmount")
					if typeof(existing) ~= "number" or existing <= 0 then
						local bounty = math.clamp(
							math.round(corePassive * BOUNTY_MULTIPLIER),
							MIN_BOUNTY,
							MAX_BOUNTY
						)
						player:SetAttribute("BountyAmount", bounty)
						_attachBountyTag(player, bounty)
						Remotes.get("ActionFeed"):FireAllClients({
							text = string.format(
								"KOPFGELD! $%d auf %s ausgesetzt!",
								bounty,
								player.DisplayName
							),
							color = GOLD_COLOR,
						})
					else
						_attachBountyTag(player, existing)
					end
				else
					_clearBounty(player)
				end
			end
			task.wait(CHECK_INTERVAL)
		end
	end)
end

return BountyService
