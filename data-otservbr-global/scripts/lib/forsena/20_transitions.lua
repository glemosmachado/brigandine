-- Lethal damage transitions: checkpoint recovery, surrender, royal bond.
-- onPrepareDeath must return true to let a death happen: nil cancels it.
Forsena = Forsena or {}

local DOT_CONDITIONS = {
	CONDITION_POISON,
	CONDITION_FIRE,
	CONDITION_ENERGY,
	CONDITION_BLEEDING,
	CONDITION_DROWN,
	CONDITION_FREEZING,
	CONDITION_DAZZLED,
	CONDITION_CURSED,
	CONDITION_PARALYZE,
}

local recovering = {}
Forsena.recoveries = 0

local function recover(creatureId)
	local creature = Creature(creatureId)
	recovering[creatureId] = nil
	if not creature then
		return
	end
	for _, condition in ipairs(DOT_CONDITIONS) do
		creature:removeCondition(condition)
	end
	local destination = creature:getPosition()
	local player = creature:getPlayer()
	if player then
		local saved = Forsena.get(player, "sanctuary")
		if saved then
			local x, y, z = saved:match("(%d+),(%d+),(%d+)")
			destination = Position(tonumber(x), tonumber(y), tonumber(z))
		else
			destination = player:getTown():getTemplePosition()
		end
		player:addMana(player:getMaxMana() - player:getMana())
	end
	creature:teleportTo(destination)
	creature:addHealth(creature:getMaxHealth() - creature:getHealth())
	destination:sendMagicEffect(CONST_ME_TELEPORT)
	Forsena.Companions.revive(creature)
	Forsena.Companions.restore(creature)
	Forsena.recoveries = Forsena.recoveries + 1
end

-- Returns true if the death must be cancelled.
function Forsena.interceptDeath(creature)
	local id = creature:getId()
	if not recovering[id] then
		recovering[id] = true
		addEvent(recover, 100, id)
	end
	return true
end

-- Surrender -----------------------------------------------------------------

local resolved = {}
Forsena.surrenders = 0

function Forsena.isResolved(creatureId)
	return resolved[creatureId] == true
end

local function finishSurrender(creatureId, winnerId)
	local knight = Creature(creatureId)
	if not knight then
		return
	end
	local position = knight:getPosition()
	knight:say("I yield.", TALKTYPE_MONSTER_SAY)
	knight:remove()
	Game.createNpc("Forsena Surrendered Knight", position, true, true)
	Forsena.surrenders = Forsena.surrenders + 1

	local winner = winnerId and Player(winnerId)
	if winner and Forsena.claim(winner, "testknight") then
		winner:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Test reward granted (once only).")
	end
end

function Forsena.interceptSurrender(knight, killer)
	local id = knight:getId()
	if not resolved[id] then
		resolved[id] = true
		local winner = killer and (killer:getMaster() or killer)
		addEvent(finishSurrender, 100, id, winner and winner:getId())
	end
	return true
end

-- Royal bond ----------------------------------------------------------------

local bonds = {}

function Forsena.bind(ruler, guards)
	local ids = {}
	for _, guard in ipairs(guards) do
		ids[#ids + 1] = guard:getId()
	end
	bonds[ruler:getId()] = ids
end

function Forsena.livingGuards(ruler)
	local count = 0
	for _, id in ipairs(bonds[ruler:getId()] or {}) do
		local guard = Creature(id)
		if guard and guard:getHealth() > 0 then
			count = count + 1
		end
	end
	return count
end
