-- Harmless farm animals for the island map. Outfit, corpse and speed values are
-- the stock ones for each animal (from this repository's earlier monster files).
local function animal(name, lookType, corpse, speed, health)
	local mType = Game.createMonsterType(name)
	mType:register({
		description = name:lower(),
		experience = 0,
		outfit = { lookType = lookType },
		health = health,
		maxHealth = health,
		race = "blood",
		corpse = corpse,
		speed = speed,
		changeTarget = { interval = 4000, chance = 0 },
		flags = {
			summonable = false,
			attackable = true,
			hostile = false,
			convinceable = false,
			pushable = true,
			canPushCreatures = false,
			targetDistance = 1,
			runHealth = health,
		},
		light = { level = 0, color = 0 },
		attacks = {},
		defenses = { defense = 0, armor = 0 },
		elements = {},
		immunities = {},
		loot = {},
	})
end

animal("Farm Chicken", 111, 6042, 64, 15)
animal("Farm Pig", 60, 6000, 57, 25)
animal("Farm Sheep", 14, 5991, 58, 20)
animal("Farm Dog", 32, 5971, 62, 20)
animal("Farm Cat", 276, 286, 62, 20)
animal("Farm Seagull", 223, 6076, 160, 20)
-- Stock values from the removed mammals/brown_horse, grey_horse and rabbit files.
animal("Stable Horse", 436, 0, 124, 75)
animal("Grey Stable Horse", 434, 0, 124, 75)
animal("Garden Rabbit", 74, 6017, 90, 15)
