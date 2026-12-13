--!strict
-- Grosse Meldungen (MVP, Bounty, Banner) erscheinen nacheinander statt uebereinander.

local UiTheme = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("UiTheme"))

local PopupQueue = {}

local MAX_WAITING = 4
local GAP = 0.2

type Entry = { seconds: number, show: () -> () }

local _waiting: { Entry } = {}
local _busy = false

local function _next(): ()
	-- nie quer ueber ein offenes Fenster legen
	if _waiting[1] and UiTheme.isWindowOpen() then
		_busy = true
		task.delay(0.3, _next)
		return
	end
	local entry = table.remove(_waiting, 1)
	if not entry then
		_busy = false
		return
	end
	_busy = true
	task.delay(entry.seconds + GAP, _next)
	task.spawn(entry.show)
end

function PopupQueue.push(seconds: number, show: () -> ()): ()
	table.insert(_waiting, { seconds = seconds, show = show })
	if #_waiting > MAX_WAITING then
		table.remove(_waiting, 1)
	end
	if not _busy then
		_next()
	end
end

function PopupQueue.isBusy(): boolean
	return _busy
end

return PopupQueue
