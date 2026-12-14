-- Phase 1 surrender fixture: the peaceful counterpart of "Forsena Test Knight".
local name = "Forsena Surrendered Knight"
local npcType = Game.createNpcType(name)
local npcConfig = {
	name = name,
	description = "a surrendered knight",
	health = 100,
	maxHealth = 100,
	walkInterval = 0,
	walkRadius = 0,
	outfit = { lookType = 128, lookHead = 20, lookBody = 30, lookLegs = 40, lookFeet = 50 },
	flags = { floorchange = false },
}
npcType:register(npcConfig)
