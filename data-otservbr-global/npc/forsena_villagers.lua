-- The farmer's family and the people of Saltmeadow. Names and every line of
-- dialogue are PLACEHOLDERS. Nobody here knows what the farmer does.
local function fallen(player)
	return Forsena.Campaign.fallCount(player)
end

local function villager(spec)
	local npcType = Game.createNpcType(spec.name)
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

	-- Once a kingdom has fallen, the news changes what people say.
	npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, function(npc, creature, type, message)
		local player = Player(creature)
		if not player or not npcHandler:checkInteraction(npc, creature) then
			return false
		end
		for keyword, answer in pairs(spec.answers) do
			if MsgContains(message, keyword) then
				if keyword == "news" and fallen(player) > 0 then
					answer = spec.badNews
				end
				npcHandler:say(answer, npc, creature)
				return true
			end
		end
		return true
	end)
	npcHandler:setMessage(MESSAGE_GREET, spec.greet)
	npcHandler:setMessage(MESSAGE_FAREWELL, spec.bye)
	npcHandler:setMessage(MESSAGE_WALKAWAY, spec.bye)
	npcHandler:addModule(FocusModule:new(), spec.name, true, true, true)

	npcType:register({
		name = spec.name,
		description = spec.description,
		health = 100,
		maxHealth = 100,
		walkInterval = 0,
		walkRadius = 0,
		outfit = spec.outfit,
		flags = { floorchange = false },
	})
end

villager({
	name = "Wren",
	description = "your wife",
	outfit = { lookType = 136, lookHead = 95, lookBody = 101, lookLegs = 120, lookFeet = 115 },
	greet = "There you are, |PLAYERNAME|. Come in before the {stew} goes cold.",
	bye = "Don't be out too late.",
	answers = {
		stew = "Carrots and the last of the ham. Tomi picked the carrots, or most of them.",
		tomi = "He wants to see the dock again. Keep an eye on him near the water.",
		farm = "The wheat is nearly ready, and the sheep found the gap in the fence again. The {harvest} is close.",
		harvest = "When the wheat is in, the whole village eats together in the square. Your first sheaf goes to the {shrine}, as always.",
		shrine = "For the six that keep us. I say it over Tomi every night, the same as my mother did.",
		news = "Oren says a trader is due from the mainland. Nothing more exciting than that.",
	},
	badNews = "Boats keep coming with people who have nothing. You look tired. Are you sleeping at all?",
})

villager({
	name = "Tomi",
	description = "your child",
	outfit = { lookType = 128, lookHead = 78, lookBody = 86, lookLegs = 77, lookFeet = 115 },
	greet = "|PLAYERNAME|! Did you see the {pig}? He ate a whole {shell}!",
	bye = "Bring me something from the village!",
	answers = {
		pig = "I call him Biscuit. Mum says I shouldn't name him.",
		shell = "I have seven from the beach. One of them sounds like the sea.",
		ruin = "The old stones behind the house? I'm not allowed to climb them.",
		shrine = "I touch all six marks. If you miss one it does not count.",
		harvest = "At the harvest supper I am allowed one piece of cheese before everyone else. Nearly allowed.",
		news = "The dog barked at a crab for a really long time.",
	},
	badNews = "Some new children sleep at the tavern. They don't want to play.",
})

villager({
	name = "Oren",
	description = "a retired scholar",
	outfit = { lookType = 130, lookHead = 19, lookBody = 68, lookLegs = 60, lookFeet = 115 },
	greet = "Ah, a visitor. Sit, |PLAYERNAME|, if you can find a chair without a {book} on it.",
	bye = "Mind the step.",
	answers = {
		book = "Old histories, mostly copies of copies. I trust them about as far as the copyist. The ones on the {shrine} are the oldest.",
		ruin = "Those stones by your farm are older than the village. Best left where they are.",
		shrine = "Six marks for six stones. Ask why six, and people say there have always been six. I find that a poor answer.",
		gods = "The story goes that they lay down under the land to keep something shut in. Children like it. So do I.",
		harvest = "The first sheaf of the year goes to the stone, for gods who sleep. The gulls take their share, and the gods have never complained.",
		news = "The six kingdoms quarrel as usual. That, at least, never changes.",
	},
	badNews = "A Rune Stone, broken. I have been reading everything I own and I like none of it.",
})

villager({
	name = "Brann",
	description = "the village smith",
	outfit = { lookType = 131, lookHead = 114, lookBody = 114, lookLegs = 95, lookFeet = 114 },
	greet = "Morning, |PLAYERNAME|. Broken another {plough}?",
	bye = "Keep it oiled.",
	answers = {
		plough = "Bring it round. I can mend it, though not for the third time this month.",
		news = "Iron costs what it always costs: too much.",
	},
	badNews = "Orders for spearheads now. I never wanted to make spearheads.",
})

villager({
	name = "Hobb",
	description = "the tavern keeper",
	outfit = { lookType = 128, lookHead = 40, lookBody = 37, lookLegs = 116, lookFeet = 95 },
	greet = "Welcome to the Salt Cask, |PLAYERNAME|. {Ale} or gossip?",
	bye = "Watch the tide on your way home.",
	answers = {
		ale = "Brewed from your own wheat. So if it's bad, look to yourself.",
		gossip = "Ada swears she saw lights out by the old stones.",
		news = "Quiet. A wool merchant, two sailors and a lot of herring.",
	},
	badNews = "Every bed taken by folk who fled. They talk of a warrior who brought a kingdom down.",
})

villager({
	name = "Ada",
	description = "a ferry hand",
	outfit = { lookType = 137, lookHead = 58, lookBody = 87, lookLegs = 106, lookFeet = 115 },
	greet = "Ahoy, |PLAYERNAME|. No {boat} leaves until the tide says so.",
	bye = "Fair winds.",
	answers = {
		boat = "She goes to the mainland when there is cargo. Nothing to carry yet.",
		news = "Calm water and clear skies.",
	},
	badNews = "I bring more people than goods these days.",
})
