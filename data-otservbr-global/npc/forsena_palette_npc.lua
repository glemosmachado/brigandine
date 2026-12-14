-- Task 1.2: compare a recoloured monster outfit with the same NPC outfit.
local name = "Forsena Palette Npc"
local npcType = Game.createNpcType(name)
npcType:register({
	name = name,
	description = "a palette probe",
	health = 100,
	maxHealth = 100,
	walkInterval = 0,
	walkRadius = 0,
	outfit = { lookType = 128 },
	flags = { floorchange = false },
})
