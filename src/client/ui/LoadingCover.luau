--!strict
-- Ladebildschirm: Szenenbild, Titel-Schriftzug, Balken und ein Tipp.
-- Deckt den Start ab, bis der Client bereit ist (mindestens MIN_SECONDS, hoechstens MAX_SECONDS).
-- Fehlt das Bild, bleibt ein einfarbiger Hintergrund; der Rest funktioniert trotzdem.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local UiKit = require(script.Parent:WaitForChild("UiKit"))
local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local LoadingCover = {}

local MIN_SECONDS = 2.2
local MAX_SECONDS = 12

local TIPS: { string } = {
	"Schneide Teile vom Titan ab und verkaufe sie am Hafen.",
	"Im Shop machst Du den Cutter stärker und den Rucksack größer.",
	"Goldschrauben sind selten. Suche sie an hohen Titanen.",
	"Die Karte zeigt jede Insel und wohin es als Nächstes geht.",
	"Hol Dir jeden Tag das Geschenk. Sieben Tage am Stück geben einen Titan-Kern.",
	"Ein voller Rucksack heißt: ab zum Hafen und verkaufen.",
	"Aufgaben geben Geld. Schau regelmäßig ins Aufgaben-Fenster.",
	"Mit dem Magnet kommen Teile von allein zu Dir.",
	"Bosse lassen seltene Beute fallen. Bring Freunde mit.",
	"Im Stil-Fenster machst Du Dein Dock bunt.",
	"Talent-Punkte verteilst Du im Talente-Fenster.",
	"Im Buch siehst Du, welche Teile Du schon gefunden hast.",
}

local _gui: ScreenGui? = nil

