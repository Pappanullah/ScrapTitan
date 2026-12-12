-- Studio-Werkzeug (kein Spielcode): automatischer Testspieler fuer die Spielzeit-Messung.
-- Im Play-Modus als LocalScript unter PlayerGui einsetzen. Er laeuft zum Titan, schneidet ueber
-- denselben Server-Befehl wie der Knopf, verkauft am Trichter, kauft das billigste Upgrade und
-- schreibt jedes Ereignis mit Zeitstempel in PlayerGui.TestLog (StringValue).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local Upgrades = require(Shared:WaitForChild("config"):WaitForChild("Upgrades"))

local player = Players.LocalPlayer
local log = Instance.new("StringValue")
log.Name = "TestLog"
log.Parent = player.PlayerGui

local DURATION = 900
local started = os.clock()
local lines = {}
local function add(text: string)
	table.insert(lines, string.format("%4.0f %s", os.clock() - started, text))
	log.Value = table.concat(lines, "\n")
end

-- Startwerte, bis die erste Server-Meldung kommt
local state: any = { carriedItems = {}, currentWeight = 0, maxWeight = 30, cash = 0, upgrades = {} }
local last = { weight = 0, cash = 0, items = 0, rebirths = 0 }
Remotes.get("StateSync").OnClientEvent:Connect(function(payload)
	state = payload
end)

local function character(): (Model?, Humanoid?, BasePart?)
	local model = player.Character
	local humanoid = model and model:FindFirstChildOfClass("Humanoid")
	local root = model and model:FindFirstChild("HumanoidRootPart")
	return model, humanoid, root :: BasePart?
end

local function target(from: Vector3): BasePart?
	local titan = workspace:FindFirstChild("ActiveTitan", true)
	if not titan then
		return nil
	end
	local best, bestDistance = nil, math.huge
	for _, part in titan:GetDescendants() do
		if part:IsA("BasePart") then
			local group = part:GetAttribute("IsBreakGroup") == true and (part:GetAttribute("Hp") or 0) > 0
			local core = part:GetAttribute("IsTitanCore") == true and part:GetAttribute("CoreLocked") ~= true
			if group or core then
				local distance = (part.Position - from).Magnitude
				if distance < bestDistance then
					best, bestDistance = part, distance
				end
			end
		end
	end
	return best
end

local FUNNEL = Vector3.new(22, 3, 70)
local titanThere = true
local alive = true
local milestones: { [string]: boolean } = {}
local function once(key: string, text: string)
	if not milestones[key] then
		milestones[key] = true
		add(text)
	end
end

add("start")
while os.clock() - started < DURATION do
	task.wait(0.36)
	local _, humanoid, root = character()
	if not humanoid or not root or humanoid.Health <= 0 then
		if alive then
			alive = false
			add("gestorben")
		end
		continue
	end
	alive = true
	local titan = workspace:FindFirstChild("ActiveTitan", true)
	if titanThere and not titan then
		titanThere = false
		add("titan weg")
	elseif not titanThere and titan then
		titanThere = true
		add("neuer titan " .. tostring(titan:GetAttribute("TitanId") or ""))
	end
	local items = #state.carriedItems
	if items > last.items then
		once("erste_beute", "erste Beute")
	end
	if state.cash > last.cash + 1 and state.currentWeight < last.weight then
		add(string.format("verkauft +%d (cash %d)", state.cash - last.cash, state.cash))
	end
	last.items, last.weight, last.cash = items, state.currentWeight, state.cash

	if state.currentWeight >= state.maxWeight * 0.9 then
		once("voll", "tasche voll")
		humanoid:MoveTo(FUNNEL)
		continue
	end

	local bestId, bestCost = nil, math.huge
	for _, id in { "CutterPower", "CarryCapacity", "WalkSpeed", "MagnetRadius" } do
		local cost = Upgrades.getNextCost(id :: any, state.upgrades[id] or 1)
		if cost and cost < bestCost then
			bestId, bestCost = id, cost
		end
	end
	if bestId and state.cash >= bestCost then
		add(string.format("upgrade %s stufe %d (%d)", bestId, (state.upgrades[bestId] or 1) + 1, bestCost))
		Remotes.get("BuyUpgrade"):FireServer(bestId)
		task.wait(1)
		continue
	elseif not bestId then
		once("maxed", "alle Upgrades maximal")
	end

	local part = target(root.Position)
	if not part then
		humanoid:MoveTo(Vector3.new(0, 3, 24))
		continue
	end
	local flat = Vector3.new(part.Position.X, root.Position.Y, part.Position.Z)
	local reach = part.Size.Magnitude * 0.45 + 14
	if (part.Position - root.Position).Magnitude > reach then
		local away = (root.Position - flat)
		away = if away.Magnitude > 0.1 then away.Unit else Vector3.zAxis
		humanoid:MoveTo(flat + away * 9)
	else
		Remotes.get("CutBreakGroup"):FireServer(part)
		once("erster_schnitt", "erster Schnitt")
	end
end
add(string.format("ende cash=%d rebirths=%d", state and state.cash or -1, state and state.rebirths or 0))
