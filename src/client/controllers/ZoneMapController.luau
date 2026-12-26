--!strict
-- Karte der Inseln: Knopf links, Taste M. Eigenes ScreenGui, damit MainHud unberuehrt bleibt.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local UiTheme = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("UiTheme"))
local UiKit = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("UiKit"))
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

	local open = Instance.new("TextButton")
	open.Name = "MapOpenButton"
	local tileW, tileH = UiKit.navTileSize()
	open.AnchorPoint = Vector2.new(0, 0.5)
	open.Position = UDim2.new(0, 6, 0.5, 64)
	open.Size = UDim2.fromOffset(tileW, tileH)
	open.BackgroundColor3 = UiTheme.COLORS.ACCENT_CYAN
	open.Font = Enum.Font.FredokaOne
	open.Text = "KARTE"
	open.TextScaled = true
	open.TextColor3 = UiTheme.COLORS.BG_VOID
	open.TextStrokeColor3 = UiTheme.COLORS.TEXT_MAIN
	open.TextStrokeTransparency = 0.5
	open.AutoButtonColor = true
	open.ZIndex = 10
	open.Parent = UiTheme.sideLayer("MapButtonGui")
	Instance.new("UICorner", open).CornerRadius = UDim.new(0, 12)
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 20
	limit.Parent = open
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 4)
	pad.PaddingRight = UDim.new(0, 4)
	pad.Parent = open
	local ui = script.Parent.Parent:WaitForChild("ui")
	if require(ui:WaitForChild("ToyUi")).on() then
		require(ui:WaitForChild("hud"):WaitForChild("ToyHud")).tile(open, "map")
	else
		UiKit.skinExisting(open, "SekundaerCyan")
		open.Size = UDim2.fromOffset(tileW, tileH)
		UiKit.iconTile(open, "16_Karte", UiKit.navTileIconSize())
		UiTheme.placeByOrientation(open, UDim2.fromOffset(6, 312))
		require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("StudsUi")).swapTileIcon(
			open,
			"sym_menue_04"
		)
	end
	UiTheme.revealAfterFirstTitan(open)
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
