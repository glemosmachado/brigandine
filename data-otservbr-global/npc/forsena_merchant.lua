-- Test supply merchant. Every price is a PLACEHOLDER (see docs/development/open-decisions.md).
local name = "Forsena Merchant"
local npcType = Game.createNpcType(name)
local npcConfig = {
	name = name,
	description = "a supply merchant",
	health = 100,
	maxHealth = 100,
	walkInterval = 0,
	walkRadius = 0,
	outfit = { lookType = 128 },
	flags = { floorchange = false },
	shop = {
		{ itemName = "health potion", clientId = 266, buy = 50 },
		{ itemName = "mana potion", clientId = 268, buy = 50 },
		{ itemName = "arrow", clientId = 3447, buy = 3 },
		{ itemName = "bolt", clientId = 3446, buy = 4 },
	},
}

local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)

npcType.onThink = function(npc, interval)
	npcHandler:onThink(npc, interval)
end
npcType.onAppear = function(npc, creature)
	npcHandler:onAppear(npc, creature)
end
npcType.onDisappear = function(npc, creature)
	npcHandler:onDisappear(npc, creature)
end
npcType.onMove = function(npc, creature, fromPosition, toPosition)
	npcHandler:onMove(npc, creature, fromPosition, toPosition)
end
npcType.onSay = function(npc, creature, type, message)
	npcHandler:onSay(npc, creature, type, message)
end
npcType.onCloseChannel = function(npc, creature)
	npcHandler:onCloseChannel(npc, creature)
end
npcType.onBuyItem = function(npc, player, itemId, subType, amount, ignore, inBackpacks, totalCost)
	npc:sellItem(player, itemId, amount, subType, 0, ignore, inBackpacks)
end
npcType.onSellItem = function() end
npcType.onCheckItem = function() end

npcHandler:setMessage(MESSAGE_GREET, "Hello, |PLAYERNAME|. Say {trade} to see my supplies.")
npcHandler:addModule(FocusModule:new(), name, true, true, true)
npcType:register(npcConfig)
