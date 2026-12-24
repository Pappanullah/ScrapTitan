--!strict
-- Entwickler-Konsole: baut sich nur, wenn der Server sagt "du bist Besitzer".
-- Fuer alle anderen Spieler entsteht nichts (kein Fenster, kein Knopf, keine Taste).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local UiTheme = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("UiTheme"))
local DevConsoleWindow = require(
	script.Parent.Parent:WaitForChild("ui"):WaitForChild("hud"):WaitForChild("DevConsoleWindow")
)

local DevConsoleController = {}

local _handle: DevConsoleWindow.Handle? = nil

local function _build(): DevConsoleWindow.Handle
	local gui = Instance.new("ScreenGui")
	gui.Name = "DevConsoleGui"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 200
	gui.IgnoreGuiInset = true
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local handle = DevConsoleWindow.create(gui, {
		fire = function(action: string, params: { [string]: any }?): ()
			Remotes.get("DevConsoleAction"):FireServer(action, params)
		end,
	})

	-- kleiner Knopf, damit es auch am Handy ohne Tastatur geht
	local open = Instance.new("TextButton")
	open.Name = "DevOpenButton"
	-- nur Entwickler sehen ihn: oben rechts links neben dem Zahnrad. Dort liegen weder Schilder aus der
	-- Welt (die fruehere Stelle unter dem Bonus lag auf einem Stationsschild) noch Bonus oder Titan-Leiste.
	open.AnchorPoint = Vector2.new(1, 0)
	open.Position = UDim2.new(1, -72, 0, 14)
	open.Size = UDim2.fromOffset(64, 44)
	open.BackgroundColor3 = UiTheme.COLORS.ACCENT_AMBER
	open.Font = Enum.Font.FredokaOne
	open.Text = "DEV"
	open.TextSize = 20
	open.TextColor3 = UiTheme.COLORS.BG_VOID
	open.AutoButtonColor = true
	open.ZIndex = 10
	open.Parent = UiTheme.sideLayer("DevButtonGui")
	Instance.new("UICorner", open).CornerRadius = UDim.new(0, 12)
	open.Activated:Connect(function()
		handle.toggle()
	end)

	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if processed then
			return
		end
		if input.KeyCode == Enum.KeyCode.F9 then
			handle.toggle()
		end
	end)
	return handle
end

function DevConsoleController.init(): ()
	Remotes.get("DevConsoleState").OnClientEvent:Connect(function(payload: { [string]: any })
		if type(payload) ~= "table" then
			return
		end
		if _handle == nil then
			if payload.kind ~= "init" then
				return
			end
			_handle = _build()
		end
		local handle = _handle :: DevConsoleWindow.Handle
		if payload.kind == "open" then
			handle.open()
			return
		end
		handle.onState(payload)
	end)
	-- Server antwortet nur dem Besitzer
	task.delay(2, function()
		Remotes.get("DevConsoleAction"):FireServer("hello")
	end)
end

return DevConsoleController
