--!strict
-- Entwickler-Konsole: baut sich nur, wenn der Server sagt "du bist Besitzer".
-- Fuer alle anderen Spieler entsteht nichts (kein Fenster, kein Knopf, keine Taste).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local UiTheme = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("UiTheme"))
local StudsUiKit =
	require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("hud"):WaitForChild("StudsUiKit"))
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
	local small = UiTheme.isSmallScreen()
	local open = Instance.new("TextButton")
	open.Name = "DevOpenButton"
	open.AnchorPoint = if small then Vector2.new(0, 0.5) else Vector2.new(0, 1)
	-- am Handy neben MAP und GEAR, sonst unten links neben BUCH
	open.Position = if small then UDim2.new(0, 298, 0.5, 64) else UDim2.new(0, 316, 1, -12)
	open.Size = if small then UDim2.fromOffset(84, 48) else UDim2.fromOffset(86, 44)
	open.BackgroundColor3 = UiTheme.COLORS.ACCENT_AMBER
	open.Font = Enum.Font.FredokaOne
	open.Text = "DEV"
	open.TextSize = 18
	open.TextColor3 = UiTheme.COLORS.BG_VOID
	open.AutoButtonColor = false
	open.ZIndex = 10
	open.Parent = UiTheme.sideLayer("DevButtonGui")
	Instance.new("UICorner", open).CornerRadius = UDim.new(0, 12)
	local devPad = Instance.new("UIPadding")
	devPad.PaddingLeft = UDim.new(0, 26)
	devPad.Parent = open
	local devIc = StudsUiKit.createIcon(open, "icon_settings", UDim2.fromOffset(22, 22), nil, 12)
	devIc.AnchorPoint = Vector2.new(0, 0.5)
	devIc.Position = UDim2.new(0, -20, 0.5, 0)
	StudsUiKit.addOutline(open, 3)
	StudsUiKit.applyButtonGloss(open, 0.72)
	StudsUiKit.attachMotion(open)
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
