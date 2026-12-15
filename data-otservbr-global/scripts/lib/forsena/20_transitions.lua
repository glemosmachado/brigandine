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
	Forsena.resetEncounter(creature)
	Forsena.Dungeon.reset(creature)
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

local SURRENDERED_NPC = "Forsena Surrendered Knight"
local surrenderedNpcs = {} -- runtime ids, so they can all be removed

-- Saved positions, "x,y,z;x,y,z".
local function savedSurrenders()
	local positions = {}
	for x, y, z in tostring(kv.scoped("forsena"):get("surrendered") or ""):gmatch("(%d+),(%d+),(%d+)") do
		positions[#positions + 1] = Position(tonumber(x), tonumber(y), tonumber(z))
	end
	return positions
end

local function hasSurrenderedNpc(position)
	local tile = Tile(position)
	for _, creature in ipairs(tile and tile:getCreatures() or {}) do
		if creature:isNpc() and creature:getName() == SURRENDERED_NPC then
			return true
		end
	end
	return false
end

local function placeSurrendered(position)
	local npc = Game.createNpc(SURRENDERED_NPC, position, true, true)
	if npc then
		surrenderedNpcs[#surrenderedNpcs + 1] = npc:getId()
	end
	return npc ~= nil
end

local function rememberSurrender(position)
	local saved = tostring(kv.scoped("forsena"):get("surrendered") or "")
	local entry = position.x .. "," .. position.y .. "," .. position.z
	if not (";" .. saved .. ";"):find(";" .. entry .. ";", 1, true) then
		kv.scoped("forsena"):set("surrendered", saved == "" and entry or saved .. ";" .. entry)
	end
end

local function finishSurrender(creatureId, winnerId)
	local knight = Creature(creatureId)
	if not knight then
		return
	end
	local position = knight:getPosition()
	knight:say("I yield.", TALKTYPE_MONSTER_SAY)
	knight:remove()
	-- A dungeon knight yields outside the boss room, which the next boss needs.
	position = Forsena.Dungeon.bossSurrendered(creatureId) or position
	if not hasSurrenderedNpc(position) then
		placeSurrendered(position)
	end
	rememberSurrender(position)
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

Forsena.bondBreaks = 0

-- Aura while the ruler is protected, one message when the last guard falls.
local function bondAura(rulerId)
	local ruler = Creature(rulerId)
	if not ruler or ruler:getHealth() <= 0 or not bonds[rulerId] then
		return
	end
	if Forsena.livingGuards(ruler) == 0 then
		ruler:say("The bond is broken!", TALKTYPE_MONSTER_SAY)
		Forsena.bondBreaks = Forsena.bondBreaks + 1
		return
	end
	ruler:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
	addEvent(bondAura, 2000, rulerId)
end

function Forsena.bind(ruler, guards)
	local ids = {}
	for _, guard in ipairs(guards) do
		ids[#ids + 1] = guard:getId()
	end
	bonds[ruler:getId()] = ids
	addEvent(bondAura, 500, ruler:getId())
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

-- Call on startup: puts every surrendered NPC back where it was.
function Forsena.restoreSurrendered()
	local placed = 0
	for _, position in ipairs(savedSurrenders()) do
		if not hasSurrenderedNpc(position) and placeSurrendered(position) then
			placed = placed + 1
		end
	end
	return placed
end

function Forsena.forgetSurrendered()
	kv.scoped("forsena"):set("surrendered", "")
	for _, id in ipairs(surrenderedNpcs) do
		local npc = Creature(id)
		if npc then
			npc:remove()
		end
	end
	surrenderedNpcs = {}
end

-- Encounters ------------------------------------------------------------------
-- One unfinished royal-bond encounter per owner. Losing resets it; a dead ruler
-- means it is finished and is left alone.

local encounters = {}

local function spawnEncounter(encounter)
	local ruler = Game.createMonster("Forsena Test Ruler", encounter.rulerPosition, true, true)
	if not ruler then
		return nil
	end
	local guards = {}
	for _, position in ipairs(encounter.guardPositions) do
		guards[#guards + 1] = Game.createMonster("Forsena Test Enemy", position, true, true)
	end
	Forsena.bind(ruler, guards)
	encounter.ruler = ruler:getId()
	encounter.guards = bonds[ruler:getId()]
	return ruler
end

function Forsena.removeEncounter(owner)
	local key = Forsena.ownerKey(owner)
	local encounter = encounters[key]
	if not encounter then
		return
	end
	for _, id in ipairs({ encounter.ruler, unpack(encounter.guards) }) do
		local creature = Creature(id)
		if creature then
			creature:remove()
		end
	end
	bonds[encounter.ruler] = nil
	encounters[key] = nil
end

function Forsena.startEncounter(owner, rulerPosition, guardPositions)
	Forsena.removeEncounter(owner)
	local encounter = { rulerPosition = rulerPosition, guardPositions = guardPositions }
	local ruler = spawnEncounter(encounter)
	if ruler then
		encounters[Forsena.ownerKey(owner)] = encounter
	end
	return ruler, encounter
end

function Forsena.resetEncounter(owner)
	local key = Forsena.ownerKey(owner)
	local encounter = encounters[key]
	local ruler = encounter and Creature(encounter.ruler)
	if not ruler or ruler:getHealth() <= 0 then
		return false
	end
	Forsena.removeEncounter(owner)
	return Forsena.startEncounter(owner, encounter.rulerPosition, encounter.guardPositions) ~= nil
end
