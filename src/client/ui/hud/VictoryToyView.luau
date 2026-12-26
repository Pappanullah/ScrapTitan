--!strict

-- Spielzeug-Stil: Einblendung, wenn der Titan faellt (oder entkommt). Nur Anzeige, kein Klick,
-- verschwindet von selbst. Betrag und Anteil kommen aus dem Text des Servers.

local TweenService = game:GetService("TweenService")

local ui = script.Parent.Parent
local ToyUi = require(ui:WaitForChild("ToyUi"))
local UiTheme = require(ui:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local FeedbackController =
	require(ui.Parent:WaitForChild("controllers"):WaitForChild("FeedbackController"))

local VictoryToyView = {}

local MAX_CONFETTI = 24
local SECONDS = 3.6

local current: Frame? = nil

local function _frame(parent: Instance, position: UDim2, size: UDim2, z: number): Frame
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Position = position
	frame.Size = size
	frame.ZIndex = z
	frame.Parent = parent
	return frame
end

-- Strahlen hinter dem Pokal, drehen sich langsam
local function _rays(parent: Frame, center: UDim2, length: number): ()
	local wheel = _frame(parent, center, UDim2.fromOffset(0, 0), 30)
	for i = 0, 5 do
		local ray = _frame(wheel, UDim2.new(), UDim2.fromOffset(length, 14), 30)
		ray.AnchorPoint = Vector2.new(0.5, 0.5)
		ray.Rotation = i * 30
		ray.BackgroundColor3 = ToyUi.WHITE
		ray.BackgroundTransparency = 0.35
		ray.BorderSizePixel = 0
		local fade = Instance.new("UIGradient")
		fade.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(1, 1),
		})
		fade.Parent = ray
	end
	if ToyUi.motion() then
		TweenService
			:Create(wheel, TweenInfo.new(SECONDS + 1, Enum.EasingStyle.Linear), { Rotation = 90 })
			:Play()
	end
end

