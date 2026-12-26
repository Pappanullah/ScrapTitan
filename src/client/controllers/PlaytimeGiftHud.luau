--!strict

-- Kleine Anzeige oben rechts: "naechstes Geschenk in 4:32". Immer ein nahes Ziel.

local Players = game:GetService("Players")

local ShopIcons =
	require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("hud"):WaitForChild("ShopIcons"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

local StudsUi = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("StudsUi"))

local ToyUi = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("ToyUi"))
local ToyHud =
	require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("hud"):WaitForChild("ToyHud"))

local PlaytimeGiftHud = {}

local function _build(): (ScreenGui, TextLabel)
	local gui = Instance.new("ScreenGui")
	gui.Name = "PlaytimeGiftGui"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = -1

	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(1, 0)
	label.Position = UDim2.new(1, -12, 0, 6)
	local studs = not ToyUi.on() and StudsUi.has("hud_pill_zeit")
	label.Size = if studs then UDim2.fromOffset(180, 44) else UDim2.fromOffset(164, 30)
	label.BackgroundColor3 = Color3.fromRGB(24, 31, 61)
	label.Font = Enum.Font.FredokaOne
	label.TextSize = 15
	label.TextColor3 = Color3.fromRGB(255, 215, 70)
	label.Text = ""
	label.Visible = false
	label.Parent = gui
	Instance.new("UICorner", label).CornerRadius = UDim.new(0, 10)

	local outline = Instance.new("UIStroke")
	outline.Thickness = 2
	outline.Color = Color3.fromRGB(16, 22, 46)
	outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	outline.Parent = label

	if studs then
		label.TextSize = 16
	end

	-- gezeichnetes Geschenk statt eines Schriftzeichens
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, if studs then 34 else 26)
	padding.Parent = label
	local holder = Instance.new("Frame")
	holder.AnchorPoint = Vector2.new(0, 0.5)
	holder.Position = UDim2.new(0, -23, 0.5, 0)
	holder.Size = UDim2.fromOffset(60, 56)
	holder.BackgroundTransparency = 1
	Instance.new("UIScale", holder).Scale = 0.45
	holder.Parent = label
	ShopIcons.draw(holder, "Daily", 0)
	if ToyUi.on() then
		holder:Destroy()
		ToyHud.bonus(label)
	end

	-- waechst wie das uebrige HUD und bleibt unter dem Zahnrad
	local scale = Instance.new("UIScale")
	scale.Parent = label
	if studs then
		StudsUi.skinBehind(label, "hud_pill_zeit", 44)
	end
	local function resize(): ()
		local camera = workspace.CurrentCamera
		local grow = math.clamp((if camera then camera.ViewportSize.Y else 720) / 720, 1, 1.5)
		scale.Scale = grow
		label.Position = UDim2.new(1, -12, 0, math.round(6 + (grow - 1) * 64))
	end
	resize()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
	end

	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return gui, label
end

function PlaytimeGiftHud.init(): ()
	local player = Players.LocalPlayer
	local _, label = _build()
	local left = -1
	local readAt = os.clock()

	player:GetAttributeChangedSignal("GiftSecondsLeft"):Connect(function()
		local value = player:GetAttribute("GiftSecondsLeft")
		left = if type(value) == "number" then value else -1
		readAt = os.clock()
	end)

	task.spawn(function()
		while true do
			SafeLoop.step("PlaytimeGiftHud", function()
				task.wait(0.5)
				label.Visible = left >= 0
				if left >= 0 then
					local running = player:GetAttribute("GiftRunning") == true
					-- zwischen den Server-Werten (alle 5 s) selbst weiterzaehlen
					local elapsed = if running then math.min(5, os.clock() - readAt) else 0
					local seconds = math.max(0, math.ceil(left - elapsed))
					label.Text = if running or seconds == 0
						then string.format("Bonus %d:%02d", seconds // 60, seconds % 60)
						else "Bonus: lauf los!"
				end
			end)
		end
	end)
end

return PlaytimeGiftHud
