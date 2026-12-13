-- Zwei-Spieler-Test. In Studio im Bearbeiten-Modus ausfuehren (Befehlszeile oder MCP).
-- Startet Server + 2 Spieler, prueft, beendet sich selbst und gibt den Bericht zurueck.
-- Das Hilfsskript wird danach wieder entfernt; gespeichert wird nur im Studio-Test-Speicher.

local StudioTestService = game:GetService("StudioTestService")
local ServerScriptService = game:GetService("ServerScriptService")

local helper = Instance.new("Script")
helper.Name = "ZweispielerPruefer"
helper.Source = [==[
local StudioTestService = game:GetService("StudioTestService")
if StudioTestService:GetTestArgs() ~= "duo" then return end
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local errors = {}
game:GetService("LogService").MessageOut:Connect(function(text, kind)
	if kind == Enum.MessageType.MessageError and #errors < 8 then
		table.insert(errors, string.sub(text, 1, 160))
	end
end)

local report = {}
local function note(text) table.insert(report, text) end

local ok, problem = pcall(function()
	local start = os.clock()
	while #Players:GetPlayers() < 2 and os.clock() - start < 60 do task.wait(0.5) end
	note("Spieler verbunden: " .. #Players:GetPlayers())
	task.wait(15)
	for _, p in Players:GetPlayers() do
		local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		note(p.Name .. ": Figur=" .. tostring(root ~= nil)
			.. (root and (" Hoehe=" .. math.floor(root.Position.Y)) or ""))
	end
	-- beide holen nacheinander dieselbe Muenze: jeder soll sie einmal bekommen
	local coin = CollectionService:GetTagged("BonusCoin")[1]
	for _, p in Players:GetPlayers() do
		if coin and p.Character then
			p.Character:PivotTo(CFrame.new(coin.Position))
			task.wait(0.6)
			note(p.Name .. ": Muenze erhalten=" .. tostring(p:GetAttribute("Coin_" .. coin:GetAttribute("CoinId")) == true))
		end
	end
	-- einer geht: der andere muss unberuehrt weiterspielen
	local first = Players:GetPlayers()[1]
	if first then first:Kick("Zweispieler-Test") end
	task.wait(5)
	note("Nach Verlassen noch da: " .. #Players:GetPlayers())
end)
if not ok then note("PRUEFER-FEHLER: " .. tostring(problem)) end
note("Server-Fehlermeldungen: " .. (#errors == 0 and "keine" or table.concat(errors, " | ")))
StudioTestService:EndTest(table.concat(report, "\n"))
]==]
helper.Parent = ServerScriptService

local ok, result = pcall(function()
	return StudioTestService:ExecuteMultiplayerTestAsync(2, "duo")
end)
helper:Destroy()
return if ok then tostring(result) else "FEHLER: " .. tostring(result)