local function _confetti(parent: Frame, width: number, height: number): ()
	if not ToyUi.motion() then
		return
	end
	local tones = { "gold", "green", "cyan", "red", "violet" }
	local random = Random.new()
	for i = 1, MAX_CONFETTI do
		local x = random:NextNumber(0, width)
		local bit = _frame(parent, UDim2.fromOffset(x, -30), UDim2.fromOffset(12, 8), 44)
		bit.BackgroundTransparency = 0
		bit.BackgroundColor3 = (ToyUi.TONES :: any)[tones[1 + i % #tones]].mid
		bit.BorderSizePixel = 0
		local tween = TweenService:Create(
			bit,
			TweenInfo.new(
				random:NextNumber(0.9, 1.6),
				Enum.EasingStyle.Quad,
				Enum.EasingDirection.In,
				0,
				false,
				random:NextNumber(0, 0.5)
			),
			{
				Position = UDim2.fromOffset(x + random:NextNumber(-50, 50), height + 90),
				Rotation = random:NextNumber(-360, 360),
				BackgroundTransparency = 0.6,
			}
		)
		tween.Completed:Once(function()
			bit:Destroy()
		end)
		tween:Play()
	end
end

local function _countUp(label: TextLabel, amount: number): ()
	local function write(value: number): ()
		label.Text = "+$" .. WindowKit.money(value)
	end
	if not ToyUi.motion() then
		write(amount)
		return
	end
	write(0)
	task.spawn(function()
		task.wait(0.3)
		for i = 1, 20 do
			if not label.Parent then
				return
			end
			write(math.floor(amount * i / 20))
			task.wait(0.035)
		end
		ToyUi.pop(label, 1.25)
	end)
end

-- false: Spielzeug-Stil ist aus, der Aufrufer zeigt die alte Tafel
function VictoryToyView.show(screenGui: ScreenGui, title: string, subtitle: string): boolean
	if not ToyUi.on() then
		return false
	end
	if current then
		current:Destroy()
	end

	local escaped = string.find(title, "WEG", 1, true) ~= nil
	local share = string.match(subtitle, "(%d+)%%")
	local cash = tonumber(string.match(subtitle, "%+%$(%d+)")) or 0

	local paid = cash > 0
	local width = UiTheme.phoneSize(440, 320)
	-- ohne Belohnung flacher, sonst bleibt die halbe Karte leer
	local height = if paid then UiTheme.phoneSize(164, 112) else UiTheme.phoneSize(108, 76)
	local side = UiTheme.phoneSize(112, 72)

	-- unter der Figur, damit man den Titan fallen sieht; am Handy zwischen Knopfreihe und Ausbau-Leiste
	local spot = UDim2.new(0.5, 0, UiTheme.phoneSize(0.65, 0), UiTheme.phoneSize(0, 212))
	local holder = _frame(screenGui, spot, UDim2.fromOffset(width, height), 27)
	holder.Name = "ToyVictory"
	holder.AnchorPoint = Vector2.new(0.5, 0)
	current = holder

	local card = _frame(holder, UDim2.new(), UDim2.fromScale(1, 1), 29)
	ToyUi.plate(card, if escaped then "blue" else "gold", {
		radius = 22,
		height = 120,
		outline = 4,
		gloss = false,
		lip = 8,
	})

	local center = UDim2.fromOffset(side // 2 - 8, height // 2 - 4)
	if not escaped then
		-- in der Karte: ueber dem Gold, aber unter der Schrift
		_rays(card, center, side + 40)
	end
	local art = _frame(holder, center, UDim2.fromOffset(side, side), 38)
	art.AnchorPoint = Vector2.new(0.5, 0.5)
	art.Rotation = -6
	ToyUi.icon(art, if escaped then "krake" else "pokal", side)

	local left = side - 2
	local textWidth = width - left - 12
	local headline = ToyUi.label(card, UiTheme.phoneSize(32, 24))
	headline.Position = UDim2.fromOffset(left, UiTheme.phoneSize(10, 6))
	headline.Size = UDim2.fromOffset(textWidth, UiTheme.phoneSize(40, 30))
	ToyUi.fit(headline, UiTheme.phoneSize(32, 24))
	headline.Text = title

	local line = ToyUi.label(card, 19)
	line.Position = UDim2.fromOffset(left, UiTheme.phoneSize(52, 36))
	line.Size = UDim2.fromOffset(textWidth, UiTheme.phoneSize(26, 20))
	ToyUi.fit(line, 19)
	line.Text = if share then string.format("Dein Anteil: %d%%", tonumber(share) or 0) else subtitle

	if paid then
		local plaque = _frame(
			card,
			UDim2.fromOffset(left + 6, UiTheme.phoneSize(86, 59)),
			UDim2.fromOffset(textWidth - 12, UiTheme.phoneSize(58, 42)),
			31
		)
		ToyUi.plate(plaque, "night", { height = UiTheme.phoneSize(58, 42), radius = 16 })
		local amount = ToyUi.label(plaque, UiTheme.phoneSize(40, 30), ToyUi.GOLD_TEXT)
		_countUp(amount, cash)
	end

	FeedbackController.playSfx(if escaped then "UI_DENY" else "MYTHIC_DROP")
	ToyUi.pop(holder, 0.4)
	if not escaped then
		_confetti(holder, width, height)
		ToyUi.burst(art)
	end

	task.delay(SECONDS, function()
		if current ~= holder or not holder.Parent then
			return
		end
		if ToyUi.motion() then
			local scale = holder:FindFirstChild("ToyPop") :: UIScale?
			if scale then
				TweenService:Create(
					scale,
					TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In),
					{ Scale = 0.2 }
				):Play()
				task.wait(0.2)
			end
		end
		if current == holder then
			current = nil
		end
		holder:Destroy()
	end)
	return true
end

return VictoryToyView
