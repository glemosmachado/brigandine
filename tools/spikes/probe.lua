-- Headless checks for the Phase 1 spikes. run.ps1 copies this into a scratch
-- server only; it is never loaded by the real one. Monsters stand in for players.
local base = Position(32105, 32105, 7)

local function check(name, ok, detail)
	logger.info("PROBE {} {} {}", ok and "PASS" or "FAIL", name, tostring(detail or ""))
end

local function at(dx, dy)
	return Position(base.x + dx, base.y + dy, base.z)
end

local function hit(target, amount, attacker)
	doTargetCombatHealth(attacker or 0, target, COMBAT_PHYSICALDAMAGE, -amount, -amount, CONST_ME_NONE)
end

local function alive(id)
	local creature = Creature(id)
	return creature ~= nil and creature:getHealth() > 0
end

local steps = {}

local function run(index)
	local step = steps[index]
	if not step then
		logger.info("PROBE DONE")
		return
	end
	local ok, delay = pcall(step)
	if not ok then
		check("step " .. index, false, delay)
		delay = 100
	end
	addEvent(run, delay or 100, index + 1)
end

local firstBoot = getGlobalStorage(900001) ~= 1

steps[#steps + 1] = function()
	if firstBoot then
		Game.setStorageValue(900000, 1)
		setGlobalStorage(900001, 1)
		kv.scoped("forsena"):set("probe", 1)
		saveServer()
		check("persist.write", true)
		return 3000
	end
	check("persist.gameStorageIsVolatile", Game.getStorageValue(900000) == -1, "Game.getStorageValue=" .. tostring(Game.getStorageValue(900000)))
	check("persist.dbGlobalStorage", getGlobalStorage(900001) == 1, getGlobalStorage(900001))
	check("persist.kv", kv.scoped("forsena"):get("probe") == 1, kv.scoped("forsena"):get("probe"))
	check("persist.surrenderedNpc", Npc("Forsena Surrendered Knight") ~= nil)
	local p = Game.getOfflinePlayer("Amelia")
	check("persist.campaign", Forsena.Campaign.isStarted(p) and Forsena.Campaign.fallCount(p) == 1 and Forsena.Campaign.isFallen(p, "kingdom2"), Forsena.Campaign.fallCount(p))
end

if firstBoot then
	local owner, guards

	steps[#steps + 1] = function()
		owner = Game.createMonster("Forsena Test Ruler", at(0, 0), true, true):getId()
		local o = Creature(owner)
		local n = Forsena.Companions.summon(o, { "front", "damage", "damage" })
		check("squad.three", n == 3 and #o:getSummons() == 3, n)
		local m = Forsena.Companions.members(o)
		check("squad.rankScaling", m[2]:getMaxHealth() == 900 and m[3]:getMaxHealth() == 675, m[2]:getMaxHealth() .. "/" .. m[3]:getMaxHealth())
		Forsena.Companions.summon(o, { "front", "damage", "support" })
		check("squad.replaceNoDuplicates", #o:getSummons() == 3, #o:getSummons())
		-- Attacking cannot be checked here: combat.cpp (canDoCombat) only lets a summon
		-- damage a monster when its master is a player.
		local front = Forsena.Companions.members(o)[1]
		front:addHealth(-500)
		return 7000
	end

	steps[#steps + 1] = function()
		local o = Creature(owner)
		local front = Forsena.Companions.members(o)[1]
		check("squad.supportHeals", front and front:getHealth() > front:getMaxHealth() - 500, front and front:getHealth())
		o:teleportTo(at(22, 22))
		return 1500
	end

	steps[#steps + 1] = function()
		local o = Creature(owner)
		local far = 0
		for _, c in pairs(Forsena.Companions.members(o)) do
			far = math.max(far, c:getPosition():getDistance(o:getPosition()))
		end
		check("squad.followsTeleport", far <= 8 and #o:getSummons() == 3, "distance " .. far)
		o:teleportTo(at(0, 0))
		local front = Forsena.Companions.members(o)[1]
		hit(front, 100000)
		return 1000
	end

	steps[#steps + 1] = function()
		local o = Creature(owner)
		check("squad.downed", Forsena.Companions.isDown(o, 1) and #o:getSummons() == 2, #o:getSummons())
		local n = Forsena.Companions.summon(o, { "front", "damage", "support" })
		check("squad.downedStaysDownOnSwap", n == 2, n)
		Forsena.Companions.revive(o)
		n = Forsena.Companions.restore(o)
		check("squad.sanctuaryRevives", n == 3, n)
		check("squad.combatLock", not (Forsena.markCombat(o) or Forsena.canManageSquad(o)))
		Forsena.Companions.dismiss(o)
		check("squad.cleanup", #o:getSummons() == 0, #o:getSummons())
		Forsena.Companions.summon(o, { "front", "damage", "support" })
		local ids = {}
		for _, c in ipairs(o:getSummons()) do
			ids[#ids + 1] = c:getId()
		end
		o:remove()
		addEvent(function()
			local left = 0
			for _, id in ipairs(ids) do
				if Creature(id) then
					left = left + 1
				end
			end
			check("squad.removedWithOwner", left == 0, left)
		end, 500)
		return 1500
	end

	-- Lethal damage on a stand-in: cancel it, then recover once.
	steps[#steps + 1] = function()
		local dummy = Game.createMonster("Forsena Test Enemy", at(0, 4), true, true)
		local id = dummy:getId()
		dummy:registerEvent("ForsenaProbeCheckpoint")
		Forsena.recoveries = 0
		hit(dummy, 100000)
		hit(dummy, 100000)
		dummy:addCondition(Condition(CONDITION_POISON))
		check("lethal.cancelled", alive(id), alive(id) and Creature(id):getHealth())
		addEvent(function()
			check("lethal.recoveredOnce", Forsena.recoveries == 1 and alive(id) and Creature(id):getHealth() == 600, Forsena.recoveries)
			Creature(id):remove()
		end, 600)
		return 1200
	end

	steps[#steps + 1] = function()
		local knight = Game.createMonster("Forsena Test Knight", at(3, 4), true, true)
		local id = knight:getId()
		Forsena.surrenders = 0
		hit(knight, 100000)
		hit(knight, 100000)
		check("surrender.intercepted", alive(id))
		addEvent(function()
			check("surrender.resolvedOnce", Forsena.surrenders == 1 and not Creature(id), Forsena.surrenders)
			local npc = Npc("Forsena Surrendered Knight")
			check("surrender.npcSpawned", npc ~= nil)
			saveServer()
		end, 600)
		return 1200
	end

	steps[#steps + 1] = function()
		local ruler = Game.createMonster("Forsena Test Ruler", at(0, 8), true, true)
		guards = { Game.createMonster("Forsena Test Enemy", at(3, 8), true, true), Game.createMonster("Forsena Test Enemy", at(6, 8), true, true) }
		Forsena.bind(ruler, guards)
		hit(ruler, 300)
		check("bond.immuneWithGuards", ruler:getHealth() == 800, ruler:getHealth())
		hit(guards[1], 100000)
		hit(ruler, 300)
		check("bond.immuneWithOneGuard", ruler:getHealth() == 800, ruler:getHealth())
		hit(guards[2], 100000)
		hit(ruler, 300)
		check("bond.breaks", ruler:getHealth() < 800, ruler:getHealth())
		ruler:remove()
	end

	-- Elemental and damage-over-time lethal hits (the latter with no attacker).
	for _, case in ipairs({ { "fire", COMBAT_FIREDAMAGE }, { "energy", COMBAT_ENERGYDAMAGE }, { "death", COMBAT_DEATHDAMAGE } }) do
		steps[#steps + 1] = function()
			local dummy = Game.createMonster("Forsena Test Enemy", at(0, 4), true, true)
			local id = dummy:getId()
			dummy:registerEvent("ForsenaProbeCheckpoint")
			doTargetCombatHealth(0, dummy, case[2], -100000, -100000, CONST_ME_NONE)
			check("lethal." .. case[1], alive(id))
			addEvent(function()
				if Creature(id) then
					Creature(id):remove()
				end
			end, 400)
			return 600
		end
	end

	local burning
	steps[#steps + 1] = function()
		local dummy = Game.createMonster("Forsena Test Enemy", at(0, 4), true, true)
		burning = dummy:getId()
		dummy:registerEvent("ForsenaProbeCheckpoint")
		Forsena.recoveries = 0
		local condition = Condition(CONDITION_FIRE)
		condition:addDamage(3, 500, -1000)
		dummy:addCondition(condition)
		return 3000
	end

	steps[#steps + 1] = function()
		check("lethal.damageOverTime", alive(burning) and Forsena.recoveries >= 1, Forsena.recoveries)
		if Creature(burning) then
			Creature(burning):remove()
		end
	end

	steps[#steps + 1] = function()
		local o = Game.createMonster("Forsena Test Knight", at(10, 10), true, true)
		local ruler, encounter = Forsena.startEncounter(o, at(10, 14), { at(13, 14), at(7, 14) })
		local oldRuler = ruler:getId()
		hit(Creature(encounter.guards[1]), 100000)
		check("encounter.reset", Forsena.resetEncounter(o) and not Creature(oldRuler))
		local _, fresh = Forsena.startEncounter(o, at(10, 14), { at(13, 14), at(7, 14) })
		hit(Creature(fresh.guards[1]), 100000)
		hit(Creature(fresh.guards[2]), 100000)
		hit(Creature(fresh.ruler), 100000)
		check("encounter.finishedStaysFinished", not Forsena.resetEncounter(o))
		Forsena.removeEncounter(o)
		o:remove()
	end

	-- Campaign rules on a real (offline) character of the scratch database.
	steps[#steps + 1] = function()
		local C = Forsena.Campaign
		local p = Game.getOfflinePlayer("Amelia")
		C.reset(p)
		check("campaign.gatedBeforeStart", not C.defeatKnight(p, "kingdom1", 1, "death"))
		C.start(p)
		check("campaign.startOnce", not C.start(p))
		check("campaign.badIds", not C.defeatKnight(p, "kingdom9", 1, "death") and not C.defeatKnight(p, "kingdom1", 6, "death"))
		C.defeatKnight(p, "kingdom4", 1, "death")
		C.defeatKnight(p, "kingdom4", 2, "surrender")
		check("campaign.rulerLocked", not C.defeatRuler(p, "kingdom4") and not C.destroyStone(p, "kingdom4"))
		check("campaign.knightOnce", not C.defeatKnight(p, "kingdom4", 1, "stayed"))
		C.defeatKnight(p, "kingdom4", 3, "stayed")
		check("campaign.partialNoFall", C.defeatRuler(p, "kingdom4") and C.fallCount(p) == 0)
		check("campaign.stoneOnce", C.destroyStone(p, "kingdom4") and not C.destroyStone(p, "kingdom4") and C.classTier(p) == 1, C.fallCount(p))
		check("campaign.questFollows", p:getStorageValue(C.QUEST_STORAGE) == 2, p:getStorageValue(C.QUEST_STORAGE))
		check("campaign.bossesLocked", not C.defeatBulnoil(p) and not C.defeatOuroboros(p))
		for _, k in ipairs({ "kingdom6", "kingdom2", "kingdom5", "kingdom1", "kingdom3" }) do
			for n = 1, 3 do
				C.defeatKnight(p, k, n, "death")
			end
			C.defeatRuler(p, k)
			C.destroyStone(p, k)
		end
		check("campaign.anyOrderSixStones", C.classTier(p) == 6, C.classTier(p))
		check("campaign.finalOrder", not C.defeatOuroboros(p) and C.defeatBulnoil(p) and C.defeatOuroboros(p))
		C.defeatElite(p, "probe")
		Forsena.claim(p, "probe")
		C.reset(p)
		check("campaign.reset", not C.isStarted(p) and C.fallCount(p) == 0 and C.defeatedKnights(p, "kingdom4") == 0 and Forsena.claim(p, "probe"))
		-- leave a state behind for the second boot
		C.start(p)
		for n = 1, 3 do
			C.defeatKnight(p, "kingdom2", n, "death")
		end
		C.defeatRuler(p, "kingdom2")
		C.destroyStone(p, "kingdom2")
		saveServer()
		return 4000
	end

	-- Progression and dungeon, on a monster stand-in.
	local hero
	steps[#steps + 1] = function()
		local o = Game.createMonster("Forsena Test Ruler", at(-8, 14), true, true)
		hero = o:getId()
		local C, E, D = Forsena.Campaign, Forsena.Elements, Forsena.Dungeon
		check("dungeon.needsCampaign", not D.enter(o, "test"))
		C.start(o)
		check("element.noPoints", not E.learn(o, "fire"))
		check("milestone.once", Forsena.awardMilestone(o, "x") and not Forsena.awardMilestone(o, "x") and Forsena.pointsEarned(o) == 1)
		check("element.learn", E.learn(o, "fire") and E.available(o) == 0)
		Forsena.awardMilestone(o, "y")
		check("element.oneBranch", not E.learn(o, "wind"))
		check("element.respec", E.respec(o) and E.available(o) == 2 and E.learn(o, "wind"))
		check("sanctuary.ids", Forsena.useSanctuary(o, "gate") and not Forsena.useSanctuary(o, "nowhere"))
		check("dungeon.enter", D.enter(o, "test", at(0, 14)) and #D.run(o).creatures == 3 and not D.run(o).boss)
		-- creatures: 1 regular, 2 and 3 elites
		hit(Creature(D.run(o).creatures[2]), 100000)
		return 1000
	end

	steps[#steps + 1] = function()
		local o, D = Creature(hero), Forsena.Dungeon
		check("dungeon.eliteStored", Forsena.get(o, "elite.test.gate") == true and not D.run(o).boss)
		D.reset(o)
		check("dungeon.eliteStaysDead", #D.run(o).creatures == 2 and not D.run(o).boss, #D.run(o).creatures)
		hit(Creature(D.run(o).creatures[2]), 100000)
		return 1000
	end

	steps[#steps + 1] = function()
		local o, D = Creature(hero), Forsena.Dungeon
		local boss = D.run(o).boss
		check("dungeon.bossAfterElites", boss ~= nil and alive(boss))
		if boss then
			hit(Creature(boss), 100000)
		end
		return 1000
	end

	steps[#steps + 1] = function()
		local o, C, D = Creature(hero), Forsena.Campaign, Forsena.Dungeon
		check("dungeon.knightRecorded", C.knightOutcome(o, "kingdom1", 1) == "stayed" and Forsena.companionsUnlocked(o) == 1, C.knightOutcome(o, "kingdom1", 1))
		D.reset(o)
		check("dungeon.bossNeverRepeats", not D.run(o).boss and #D.run(o).creatures == 1, #D.run(o).creatures)
		D.leave(o)
		o:remove()
	end
end

local checkpoint = CreatureEvent("ForsenaProbeCheckpoint")
function checkpoint.onPrepareDeath(creature)
	return not Forsena.interceptDeath(creature)
end
checkpoint:register()

local startup = GlobalEvent("ForsenaProbe")
function startup.onStartup()
	addEvent(run, 8000, 1)
	return true
end
startup:register()
