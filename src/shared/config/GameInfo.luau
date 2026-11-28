--!strict

export type GameInfo = {
	NAME: string,
	VERSION: string,
}

local GameInfo: GameInfo = table.freeze({
	NAME = "SCRAP TITAN",
	VERSION = "0.1.0-phase1",
})

return GameInfo
