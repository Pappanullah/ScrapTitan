--!strict
-- Starterpaket: ein kleiner Knopf erscheint, wenn der Server das Angebot schickt. Das Fenster
-- oeffnet sich erst auf Antippen, damit es mitten im Schneiden nichts verdeckt.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Monetization = require(Shared:WaitForChild("config"):WaitForChild("Monetization"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local ui = script.Parent.Parent
local UiTheme = require(ui:WaitForChild("UiTheme"))
local ShopIcons = require(script.Parent:WaitForChild("ShopIcons"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local StudsUi = require(ui:WaitForChild("StudsUi"))

local StarterPackWindow = {}

-- Gibt den "Fenster oeffnen"-Aufruf zurueck, der auch dieses Fenster schliesst: sonst bliebe es
-- bei Taste B oder an einer Station unter dem neuen Fenster liegen.
function StarterPackWindow.init(
	screenGui: ScreenGui,
	openWindow: (string) -> ()
): (name: string) -> ()
	local product = Monetization.DEV_PRODUCTS.StarterPack
	local player = Players.LocalPlayer

	local shell = UiTheme.createModalShell(
		screenGui,
		"STARTERPAKET",
		UiTheme.COLORS.ACCENT_GOLD,
		UDim2.fromOffset(440, 340)
	)
	-- Studs-Stil (Welle 8): Rahmen, X-Knopf und Reiter aus den eigenen Bildern; fehlt ein Bild, bleibt der alte Look
	local studsWindow = StudsUi.skinWindow(
		shell.root,
		shell.header,
		shell.title,
		shell.closeBtn,
		shell.body,
		UiTheme.COLORS.INK,
		UiTheme.phoneSize(30, 10)
	)
	local body = shell.body

	local picture = WindowKit.box(body, UiTheme.COLORS.BG_CARD)
	picture.Position = UDim2.new(0.5, -70, 0, 4)
	picture.Size = UDim2.fromOffset(140, 92)
	WindowKit.outline(picture)
	ShopIcons.draw(picture, "Tyc_Passive", 14)

	local amount =
		WindowKit.label(body, "+$" .. tostring(Monetization.STARTER_PACK_CASH), 46, 100, 52)
	amount.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
	amount.TextStrokeTransparency = 0
	WindowKit.label(body, "Sofort auf dein Konto. Nur einmal!", 19, 152, 26)

	local buy = WindowKit.button(body, "", UiTheme.COLORS.ACCENT_SUCCESS)
	buy.Position = UDim2.new(0, 20, 1, -66)
	buy.Size = UDim2.new(1, -40, 0, 60)
	buy.TextSize = 28
	if studsWindow and product.id > 0 then
		StudsUi.skinTextButton(buy, UiTheme.COLORS.INK, 60)
	end
	if product.id > 0 then
		buy.Text = tostring(product.priceRobux) .. " Robux"
		-- der echte Preis kann je nach Land anders sein als der in der Konfiguration
		task.spawn(function()
			local ok, info = pcall(function()
				return MarketplaceService:GetProductInfoAsync(product.id, Enum.InfoType.Product)
			end)
			if ok and type(info) == "table" and type(info.PriceInRobux) == "number" then
				buy.Text = tostring(info.PriceInRobux) .. " Robux"
			end
		end)
		buy.Activated:Connect(function()
			MarketplaceService:PromptProductPurchase(player, product.id)
		end)
	else
		-- nur in Studio sichtbar: ohne Artikel-Nummer gibt es nichts zu kaufen
		buy.Text = "Bald da"
		buy.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
	end

	local chip = WindowKit.button(screenGui, "Starterpaket", UiTheme.COLORS.ACCENT_GOLD)
	chip.Name = "StarterPackChip"
	chip.ZIndex = 5
	chip.Size = UDim2.fromOffset(180, 48)
	chip.Position = if UserInputService.PreferredInput == Enum.PreferredInput.Touch
		then UDim2.fromOffset(10, 200)
		else UDim2.new(0, 10, 1, -122)
	chip.Visible = false

	chip.Activated:Connect(function()
		openWindow("None") -- schliesst alle anderen Fenster
		shell.setVisible(true)
	end)

	Remotes.get("StarterPackOffer").OnClientEvent:Connect(function()
		if chip.Visible then
			return
		end
		chip.Visible = true
		local scale = Instance.new("UIScale")
		scale.Scale = 0.2
		scale.Parent = chip
		TweenService:Create(scale, TweenInfo.new(0.4, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	end)

	MarketplaceService.PromptProductPurchaseFinished:Connect(
		function(userId: number, productId: number, bought: boolean)
			if bought and userId == player.UserId and productId == product.id then
				chip.Visible = false
				shell.setVisible(false)
			end
		end
	)

	return function(name: string): ()
		if shell.isVisible() then
			shell.setVisible(false)
		end
		openWindow(name)
	end
end

return StarterPackWindow
