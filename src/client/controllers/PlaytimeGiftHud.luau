--!strict

-- Kleine Anzeige oben rechts: "naechstes Geschenk in 4:32". Immer ein nahes Ziel.

local Players = game:GetService("Players")

local StudsUiKit =
	require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("hud"):WaitForChild("StudsUiKit"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

local PlaytimeGiftHud = {}

local function _build(): (ScreenGui, TextLabel)
	local gui = Instance.new("ScreenGui")
	gui.Name = "PlaytimeGiftGui"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = -1

	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(1, 0)
	label.Position = UDim2.new(1, -72, 0, 16)
	label.Size = UDim2.fromOffset(168, 36)
	label.BackgroundColor3 = StudsUiKit.PALETTE.BG_PANEL
	label.Font = Enum.Font.FredokaOne
	label.TextSize = 15
	label.TextColor3 = StudsUiKit.PALETTE.ACCENT_GOLD
	label.TextStrokeColor3 = StudsUiKit.PALETTE.OUTLINE
	label.TextStrokeTransparency = 0
	label.Text = ""
	label.Visible = false
	label.Parent = gui
	Instance.new("UICorner", label).CornerRadius = UDim.new(0, 12)

	local outline = Instance.new("UIStroke")
	outline.Thickness = 3
	outline.Color = StudsUiKit.PALETTE.OUTLINE
	outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	outline.Parent = label

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 28)
	padding.Parent = label
	StudsUiKit.createIcon(
		label,
		"icon_playtime",
		UDim2.fromOffset(24, 24),
		UDim2.new(0, -22, 0.5, -12),
		4
	)

	-- waechst wie das uebrige HUD und bleibt links neben dem Zahnrad
	local scale = Instance.new("UIScale")
	scale.Parent = label
	local function resize(): ()
		local camera = workspace.CurrentCamera
		local grow = math.clamp((if camera then camera.ViewportSize.Y else 720) / 720, 1, 1.5)
		scale.Scale = grow
		label.Position = UDim2.new(1, -72, 0, math.round(16 + (grow - 1) * 20))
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
