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
	local function surrenderedAt(position)
		for _, c in ipairs(Tile(position):getCreatures() or {}) do
			if c:getName() == "Forsena Surrendered Knight" then
				return true
			end
		end
		return false
	end
	check("persist.surrenderedNpc", surrenderedAt(Position(32108, 32109, 7)))
	check("persist.secondSurrenderedNpc", surrenderedAt(Position(32114, 32109, 7)), kv.scoped("forsena"):get("surrendered"))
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
			local second = Game.createMonster("Forsena Test Knight", at(9, 4), true, true)
			hit(second, 100000)
			addEvent(saveServer, 400)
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
		check("dungeon.rewardClaimedOnce", not Forsena.claim(o, "dungeon.test.clear"))
		D.reset(o)
		local boss = D.run(o).boss and Creature(D.run(o).boss)
		check("dungeon.nextKnightDies", boss ~= nil and boss:getName() == "Forsena Test Duelist" and D.run(o).knight == 2)
		if boss then
			hit(boss, 100000)
		end
		return 1000
	end

	steps[#steps + 1] = function()
		local o, C, D = Creature(hero), Forsena.Campaign, Forsena.Dungeon
		check("dungeon.deathRecorded", C.knightOutcome(o, "kingdom1", 2) == "death", C.knightOutcome(o, "kingdom1", 2))
		C.defeatKnight(o, "kingdom1", 3, "death")
		D.reset(o)
		local boss = D.run(o).boss and Creature(D.run(o).boss)
		check("dungeon.knightsNeverRepeat", D.run(o).parley ~= nil and not D.run(o).boss)
		D.leave(o)
		check("fate.noneBeforeFall", C.knightFate(o, "kingdom1", 4) == nil)
		C.defeatRuler(o, "kingdom1")
		C.destroyStone(o, "kingdom1")
		check("fate.afterFall", C.knightFate(o, "kingdom1", 4) == "missed" and C.knightFate(o, "kingdom1", 1) == nil)
		o:remove()
	end

	steps[#steps + 1] = function()
		local mage = Game.createMonster("Forsena Test Ruler", at(-8, -8), true, true)
		Forsena.awardMilestone(mage, "a")
		Forsena.awardMilestone(mage, "b")
		Forsena.Elements.learn(mage, "fire")
		Forsena.Elements.learn(mage, "fire")
		-- arithmetic only: test monsters cannot damage each other
		local fire = Forsena.Elements.modify(mage, -100, COMBAT_FIREDAMAGE)
		local ice = Forsena.Elements.modify(mage, -100, COMBAT_ICEDAMAGE)
		check("element.bonusOwnElementOnly", fire == -110 and ice == -100, fire .. "/" .. ice)
		mage:remove()
	end

	-- XP and skill switch, and the quest log, on a real offline character.
	steps[#steps + 1] = function()
		local C = Forsena.Campaign
		local p = Game.getOfflinePlayer("Dryst")
		dofile(CORE_DIRECTORY .. "/events/scripts/player.lua") -- checks the functions, not that the engine calls them
		local questId = Game.getQuestIdByName("Project Forsena")
		C.reset(p)
		check("quest.hiddenBeforeStart", questId ~= nil and not p:questIsStarted(questId))
		C.start(p)
		check("gain.campaignGivesNothing", p:onGainExperience(p, 100, 100) == 0)
		local target = Game.createMonster("Forsena Test Enemy", at(-8, -4), true, true)
		check("gain.noMonsterExperience", p:onGainExperience(target, 100, 100) == 0)
		check("gain.noSkillTries", p:onGainSkillTries(SKILL_SWORD, 50) == 0)
		target:remove()
		check("quest.started", p:questIsStarted(questId) and p:getMissionDescription(questId, 1):find("Choose a kingdom") ~= nil, p:getMissionDescription(questId, 1))
		for n = 1, 3 do
			C.defeatKnight(p, "kingdom1", n, "death")
		end
		C.defeatRuler(p, "kingdom1")
		C.destroyStone(p, "kingdom1")
		check("quest.advances", p:getMissionDescription(questId, 1):find("Five remain") ~= nil, p:getMissionDescription(questId, 1))
		C.reset(p)
		check("quest.removedByReset", not p:questIsStarted(questId))
	end

	-- Boss room door and difficulty by fall count.
	steps[#steps + 1] = function()
		local C, D = Forsena.Campaign, Forsena.Dungeon
		local o = Game.createMonster("Forsena Test Ruler", at(-8, 8), true, true)
		C.start(o)
		local origin = at(-4, 4)
		local function walled(dx, dy)
			local tile = Tile(Position(origin.x + dx, origin.y + dy, origin.z))
			return tile ~= nil and tile:getItemById(D.WALL_ID) ~= nil
		end
		D.enter(o, "test", origin)
		check("door.closed", walled(6, 0) and walled(7, -1) and walled(8, 1) and not walled(7, 0), table.concat({ tostring(walled(6, 0)), tostring(walled(7, -1)), tostring(walled(8, 1)), tostring(walled(7, 0)), "walls=" .. #D.run(o).walls }, " "))
		check("difficulty.base", Creature(D.run(o).creatures[1]):getMaxHealth() == 600)
		Forsena.set(o, "elite.test.gate", true)
		Forsena.set(o, "elite.test.hall", true)
		D.reset(o)
		check("door.opensWhenElitesCleared", not walled(6, 0) and walled(8, 0) and D.run(o).boss ~= nil)
		for n = 1, 3 do
			C.defeatKnight(o, "kingdom2", n, "death")
		end
		C.defeatRuler(o, "kingdom2")
		C.destroyStone(o, "kingdom2")
		D.reset(o)
		local first = D.run(o) and D.run(o).creatures[1] and Creature(D.run(o).creatures[1])
		check("difficulty.scalesWithFalls", first ~= nil and first:getMaxHealth() == 660, D.run(o) and (#D.run(o).creatures .. " falls=" .. D.run(o).falls .. " hp=" .. tostring(first and first:getMaxHealth())) or "no run")
		local foe = D.run(o) and Creature(D.run(o).creatures[1])
		check("difficulty.damageScales", foe ~= nil and D.scaleDamage(foe, -100, COMBAT_PHYSICALDAMAGE) == -110 and D.scaleDamage(foe, 100, COMBAT_HEALING) == 100 and D.scaleDamage(o, -100, COMBAT_PHYSICALDAMAGE) == -100)
		D.leave(o)
		check("door.cleanup", not walled(8, 0) and not walled(7, -1))
		D.enter(o, "test", origin)
		C.reset(o)
		check("dungeon.removedByCampaignReset", D.run(o) == nil and not walled(8, 0))
		o:remove()
	end

	-- Ruler takes the boss room after three knights.
	local lord
	steps[#steps + 1] = function()
		local C, D = Forsena.Campaign, Forsena.Dungeon
		local o = Game.createMonster("Forsena Test Ruler", at(-8, 8), true, true)
		lord = o:getId()
		C.start(o)
		for n = 1, 3 do
			C.defeatKnight(o, "kingdom1", n, "death")
		end
		Forsena.set(o, "elite.test.gate", true)
		Forsena.set(o, "elite.test.hall", true)
		D.enter(o, "test", at(-4, 4))
		check("dungeon.rulerWaitsPeacefully", D.run(o).parley ~= nil and D.run(o).boss == nil and Creature(D.run(o).parley):isNpc())
		check("dungeon.challenge", D.challenge(o) and not D.challenge(o))
		local boss = D.run(o).boss and Creature(D.run(o).boss)
		check("dungeon.rulerAppears", boss ~= nil and boss:getName() == "Forsena Test Ruler")
		local hp = boss and boss:getHealth()
		if boss then
			hit(boss, 100)
		end
		check("dungeon.rulerGuarded", boss ~= nil and D.run(o).guards == 2 and Forsena.livingGuards(boss) == 2 and boss:getHealth() == hp)
		for n = #D.run(o).creatures - 1, #D.run(o).creatures do
			hit(Creature(D.run(o).creatures[n]), 100000)
		end
		if boss then
			hit(boss, 100000)
		end
		return 1000
	end

	steps[#steps + 1] = function()
		local o, C, D = Creature(lord), Forsena.Campaign, Forsena.Dungeon
		check("dungeon.rulerRecorded", C.isRulerDefeated(o, "kingdom1"))
		local stone = D.run(o).stone
		check("dungeon.stoneAppears", stone ~= nil and Tile(stone):getItemById(D.STONE_ID) ~= nil and not ItemType(D.STONE_ID):isMovable())
		check("dungeon.stoneWrongTile", not D.useStone(o, at(0, 0)))
		check("dungeon.stoneFells", stone ~= nil and D.useStone(o, stone) and C.isFallen(o, "kingdom1") and Tile(stone):getItemById(D.STONE_ID) == nil)
		check("dungeon.fallenKingdomClosed", not D.enter(o, "test", at(-4, 4)))
		D.reset(o)
		check("dungeon.resetAfterFallClears", D.run(o) == nil)
		local merchant = Game.createNpc("Forsena Merchant", at(-6, 6), true, true)
		check("merchant.spawns", merchant ~= nil and ItemType(266):getName() == "health potion" and ItemType(3447):getName() == "arrow", merchant and (ItemType(266):getName() .. " " .. ItemType(3447):getName()))
		if merchant then
			merchant:remove()
		end
		D.reset(o)
		D.leave(o)
		o:remove()
	end

	-- Every kingdom has a dungeon; the two final fights come in order.
	local last
	steps[#steps + 1] = function()
		local C, D = Forsena.Campaign, Forsena.Dungeon
		local o = Game.createMonster("Forsena Test Ruler", at(-8, 8), true, true)
		last = o:getId()
		C.start(o)
		local all = true
		for n = 2, 6 do
			all = all and D.enter(o, "kingdom" .. n, at(-4, 4)) and #D.run(o).creatures == 3
		end
		D.leave(o)
		check("kingdoms.allHaveDungeons", all)
		check("finale.lockedEarly", not D.finale(o, at(-4, 4)))
		for n = 1, 6 do
			for k = 1, 3 do
				C.defeatKnight(o, "kingdom" .. n, k, "death")
			end
			C.defeatRuler(o, "kingdom" .. n)
			C.destroyStone(o, "kingdom" .. n)
		end
		local ok, which = D.finale(o, at(-4, 4))
		check("finale.bulnoilFirst", ok and which == "bulnoil", which)
		hit(Creature(D.run(o).boss), 100000)
		return 1000
	end

	steps[#steps + 1] = function()
		local o, D = Creature(last), Forsena.Dungeon
		local ok, which = D.finale(o, at(-4, 4))
		check("finale.thenOuroboros", ok and which == "ouroboros", which)
		hit(Creature(D.run(o).boss), 100000)
		return 1000
	end

	steps[#steps + 1] = function()
		local o, D = Creature(last), Forsena.Dungeon
		local ok, reason = D.finale(o, at(-4, 4))
		check("finale.ends", not ok and reason == "the story is finished", reason)
		check("status.showsOuroboros", Forsena.Campaign.describe(o):find("Ouroboros defeated", 1, true) ~= nil)
		D.cleanup(o)
		o:remove()
	end

	-- Squad mixes, with a slot downed, and the combat lock on sanctuaries.
	steps[#steps + 1] = function()
		local S = Forsena.Companions
		local o = Game.createMonster("Forsena Test Ruler", at(-8, 8), true, true)
		local function health(roles)
			S.summon(o, roles)
			local out = {}
			for slot = 1, 3 do
				local member = S.members(o)[slot]
				out[#out + 1] = member and member:getMaxHealth() or 0
			end
			return table.concat(out, "/")
		end
		for _, case in ipairs({
			{ "front", { "front", "front", "front" }, "2000/1500/1000" },
			{ "damage", { "damage", "damage", "damage" }, "900/675/450" },
			{ "support", { "support", "support", "support" }, "1000/750/500" },
			{ "mixed", { "front", "damage", "support" }, "2000/900/1000" },
		}) do
			local got = health(case[2])
			check("squadMix." .. case[1], got == case[3], got)
		end
		Forsena.set(o, "down2", true)
		local got = health({ "front", "front", "front" })
		check("squadMix.downedKeepsRanks", got == "2000/0/1000", got)
		Forsena.set(o, "down1", true)
		Forsena.set(o, "down3", true)
		check("squadMix.allDown", health({ "front", "damage", "support" }) == "0/0/0")
		Forsena.markCombat(o)
		check("shrine.lockedInCombat", not Forsena.activateShrine(o) and not Forsena.useSanctuary(o, "home") and S.isDown(o, 1))
		S.dismiss(o)
		o:remove()
		local rested = Game.createMonster("Forsena Test Ruler", at(-8, 11), true, true)
		Forsena.set(rested, "down1", true)
		check("shrine.revives", Forsena.activateShrine(rested) and not S.isDown(rested, 1) and Forsena.get(rested, "sanctuary") ~= nil)
		check("shrine.item", Game.createItem(Forsena.SHRINE_ID, 1, at(-8, 12)) ~= nil and not ItemType(Forsena.SHRINE_ID):isMovable())
		rested:remove()
	end

	-- Bond: burning cannot bypass it, it announces when it breaks, and fallen
	-- kingdoms add at most two guards.
	local bonded, guardIds, breaksBefore
	steps[#steps + 1] = function()
		local ruler = Game.createMonster("Forsena Test Ruler", at(-8, 0), true, true)
		local guard = Game.createMonster("Forsena Test Enemy", at(-8, 2), true, true)
		bonded, guardIds, breaksBefore = ruler:getId(), guard:getId(), Forsena.bondBreaks
		Forsena.bind(ruler, { guard })
		local burn = Condition(CONDITION_FIRE)
		burn:addDamage(5, 500, -40)
		ruler:addCondition(burn)
		return 2500
	end

	steps[#steps + 1] = function()
		local ruler = Creature(bonded)
		check("bond.burnCannotBypass", ruler:getHealth() == 800, ruler:getHealth())
		ruler:removeCondition(CONDITION_FIRE)
		hit(Creature(guardIds), 100000)
		return 2600
	end

	steps[#steps + 1] = function()
		check("bond.announcesBreakOnce", Forsena.bondBreaks - breaksBefore >= 1, Forsena.bondBreaks - breaksBefore)
		Creature(bonded):remove()
		local C, D = Forsena.Campaign, Forsena.Dungeon
		for fallen, expected in pairs({ [0] = 2, [1] = 3, [4] = 4 }) do
			local o = Game.createMonster("Forsena Test Ruler", at(-8, 8), true, true)
			C.start(o)
			for n = 2, fallen + 1 do
				for k = 1, 3 do
					C.defeatKnight(o, "kingdom" .. n, k, "death")
				end
				C.defeatRuler(o, "kingdom" .. n)
				C.destroyStone(o, "kingdom" .. n)
			end
			for k = 1, 3 do
				C.defeatKnight(o, "kingdom1", k, "death")
			end
			Forsena.set(o, "elite.test.gate", true)
			Forsena.set(o, "elite.test.hall", true)
			D.enter(o, "test", at(-4, 4))
			D.challenge(o)
			check("bond.guardsAfter" .. fallen .. "Falls", D.run(o).guards == expected, D.run(o).guards)
			D.cleanup(o)
			o:remove()
		end

		local Story = Forsena.Story
		local s = Game.createMonster("Forsena Test Ruler", at(-8, 8), true, true)
		local ok, expected = Story.advance(s, "relic")
		check("story.orderEnforced", not ok and expected == "visit" and Story.openingDone(s) == 0, expected)
		for _, step in ipairs(Story.OPENING) do
			Story.advance(s, step.id)
		end
		check("story.openingStartsCampaign", Story.nextStep(s) == nil and C.isStarted(s) and not Story.advance(s, "scholar"))
		local function fell(n)
			for k = 1, 3 do
				C.defeatKnight(s, "kingdom" .. n, k, "death")
			end
			C.defeatRuler(s, "kingdom" .. n)
			C.destroyStone(s, "kingdom" .. n)
		end
		for n = 1, 4 do
			fell(n)
		end
		check("story.noEarlyReveal", not Story.isRevealed(s))
		fell(5)
		check("story.revealBeforeLastStone", Story.isRevealed(s) and C.fallCount(s) == 5)
		C.reset(s)
		check("story.resetClears", Story.openingDone(s) == 0 and not Story.isRevealed(s))
		s:remove()
	end
end

-- A yielded dungeon knight must not stay on the tile the next boss uses.
steps[#steps + 1] = function()
	local C, D = Forsena.Campaign, Forsena.Dungeon
	local origin = Position(32100, 32120, 7)
	local o = Game.createMonster("Forsena Test Ruler", Position(32098, 32122, 7), true, true)
	C.start(o)
	Forsena.set(o, "elite.test.gate", true)
	Forsena.set(o, "elite.test.hall", true)
	D.enter(o, "test", origin)
	local boss = D.run(o).boss
	local room = Creature(boss):getPosition()
	Forsena.interceptSurrender(Creature(boss))
	addEvent(function()
		local function yielded(position)
			for _, creature in ipairs(Tile(position):getCreatures() or {}) do
				if creature:isNpc() and creature:getName() == "Forsena Surrendered Knight" then
					return true
				end
			end
			return false
		end
		check("surrender.leavesBossRoom", not yielded(room) and yielded(Position(origin.x + 6, origin.y + 2, 7)))
		D.cleanup(o)
		o:remove()
	end, 500)
	return 1500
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
