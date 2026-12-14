-- Three-slot companion squad. Monster types are generated once per role and rank.
Forsena = Forsena or {}
local Companions = {}
Forsena.Companions = Companions

Companions.SLOTS = 3
-- Power of the 1st, 2nd and 3rd companion of the same role (provisional).
Companions.RANK_MULTIPLIER = { 1.0, 0.75, 0.5 }

-- Placeholder fixtures, not balance.
Companions.roles = {
	front = { health = 2000, speed = 220, distance = 1, lookType = 131, melee = 80 },
	damage = { health = 900, speed = 220, distance = 4, lookType = 129, melee = 20, ranged = 90 },
	support = { health = 1000, speed = 220, distance = 4, lookType = 130, melee = 20, heal = 80 },
}

function Companions.typeName(role, rank)
	return "Forsena " .. role .. " " .. rank
end

-- runtime only: owner key -> { [slot] = creature id }, creature id -> { key, slot }
local squads = {}
local byCreature = {}

function Companions.entry(creatureId)
	return byCreature[creatureId]
end

function Companions.members(owner)
	local members = {}
	for slot, id in pairs(squads[Forsena.ownerKey(owner)] or {}) do
		local creature = Creature(id)
		if creature then
			members[slot] = creature
		end
	end
	return members
end

function Companions.isDown(owner, slot)
	return Forsena.get(owner, "down" .. slot) == true
end

function Companions.dismiss(owner)
	local key = Forsena.ownerKey(owner)
	for slot, id in pairs(squads[key] or {}) do
		byCreature[id] = nil
		local creature = Creature(id)
		if creature then
			creature:remove()
		end
	end
	squads[key] = nil
end

-- roles: list of up to three role names, in slot order.
function Companions.summon(owner, roles)
	Companions.dismiss(owner)
	local key = Forsena.ownerKey(owner)
	local seen, spawned = {}, 0
	squads[key] = {}
	for slot = 1, math.min(#roles, Companions.SLOTS) do
		local role = roles[slot]
		if Companions.roles[role] then
			seen[role] = (seen[role] or 0) + 1
			if not Companions.isDown(owner, slot) then
				local monster = Game.createMonster(Companions.typeName(role, seen[role]), owner:getPosition(), true, false, owner)
				if monster then
					monster:registerEvent("ForsenaCompanionDeath")
					monster:registerEvent("ForsenaCompanionCombat")
					squads[key][slot] = monster:getId()
					byCreature[monster:getId()] = { key = key, slot = slot, owner = owner:getId() }
					spawned = spawned + 1
				end
			end
		end
	end
	Forsena.set(owner, "squad", table.concat(roles, ","))
	return spawned
end

function Companions.savedRoles(owner)
	local roles = {}
	for role in tostring(Forsena.get(owner, "squad") or ""):gmatch("[^,]+") do
		roles[#roles + 1] = role
	end
	return roles
end

function Companions.restore(owner)
	local roles = Companions.savedRoles(owner)
	if #roles == 0 then
		return 0
	end
	return Companions.summon(owner, roles)
end

-- Called when a companion dies (not when it is removed).
function Companions.markDown(creatureId)
	local entry = byCreature[creatureId]
	if not entry then
		return
	end
	byCreature[creatureId] = nil
	if squads[entry.key] then
		squads[entry.key][entry.slot] = nil
	end
	local owner = Creature(entry.owner)
	if owner then
		Forsena.set(owner, "down" .. entry.slot, true)
	end
end

-- Sanctuary or dungeon exit: downed companions may return.
function Companions.revive(owner)
	for slot = 1, Companions.SLOTS do
		Forsena.set(owner, "down" .. slot, false)
	end
end

function Companions.recall(owner)
	local count = 0
	for _, creature in pairs(Companions.members(owner)) do
		creature:teleportTo(owner:getPosition())
		count = count + 1
	end
	return count
end
