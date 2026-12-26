--!strict

-- O76 P6: vier Drohnen als Karten. Kosten entsprechen DroneFusionService.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local ui = script.Parent.Parent
local UiTheme = require(ui:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local ShopIcons = require(script.Parent:WaitForChild("ShopIcons"))
local StudsUi = require(ui:WaitForChild("StudsUi"))

local DroneWindow = {}

local DRONES = {
	{
		name = "Sammler",
		icon = "MagnetRadius",
		effect = "Größerer Magnet",
		cost = 0,
		color = UiTheme.COLORS.ACCENT_CYAN,
	},
	{
		name = "Laser",
		icon = "Scav_CutSpeed",
		effect = "Du schneidest schneller",
		cost = 750,
		color = UiTheme.COLORS.ACCENT_AMBER,
	},
	{
		name = "Glück",
		icon = "Scav_MutationLuck",
		effect = "Mehr seltene Teile",
		cost = 3500,
		color = UiTheme.COLORS.ACCENT_MAGENTA,
	},
	{
		name = "Gold",
		icon = "GoldScrew",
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
		UDim2.fromOffset(700, 320)
	)
	-- Studs-Stil (Welle 8/9): Rahmen, X-Knopf und Karten; fehlt ein Bild, bleibt der alte Look
	local studsWindow = StudsUi.skinWindow(
		shell.root,
		shell.header,
		shell.title,
		shell.closeBtn,
		shell.body,
		UiTheme.COLORS.INK,
		UiTheme.phoneSize(40, 12)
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
		local cardSkin = if studsWindow then StudsUi.skin(card, "karte_01", 230) else nil

		local head = WindowKit.box(card, drone.color)
		head.Position = UDim2.fromOffset(8, 8)
		head.Size = UDim2.new(1, -16, 0, 96)
		ShopIcons.draw(head, drone.icon, 6)
		WindowKit.label(head, drone.name, 24, 62, 30).TextStrokeTransparency = 0.2
		local effect = WindowKit.label(card, drone.effect, 18, 106, 52)
		effect.TextYAlignment = Enum.TextYAlignment.Top

		local button, setPrice = WindowKit.priceButton(card)
		button.Name = "Buy"
		button.Position = UDim2.new(0, 8, 1, -68)
		button.Size = UDim2.new(1, -16, 0, 60)
		-- Zustand als Marke mit Farbe statt nacktem Text: aktiv gruen, erledigt dunkel, spaeter mit Schloss
		local pill = WindowKit.box(card, UiTheme.COLORS.BG_ELEVATED)
		pill.Name = "StatePill"
		pill.Position = button.Position
		pill.Size = button.Size
		local state = WindowKit.label(pill, "", 22, 0, 60)
		state.Name = "StateText"
		local lock = WindowKit.lockIcon(pill, 28)
		lock.Position = UDim2.fromOffset(10, 16)
		lock.Visible = false

		button.Activated:Connect(function()
			local tier = math.max(1, (player:GetAttribute("DroneFusionTier") :: number?) or 1)
			if index == tier + 1 then
				Remotes.get("RequestDroneFusion"):FireServer()
			end
		end)
		if cardSkin then
			StudsUi.inset(card, 12)
		end
		cards[index] = {
			button = button,
			state = state,
			pill = pill,
			lock = lock,
			fullSize = state.Size,
			effect = effect,
			setPrice = setPrice,
		}
	end

	local function render(): ()
		local tier = math.max(1, (player:GetAttribute("DroneFusionTier") :: number?) or 1)
		for index, card in ipairs(cards) do
			local next = index == tier + 1
			card.button.Visible = next
			card.pill.Visible = not next
			local later = index > tier + 1
			card.lock.Visible = later
			-- Text rutscht rechts neben das Schloss, damit es kein Wort verdeckt
			card.state.Position = if later then UDim2.fromOffset(40, 0) else UDim2.fromOffset(4, 0)
			card.state.TextSize = if later then 18 else 22
			card.state.Size = if later
				then UDim2.new(1, -44, card.fullSize.Y.Scale, card.fullSize.Y.Offset)
				else card.fullSize
			card.effect.TextColor3 = if later
				then UiTheme.COLORS.TEXT_DIM
				else UiTheme.COLORS.TEXT_MAIN
			if index == tier then
				card.pill.BackgroundColor3 = UiTheme.COLORS.ACCENT_SUCCESS
				card.state.TextColor3 = UiTheme.COLORS.BG_VOID
			else
				card.pill.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
				card.state.TextColor3 = if later
					then UiTheme.COLORS.TEXT_DIM
					else UiTheme.COLORS.TEXT_MAIN
			end
			if next then
				card.setPrice(cash, DRONES[index].cost)
			else
				card.state.Text = if index == tier
					then "AKTIV"
					elseif index < tier then "ERLEDIGT"
					else "nach " .. DRONES[index - 1].name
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
