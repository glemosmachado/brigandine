-- Pre-fight parley. The dialogue is a PLACEHOLDER for the owner to rewrite.
local name = "Forsena Peaceful Ruler"
local npcType = Game.createNpcType(name)
local npcConfig = {
	name = name,
	description = "a ruler",
	health = 100,
	maxHealth = 100,
	walkInterval = 0,
	walkRadius = 0,
	outfit = { lookType = 133 },
	flags = { floorchange = false },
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

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	if not player or not npcHandler:checkInteraction(npc, creature) then
		return false
	end
	if MsgContains(message, "fight") then
		local run = Forsena.Dungeon.run(player)
		if run and run.parley == npc:getId() then
			npcHandler:say("So be it.", npc, creature)
			Forsena.Dungeon.challenge(player)
		end
	end
	return true
end

npcHandler:setMessage(MESSAGE_GREET, "You have come for the stone, |PLAYERNAME|. Turn back, or say {fight}.")
npcHandler:setMessage(MESSAGE_FAREWELL, "Think on it.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Think on it.")
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new(), name, true, true, true)
npcType:register(npcConfig)
