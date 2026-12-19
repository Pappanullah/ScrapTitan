--!strict

-- Grosses Banner fuer die wichtigen Ansagen des Servers (goldene Meldungen):
-- Goldregen, Gold-Krabbe, Blechflitzer. Das alte Meldungsfeld ist im neuen HUD versteckt.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local FeedbackController = require(script.Parent:WaitForChild("FeedbackController"))
local PopupQueue = require(script.Parent:WaitForChild("PopupQueue"))

local AnnounceBanner = {}

-- wichtige Ansagen kommen in Gold (frueher am Stern am Textanfang erkannt)
local function _isGold(c: Color3): boolean
	return c.R >= 0.82 and c.G >= 0.72 and c.G <= 0.9 and c.B <= 0.35
end

-- acht Woerter brauchen 4 Sekunden zum Lesen
local SECONDS = 4
-- Zeilen der Hauptanzeige, die oben in der Mitte stehen koennen
local HUD_PILLS = {
	"TitanShieldPill",
	"WorldEventPill",
	"BossWarnPill",
	"BossCounterBanner",
	"BossRushBanner",
	"EndgameAttackBanner",
	"MagneticSurgeBanner",
}

-- rutscht unter eine sichtbare Zeile, statt sich darueberzulegen
local function _placeBelowPills(label: TextLabel): ()
	local gui = Players.LocalPlayer:FindFirstChild("PlayerGui")
	local main = gui and gui:FindFirstChild("ScrapTitanMainHud")
	local camera = workspace.CurrentCamera
	-- am Handy schmaler, sonst liegt es auf dem Geld-Feld
	local width = math.clamp(math.floor(camera.ViewportSize.X - 460), 207, 330)
	label.Size = UDim2.fromOffset(width, 40)
	label.Position = UDim2.new(0.5, 0, 0, 56)
	if not main then
		return
	end
	local bottom = 0
	for _, name in HUD_PILLS do
		local pill = main:FindFirstChild(name)
		if pill and pill:IsA("GuiObject") and pill.Visible and pill.AbsolutePosition.Y >= 0 then
			bottom = math.max(bottom, pill.AbsolutePosition.Y + pill.AbsoluteSize.Y + 6)
		end
	end
	if bottom > label.AbsolutePosition.Y then
		label.Position = UDim2.new(0.5, 0, 0, 56 + bottom - label.AbsolutePosition.Y)
	end
	-- am kleinen Handy lag die linke Ecke auf dem Knopf "MEHR": dann nach rechts ruecken
	local row = main:FindFirstChild("StartMenuRow")
	local more = row and row:FindFirstChild("StartMoreBtn")
	if more and more:IsA("GuiObject") and more.Visible then
		local free = more.AbsolutePosition.X + more.AbsoluteSize.X + 6
		local shift = free - label.AbsolutePosition.X
		if shift > 0 then
			label.Position = UDim2.new(0.5, shift, 0, label.Position.Y.Offset)
		end
	end
end

function AnnounceBanner.init(): ()
	local gui = Instance.new("ScreenGui")
	gui.Name = "AnnounceBannerGui"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = -1

	local label = Instance.new("TextLabel")
	label.Name = "Banner"
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Position = UDim2.new(0.5, 0, 0, 56)
	label.Size = UDim2.fromOffset(330, 40)
	label.BackgroundColor3 = Color3.fromRGB(24, 31, 61)
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Text = ""
	label.Visible = false
	label.Parent = gui
	Instance.new("UICorner", label).CornerRadius = UDim.new(0, 12)

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 10)
	padding.PaddingTop = UDim.new(0, 8)
	padding.PaddingBottom = UDim.new(0, 8)
	padding.Parent = label

	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 20
	limit.Parent = label

	local outline = Instance.new("UIStroke")
	outline.Thickness = 3
	outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	outline.Parent = label

	local scale = Instance.new("UIScale")
	scale.Parent = label

	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local shown = 0
	Remotes.get("ActionFeed").OnClientEvent:Connect(function(payload: Remotes.ActionFeedPayload)
		if type(payload) ~= "table" or type(payload.text) ~= "string" then
			return
		end
		local color = if typeof(payload.color) == "Color3"
			then payload.color
			else Color3.fromRGB(255, 215, 70)
		local function show(text: string, seconds: number): ()
			shown += 1
			local token = shown
			label.Text = text
			label.TextColor3 = color
			outline.Color = color
			label.Visible = true
			scale.Scale = 1
			_placeBelowPills(label)
			scale.Scale = 0.6
			TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1 })
				:Play()
			task.delay(seconds, function()
				if token == shown then
					label.Visible = false
				end
			end)
		end

		local text = payload.text
		if string.find(text, "TITAN:", 1, true) then
			-- Angriffswarnung in zwei Woertern, nur fuer Spieler nahe am Titan; wartet nie
			local character = Players.LocalPlayer.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if not root or not root:IsA("BasePart") or root.Position.Magnitude > 58 then
				return
			end
			local jump = string.find(text, "Spring", 1, true)
				or string.find(text, "SPRING", 1, true)
				or string.find(text, "SLAM", 1, true)
			-- zeigt die Hauptanzeige schon eine Warnung mit Balken, bleibt diese hier weg
			task.delay(0.15, function()
				local hud = Players.LocalPlayer:FindFirstChild("PlayerGui")
				local main = hud and hud:FindFirstChild("ScrapTitanMainHud")
				local pill = main and main:FindFirstChild("BossWarnPill")
				if pill and pill:IsA("GuiObject") and pill.Visible then
					return
				end
				show(if jump then "SPRING!" else "LAUF WEG!", 1.8)
			end)
		elseif _isGold(color) then
			PopupQueue.push(SECONDS, function()
				if text == "OFEN-AUSBRUCH!" then
					FeedbackController.playSfx("TITAN_IMPACT")
				end
				show(text, SECONDS)
			end)
		end
	end)
end

return AnnounceBanner
