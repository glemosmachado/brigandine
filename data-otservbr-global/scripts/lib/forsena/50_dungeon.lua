-- Data-driven dungeon: regular monsters respawn, elites stay dead, and the
-- knight appears only when every elite is cleared.
Forsena = Forsena or {}
local Dungeon = {}
Forsena.Dungeon = Dungeon

-- Placeholder layout on the blank island. Offsets are from the entrance.
Dungeon.defs = {
	test = {
		kingdom = "kingdom1",
		-- one per visit, in order; PLACEHOLDER outcomes
		knights = { { id = 1 }, { id = 2, dies = true }, { id = 3 } },
		regular = { { "Forsena Test Enemy", 3, -3 } },
		elites = { { id = "test.gate", monster = "Forsena Test Enemy", 4, 0 }, { id = "test.hall", monster = "Forsena Test Enemy", 4, 3 } },
		boss = { "Forsena Test Knight", 7, 0 },
		ruler = "Forsena Test Ruler", -- takes the room once the knight is beaten and the ruler unlocked
		guards = { { 5, -1 }, { 5, 1 } }, -- outside the door; the ruler is immune while they live
		reinforcements = { { 4, -1 }, { 4, 1 } }, -- one more guard per fallen kingdom, at most two
		door = { 6, 0 }, -- the other seven tiles around the boss are wall
		reward = { item = 3031, count = 100 }, -- PLACEHOLDER: 100 gold, once
	},
}

-- PLACEHOLDER: kingdoms 2-6 reuse the test layout with their own elite IDs.
for n = 2, 6 do
	local copy = {}
	for key, value in pairs(Dungeon.defs.test) do
		copy[key] = value
	end
	copy.kingdom = "kingdom" .. n
	copy.elites = { { id = copy.kingdom .. ".gate", monster = "Forsena Test Enemy", 4, 0 }, { id = copy.kingdom .. ".hall", monster = "Forsena Test Enemy", 4, 3 } }
	Dungeon.defs[copy.kingdom] = copy
end

local runs = {} -- owner key -> run
local elites = {} -- creature id -> { key, id }
local strength = {} -- creature id -> fallen kingdoms when it spawned

Dungeon.WALL_ID = 1112
Dungeon.HEALTH_PER_FALL = 0.1 -- PLACEHOLDER difficulty step

