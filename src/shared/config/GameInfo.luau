--!strict

export type GameInfo = {
	NAME: string,
	VERSION: string,
}

local GameInfo: GameInfo = table.freeze({
	NAME = "SCRAP TITAN",
	VERSION = "1.0.0-rc1",
})

return GameInfo