function LoadingCover.show(): ()
	if _gui then
		return
	end
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui") :: PlayerGui
	local startedAt = os.clock()

	local gui = Instance.new("ScreenGui")
	gui.Name = "LoadingCover"
	gui.DisplayOrder = 1000
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui
	_gui = gui

	local back = Instance.new("Frame")
	back.Name = "Back"
	back.Size = UDim2.fromScale(1, 1)
	back.BackgroundColor3 = UiTheme.COLORS.BG_VOID
	back.BorderSizePixel = 0
	back.Parent = gui

	local pic = UiKit.image("Hintergrund_Ladebildschirm" .. tostring(math.random(1, 3)))
	local scene = Instance.new("ImageLabel")
	scene.Name = "Scene"
	scene.Size = UDim2.fromScale(1, 1)
	scene.BackgroundTransparency = 1
	scene.ScaleType = Enum.ScaleType.Crop
	scene.Image = pic or ""
	scene.ZIndex = 2
	scene.Parent = back
	if pic then
		-- erst weich einblenden, wenn das Bild da ist (sonst springt es mitten im Balken auf)
		scene.ImageTransparency = 1
		task.spawn(function()
			pcall(function()
				game:GetService("ContentProvider"):PreloadAsync({ scene })
			end)
			if scene.Parent then
				TweenService:Create(scene, TweenInfo.new(0.4), { ImageTransparency = 0 }):Play()
			end
		end)
	end

	local logoId = UiKit.image("Logo_Titel-Schriftzug")
	if logoId then
		local logo = Instance.new("ImageLabel")
		logo.Name = "Logo"
		logo.AnchorPoint = Vector2.new(0.5, 0)
		logo.Position = UDim2.fromScale(0.5, 0.08)
		logo.Size = UDim2.fromScale(0.5, 0.2)
		logo.BackgroundTransparency = 1
		logo.ScaleType = Enum.ScaleType.Fit
		logo.Image = logoId
		logo.ZIndex = 3
		logo.Parent = back
	else
		local title = Instance.new("TextLabel")
		title.Name = "Logo"
		title.AnchorPoint = Vector2.new(0.5, 0)
		title.Position = UDim2.fromScale(0.5, 0.1)
		title.Size = UDim2.fromScale(0.6, 0.14)
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.FredokaOne
		title.TextScaled = true
		title.Text = "SCRAP TITAN"
		title.TextColor3 = UiTheme.COLORS.ACCENT_AMBER
		title.ZIndex = 3
		title.Parent = back
	end

	local tip = Instance.new("TextLabel")
	tip.Name = "Tip"
	tip.AnchorPoint = Vector2.new(0.5, 1)
	tip.Position = UDim2.new(0.5, 0, 1, -62)
	tip.Size = UDim2.new(0.7, 0, 0, 32)
	tip.BackgroundColor3 = UiTheme.COLORS.BG_VOID
	tip.BackgroundTransparency = 0.4
	Instance.new("UICorner", tip).CornerRadius = UDim.new(0, 10)
	tip.Font = Enum.Font.FredokaOne
	tip.TextSize = 20
	tip.TextWrapped = true
	tip.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	tip.TextStrokeTransparency = 0.2
	tip.Text = TIPS[math.random(1, #TIPS)]
	tip.ZIndex = 4
	tip.Parent = back
	-- gemaltes Hinweis-Symbol links im Tipp-Feld (Referenzbild); der Text rueckt daneben
	if UiKit.image("Icon_16_Info") then
		local tipPad = Instance.new("UIPadding")
		tipPad.PaddingLeft = UDim.new(0, 40)
		tipPad.PaddingRight = UDim.new(0, 10)
		tipPad.Parent = tip
		local bulb = UiKit.icon(tip, "16_Info", "Gear", 28)
		bulb.Name = "TipIcon"
		bulb.AnchorPoint = Vector2.new(0, 0.5)
		bulb.Position = UDim2.new(0, 6, 0.5, 0)
		bulb.ZIndex = 5
	end

	local loadingText = Instance.new("TextLabel")
	loadingText.Name = "LoadingText"
	loadingText.AnchorPoint = Vector2.new(0.5, 1)
	loadingText.Position = UDim2.new(0.5, 0, 1, -100)
	loadingText.Size = UDim2.fromOffset(200, 24)
	loadingText.BackgroundTransparency = 1
	loadingText.Font = Enum.Font.FredokaOne
	loadingText.TextSize = 20
	loadingText.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	loadingText.TextStrokeColor3 = UiTheme.COLORS.OUTLINE
	loadingText.TextStrokeTransparency = 0
	loadingText.Text = "Lädt"
	loadingText.ZIndex = 5
	loadingText.Parent = back
	-- laufende Punkte zeigen: es haengt nichts
	task.spawn(function()
		local dots = 0
		while _gui == gui and gui.Parent do
			loadingText.Text = "Lädt" .. string.rep(".", dots)
			dots = (dots + 1) % 4
			task.wait(0.4)
		end
	end)

	local rail = Instance.new("Frame")
	rail.Name = "Rail"
	rail.AnchorPoint = Vector2.new(0.5, 1)
	rail.Position = UDim2.new(0.5, 0, 1, -30)
	rail.Size = UDim2.new(0.5, 0, 0, 16)
	rail.BackgroundColor3 = UiTheme.COLORS.BG_VOID
	rail.BackgroundTransparency = 0.2
	rail.BorderSizePixel = 0
	rail.ZIndex = 4
	rail.Parent = back
	Instance.new("UICorner", rail).CornerRadius = UDim.new(1, 0)
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = UiTheme.COLORS.ACCENT_AMBER
	fill.BorderSizePixel = 0
	fill.ZIndex = 5
	fill.Parent = rail
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	-- Balken laeuft in MIN_SECONDS auf 90 Prozent, den Rest gibt finish()
	TweenService:Create(
		fill,
		TweenInfo.new(MIN_SECONDS, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = UDim2.fromScale(0.9, 1) }
	):Play()

	-- nach den ersten 90 Prozent kriecht der Balken weiter, damit er nie wie eingefroren wirkt
	task.delay(MIN_SECONDS, function()
		local begun = os.clock()
		while _gui == gui and gui.Parent do
			local share = math.clamp((os.clock() - begun) / 20, 0, 1)
			fill.Size = UDim2.fromScale(0.9 + 0.08 * share, 1)
			task.wait(0.1)
		end
	end)

	task.delay(MAX_SECONDS, function()
		LoadingCover.finish(startedAt)
	end)
	gui:SetAttribute("StartedAt", startedAt)
end

-- schliesst den Ladebildschirm, nicht frueher als MIN_SECONDS nach dem Start
function LoadingCover.finish(_unused: number?): ()
	local gui = _gui
	if not gui then
		return
	end
	_gui = nil
	local startedAtAttr = gui:GetAttribute("StartedAt")
	local startedAt = if type(startedAtAttr) == "number" then startedAtAttr else os.clock()
	local wait = math.max(0, MIN_SECONDS - (os.clock() - startedAt))
	task.delay(wait, function()
		local fill = gui:FindFirstChild("Fill", true)
		if fill and fill:IsA("Frame") then
			fill.Size = UDim2.fromScale(1, 1)
		end
		local back = gui:FindFirstChild("Back")
		if back and back:IsA("GuiObject") then
			TweenService:Create(back, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
			for _, part in back:GetDescendants() do
				if part:IsA("ImageLabel") then
					TweenService:Create(part, TweenInfo.new(0.5), { ImageTransparency = 1 }):Play()
				elseif part:IsA("TextLabel") then
					TweenService:Create(
						part,
						TweenInfo.new(0.5),
						{ TextTransparency = 1, TextStrokeTransparency = 1 }
					):Play()
				end
				if part:IsA("GuiObject") and part.BackgroundTransparency < 1 then
					TweenService:Create(part, TweenInfo.new(0.5), { BackgroundTransparency = 1 })
						:Play()
				end
			end
		end
		task.delay(0.6, function()
			gui:Destroy()
		end)
	end)
end

return LoadingCover
