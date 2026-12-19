--!strict
-- Karte der Inseln: Knopf links, Taste M. Eigenes ScreenGui, damit MainHud unberuehrt bleibt.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local UiTheme = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("UiTheme"))
local StudsUiKit =
	require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("hud"):WaitForChild("StudsUiKit"))
local ZoneMapWindow = require(
	script.Parent.Parent:WaitForChild("ui"):WaitForChild("hud"):WaitForChild("ZoneMapWindow")
)

local ZoneMapController = {}

function ZoneMapController.init(): ()
	local gui = Instance.new("ScreenGui")
	gui.Name = "ZoneMapGui"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 40
	gui.IgnoreGuiInset = true
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local handle = ZoneMapWindow.create(gui, {
		fire = function(action: string, id: string?): ()
			Remotes.get("ZoneMapAction"):FireServer(action, id)
		end,
	})
	Remotes.get("ZoneMapState").OnClientEvent:Connect(function(payload: any)
		if type(payload) == "table" then
			handle.onState(payload)
		end
	end)

	local small = UiTheme.isSmallScreen()
	local open = Instance.new("TextButton")
	open.Name = "MapOpenButton"
	open.AnchorPoint = if small then Vector2.new(0, 0.5) else Vector2.new(0, 1)
	open.Position = if small then UDim2.new(0, 6, 0.5, 64) else UDim2.new(0, 10, 1, -12)
	open.Size = if small then UDim2.fromOffset(92, 52) else UDim2.fromOffset(96, 44)
	open.BackgroundColor3 = UiTheme.COLORS.ACCENT_CYAN
	open.Font = Enum.Font.FredokaOne
	open.Text = "MAP"
	open.TextSize = 18
	open.TextScaled = false
	open.TextColor3 = UiTheme.COLORS.BG_VOID
	open.AutoButtonColor = false
	open.ZIndex = 10
	open.Parent = UiTheme.sideLayer("MapButtonGui")
	Instance.new("UICorner", open).CornerRadius = UDim.new(0, 12)
	local mapPad = Instance.new("UIPadding")
	mapPad.PaddingLeft = UDim.new(0, 28)
	mapPad.Parent = open
	local mapIc = StudsUiKit.createIcon(open, "icon_map", UDim2.fromOffset(24, 24), nil, 12)
	mapIc.AnchorPoint = Vector2.new(0, 0.5)
	mapIc.Position = UDim2.new(0, -22, 0.5, 0)
	StudsUiKit.addOutline(open, 3)
	StudsUiKit.applyButtonGloss(open, 0.72)
	StudsUiKit.attachMotion(open)
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 20
	limit.Parent = open
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 4)
	pad.PaddingRight = UDim.new(0, 4)
	pad.Parent = open
	open.Activated:Connect(function()
		handle.toggle()
	end)

	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if not processed and input.KeyCode == Enum.KeyCode.M then
			handle.toggle()
		end
	end)
end

return ZoneMapController