local function placeWall(run, x, y)
	local position = Position(x, y, run.origin.z)
	if Game.createItem(Dungeon.WALL_ID, 1, position) then
		run.walls[#run.walls + 1] = position
	end
end

local function removeWall(position)
	local tile = Tile(position)
	local wall = tile and tile:getItemById(Dungeon.WALL_ID)
	if wall then
		wall:remove()
	end
end

local function buildRoom(run, def)
	for dx = -1, 1 do
		for dy = -1, 1 do
			local x, y = def.boss[2] + dx, def.boss[3] + dy
			if not (dx == 0 and dy == 0) then
				placeWall(run, run.origin.x + x, run.origin.y + y)
			end
		end
	end
end

local function openDoor(run, def)
	removeWall(Position(run.origin.x + def.door[1], run.origin.y + def.door[2], run.origin.z))
end

local function spawn(run, name, dx, dy)
	local origin = run.origin
	local monster = Game.createMonster(name, Position(origin.x + dx, origin.y + dy, origin.z), true, true)
	if monster then
		run.creatures[#run.creatures + 1] = monster:getId()
		local health = math.floor(monster:getMaxHealth() * (1 + Dungeon.HEALTH_PER_FALL * run.falls))
		monster:setMaxHealth(health)
		monster:addHealth(health)
		strength[monster:getId()] = run.falls
	end
	return monster
end

local function elitesCleared(owner, def)
	for _, elite in ipairs(def.elites) do
		if not Forsena.get(owner, "elite." .. elite.id) then
			return false
		end
	end
	return true
end

Dungeon.STONE_ID = 2772 -- PLACEHOLDER: a lever stands in for the Rune Stone
Dungeon.STONE_AID = 61002

-- The stone can be used once the ruler is dead and until it is destroyed.
local function placeStone(owner, run, def)
	local Campaign = Forsena.Campaign
	if run.stone or not Campaign.isRulerDefeated(owner, def.kingdom) or Campaign.isFallen(owner, def.kingdom) then
		return
	end
	local position = Position(run.origin.x + def.boss[2], run.origin.y + def.boss[3], run.origin.z)
	local stone = Game.createItem(Dungeon.STONE_ID, 1, position)
	if stone then
		stone:setActionId(Dungeon.STONE_AID)
		run.stone = position
	end
end

local function removeStone(run)
	local tile = run.stone and Tile(run.stone)
	local stone = tile and tile:getItemById(Dungeon.STONE_ID)
	if stone then
		stone:remove()
	end
	run.stone = nil
end

-- Knights that destroying this kingdom's stone would lose for good.
function Dungeon.unbeatenKnights(owner)
	local run = Dungeon.run(owner)
	if not run or not run.def then
		return 0
	end
	local Campaign = Forsena.Campaign
	return Campaign.KNIGHTS_PER_KINGDOM - Campaign.defeatedKnights(owner, Dungeon.defs[run.def].kingdom)
end

function Dungeon.useStone(owner, position)
	local run = Forsena.Dungeon.run(owner)
	if not run or not run.stone or run.stone.x ~= position.x or run.stone.y ~= position.y or run.stone.z ~= position.z then
		return false
	end
	local ok = Forsena.Campaign.destroyStone(owner, Dungeon.defs[run.def].kingdom)
	if ok then
		removeStone(run)
	end
	return ok
end

local function nextKnight(owner, def)
	for _, knight in ipairs(def.knights) do
		if not Forsena.Campaign.knightOutcome(owner, def.kingdom, knight.id) then
			return knight
		end
	end
end

local function knightDefeated(owner, run, outcome)
	local def = Dungeon.defs[run.def]
	Forsena.Campaign.defeatKnight(owner, def.kingdom, run.knight, outcome)
	if Forsena.claim(owner, "dungeon." .. run.def .. ".clear") then
		local player = owner:getPlayer()
		if player then
			player:addItem(def.reward.item, def.reward.count)
		end
	end
	run.boss = nil
end

local function trySpawnBoss(owner, run)
	local def = Dungeon.defs[run.def]
	if not elitesCleared(owner, def) then
		return
	end
	openDoor(run, def)
	placeStone(owner, run, def)
	if run.boss then
		return
	end
	local Campaign = Forsena.Campaign
	local knight = nextKnight(owner, def)
	if knight then
		local boss = spawn(run, knight.dies and "Forsena Test Duelist" or def.boss[1], def.boss[2], def.boss[3])
		if boss then
			run.boss, run.knight = boss:getId(), knight.id
			if knight.dies then
				boss:registerEvent("ForsenaEliteDeath")
				elites[boss:getId()] = { key = Forsena.ownerKey(owner), knight = true }
			end
		end
	elseif Campaign.isRulerUnlocked(owner, def.kingdom) and not Campaign.isRulerDefeated(owner, def.kingdom) then
		-- The ruler waits peacefully until challenged.
		if not run.parley then
			local origin = run.origin
			local npc = Game.createNpc("Forsena Peaceful Ruler", Position(origin.x + def.boss[2], origin.y + def.boss[3], origin.z), true, true)
			if npc then
				run.parley = npc:getId()
				run.creatures[#run.creatures + 1] = run.parley
			end
		end
	end
end

-- Ends the parley: the ruler turns hostile, with two bound guards.
function Dungeon.challenge(owner)
	local run = Dungeon.run(owner)
	local npc = run and run.parley and Creature(run.parley)
	if not npc then
		return false
	end
	npc:remove()
	run.parley = nil
	local def = Dungeon.defs[run.def]
	local ruler = spawn(run, def.ruler, def.boss[2], def.boss[3])
	if not ruler then
		return false
	end
	ruler:registerEvent("ForsenaEliteDeath")
	elites[ruler:getId()] = { key = Forsena.ownerKey(owner), ruler = true }
	run.boss = ruler:getId()
	local guards = {}
	for _, offset in ipairs(def.guards) do
		guards[#guards + 1] = spawn(run, "Forsena Test Enemy", offset[1], offset[2])
	end
	for n = 1, math.min(run.falls, #def.reinforcements) do
		local offset = def.reinforcements[n]
		guards[#guards + 1] = spawn(run, "Forsena Test Enemy", offset[1], offset[2])
	end
	Forsena.bind(ruler, guards)
	run.guards = #guards
	return true
end

function Dungeon.run(owner)
	return runs[Forsena.ownerKey(owner)]
end

-- Removes the run without reviving anyone (logout, reset).
function Dungeon.cleanup(owner)
	local key = Forsena.ownerKey(owner)
	local run = runs[key]
	if not run then
		return false
	end
	for _, id in ipairs(run.creatures) do
		elites[id] = nil
		strength[id] = nil
		local creature = Creature(id)
		if creature then
			creature:remove()
		end
	end
	removeStone(run)
	for _, position in ipairs(run.walls) do
		removeWall(position)
	end
	runs[key] = nil
	return true
end

function Dungeon.leave(owner)
	if not Dungeon.cleanup(owner) then
		return false
	end
	Forsena.Companions.revive(owner)
	return true
end

function Dungeon.enter(owner, defId, origin)
	local def = Dungeon.defs[defId]
	if not def or not Forsena.Campaign.isStarted(owner) then
		return false, "unknown dungeon or campaign not started"
	end
	if Forsena.Campaign.isFallen(owner, def.kingdom) then
		return false, "kingdom has fallen"
	end
	Dungeon.leave(owner)
	local key = Forsena.ownerKey(owner)
	local run = { def = defId, origin = origin or owner:getPosition(), owner = owner:getId(), creatures = {}, walls = {}, falls = Forsena.Campaign.fallCount(owner) }
	runs[key] = run
	buildRoom(run, def)
	for _, regular in ipairs(def.regular) do
		spawn(run, regular[1], regular[2], regular[3])
	end
	for _, elite in ipairs(def.elites) do
		if not Forsena.get(owner, "elite." .. elite.id) then
			local monster = spawn(run, elite.monster, elite[1], elite[2])
			if monster then
				monster:registerEvent("ForsenaEliteDeath")
				elites[monster:getId()] = { key = key, id = elite.id }
			end
		end
	end
	trySpawnBoss(owner, run)
	return true
end

function Dungeon.eliteDied(creatureId)
	local elite = elites[creatureId]
	if not elite then
		return
	end
	elites[creatureId] = nil
	local run = runs[elite.key]
	local owner = run and Creature(run.owner)
	if owner and elite.final then
		if elite.final == "bulnoil" then
			Forsena.Campaign.defeatBulnoil(owner)
		else
			Forsena.Campaign.defeatOuroboros(owner)
		end
		run.boss = nil
	elseif owner and elite.knight then
		knightDefeated(owner, run, "death")
	elseif owner and elite.ruler then
		Forsena.Campaign.defeatRuler(owner, Dungeon.defs[run.def].kingdom)
		placeStone(owner, run, Dungeon.defs[run.def])
		run.boss = nil
	elseif owner and Forsena.Campaign.defeatElite(owner, elite.id) then
		trySpawnBoss(owner, run)
	end
end

-- Returns where the yielded knight should stand: south of the boss room, one
-- column per knight.
function Dungeon.bossSurrendered(creatureId)
	for _, run in pairs(runs) do
		local owner = run.boss == creatureId and Creature(run.owner)
		if owner then
			local def = Dungeon.defs[run.def]
			local position = Position(run.origin.x + def.boss[2] + run.knight - 2, run.origin.y + def.boss[3] + 2, run.origin.z)
			knightDefeated(owner, run, "stayed")
			return position
		end
	end
end

-- After a defeat: unfinished enemies reset, cleared elites stay cleared.
function Dungeon.reset(owner)
	local run = Dungeon.run(owner)
	if not run then
		return false
	end
	local defId, origin = run.def, run.origin
	if Dungeon.enter(owner, defId, origin) then
		return true
	end
	Dungeon.leave(owner) -- the kingdom fell during the run
	return false
end

Dungeon.DAMAGE_PER_FALL = 0.1 -- PLACEHOLDER difficulty step

-- Damage dealt by dungeon enemies; incoming damage is negative, healing is left alone.
function Dungeon.scaleDamage(attacker, damage, combatType)
	local falls = attacker and strength[attacker:getId()]
	if not falls or combatType == COMBAT_HEALING then
		return damage
	end
	return damage - math.floor(math.abs(damage) * Dungeon.DAMAGE_PER_FALL * falls)
end

-- Final fights, in order: Bulnoil after six stones, then Ouroboros.
function Dungeon.finale(owner, origin)
	local Campaign = Forsena.Campaign
	local final
	if not Campaign.isBulnoilUnlocked(owner) then
		return false, "six stones must be destroyed first"
	elseif not Campaign.isOuroborosUnlocked(owner) then
		final = "bulnoil"
	elseif not Forsena.get(owner, "ouroboros") then
		final = "ouroboros"
	else
		return false, "the story is finished"
	end
	Dungeon.leave(owner)
	local key = Forsena.ownerKey(owner)
	local run = { origin = origin or owner:getPosition(), owner = owner:getId(), creatures = {}, walls = {}, falls = 0 }
	runs[key] = run
	local boss = spawn(run, final == "bulnoil" and "Forsena Test Bulnoil" or "Forsena Test Ouroboros", 4, 0)
	if not boss then
		Dungeon.cleanup(owner)
		return false, "no room"
	end
	run.boss = boss:getId()
	boss:registerEvent("ForsenaEliteDeath")
	elites[boss:getId()] = { key = key, final = final }
	return true, final
end
