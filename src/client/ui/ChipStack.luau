--!strict

-- Overhaul 73: ChipStack. Ordnet die linken HUD-Chips (x=220) vertikal neu an, sodass sichtbare
-- Chips nie ueberlappen (1920x477 / 1080p). MainHud bleibt unangetastet: Chips werden per Name gefunden.

local Trove = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("Trove")
)

local ChipStack = {}

local ORDER: { string } = {
	"ServerBountyChip",
	"VolatileCargoChip",
	"BossPhaseChip",
	"TitanCannonChip",
	"CoopBonusChip",
	"DuoChallengeChip",
	"DroneHaulChip",
	"TitanWindowChip",
}
local START_Y = 206
local GAP = 6
local X = 220
local REFLOW_INTERVAL_SEC = 0.25

-- Reine Layout-Funktion (testbar): Hoehen sichtbarer Chips -> Y-Positionen
function ChipStack.computeLayout(heights: { number }, visible: { boolean }): { number }
	local ys: { number } = {}
	local y = START_Y
	for i, h in ipairs(heights) do
		ys[i] = y
		if visible[i] then
			y += h + GAP
		end
	end
	return ys
end

function ChipStack.init(screenGui: ScreenGui, trove: Trove.Trove): ()
	local running = true
	trove:Add(function()
		running = false
	end)
	task.spawn(function()
		while running do
			local heights: { number } = {}
			local visible: { boolean } = {}
			local chips: { GuiObject? } = {}
			for i, name in ipairs(ORDER) do
				local found = screenGui:FindFirstChild(name)
				local chip = if found and found:IsA("GuiObject") then found else nil
				chips[i] = chip
				heights[i] = if chip then chip.AbsoluteSize.Y else 0
				visible[i] = chip ~= nil and chip.Visible
			end
			local ys = ChipStack.computeLayout(heights, visible)
			for i, chip in ipairs(chips) do
				if chip and visible[i] then
					local target = UDim2.fromOffset(X, ys[i])
					if chip.Position ~= target then
						chip.Position = target
					end
				end
			end
			task.wait(REFLOW_INTERVAL_SEC)
		end
	end)
end

return ChipStack
