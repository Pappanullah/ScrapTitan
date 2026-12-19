--!strict

-- O76 P6: vier Drohnen als Karten. Kosten entsprechen DroneFusionService.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local ui = script.Parent.Parent
local UiTheme = require(ui:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local StudsUiKit = require(script.Parent:WaitForChild("StudsUiKit"))

local DroneWindow = {}

local DRONES = {
	{
		name = "Sammler",
		icon = "icon_magnet",
		effect = "Größerer Magnet",
		cost = 0,
		color = UiTheme.COLORS.ACCENT_CYAN,
	},
	{
		name = "Laser",
		icon = "icon_cutter_t2",
		effect = "Du schneidest schneller",
		cost = 750,
		color = UiTheme.COLORS.ACCENT_AMBER,
	},
	{
		name = "Glück",
		icon = "icon_boost_luck",
		effect = "Mehr seltene Teile",
		cost = 3500,
		color = UiTheme.COLORS.ACCENT_MAGENTA,
	},
	{
		name = "Gold",
		icon = "icon_vip_crown",
		effect = "Am schnellsten, viel Glück",
		cost = 12000,
		color = UiTheme.COLORS.ACCENT_GOLD,
	},
}

function DroneWindow.create(parent: Instance)
	local shell = UiTheme.createModalShell(
		parent,
		"DROHNEN",
		UiTheme.COLORS.ACCENT_CYAN,
		UDim2.fromOffset(700, 350)
	)
	local player = Players.LocalPlayer
	local cash = 0

	local cards = {}
	for index, drone in ipairs(DRONES) do
		local card = WindowKit.box(shell.body, UiTheme.COLORS.BG_CARD)
		card.Name = "Card_Drone" .. tostring(index)
		card.Position = UDim2.new((index - 1) * 0.25, 4, 0, 4)
		card.Size = UDim2.new(0.25, -8, 1, -8)
		WindowKit.outline(card)

		local head = WindowKit.box(card, drone.color)
		head.Position = UDim2.fromOffset(8, 8)
		head.Size = UDim2.new(1, -16, 0, 108)
		head.ClipsDescendants = true
		WindowKit.outline(head)
		StudsUiKit.createSunburst(head, drone.color:Lerp(Color3.new(1, 1, 1), 0.35), 0.25, 34)
		StudsUiKit.createIcon(
			head,
			drone.icon,
			UDim2.fromOffset(66, 66),
			UDim2.new(0.5, -33, 0, 6),
			36
		)
		local nameLbl = WindowKit.label(head, drone.name, 22, 74, 28)
		nameLbl.TextStrokeTransparency = 0.1
		nameLbl.ZIndex = 37
		WindowKit.label(card, drone.effect, 17, 124, 62)

		local button, setPrice = WindowKit.priceButton(card)
		button.Name = "Buy"
		button.Position = UDim2.new(0, 8, 1, -68)
		button.Size = UDim2.new(1, -16, 0, 60)
		StudsUiKit.attachMotion(button)
		local state = WindowKit.label(card, "", 22, 0, 0)
		state.Position = button.Position
		state.Size = button.Size

		button.Activated:Connect(function()
			local tier = math.max(1, (player:GetAttribute("DroneFusionTier") :: number?) or 1)
			if index == tier + 1 then
				Remotes.get("RequestDroneFusion"):FireServer()
			end
		end)
		cards[index] = { button = button, state = state, setPrice = setPrice }
	end

	local function render(): ()
		local tier = math.max(1, (player:GetAttribute("DroneFusionTier") :: number?) or 1)
		for index, card in ipairs(cards) do
			local next = index == tier + 1
			card.button.Visible = next
			card.state.Visible = not next
			if next then
				card.setPrice(cash, DRONES[index].cost)
			else
				card.state.Text = if index == tier
					then "✓ AKTIV"
					elseif index < tier then "✓ ERLEDIGT"
					else "■ später"
			end
		end
	end

	player:GetAttributeChangedSignal("DroneFusionTier"):Connect(render)
	Remotes.get("StateSync").OnClientEvent:Connect(function(payload: Remotes.PlayerStatePayload)
		cash = payload.cash
		if shell.isVisible() then
			render()
		end
	end)

	return {
		shell = shell,
		open = function(): ()
			render()
			shell.setVisible(true)
		end,
	}
end

return DroneWindow
