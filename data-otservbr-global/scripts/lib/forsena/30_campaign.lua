-- Campaign state (Phase 2 foundation). Kingdoms and knights are placeholders.
-- PROVISIONAL: state is character-backed (player KV scope "forsena"). The
-- storage choice is still open in docs/development/open-decisions.md; only
-- Forsena.get/set would change if a dedicated table is chosen.
Forsena = Forsena or {}
local Campaign = {}
Forsena.Campaign = Campaign

Campaign.SCHEMA = 1
Campaign.KINGDOMS = { "kingdom1", "kingdom2", "kingdom3", "kingdom4", "kingdom5", "kingdom6" }
Campaign.KNIGHTS_PER_KINGDOM = 5
Campaign.KNIGHTS_TO_UNLOCK_RULER = 3
Campaign.OUTCOMES = { death = true, surrender = true, stayed = true }
-- Player storage that drives the quest log: -1 not started, 1..7 = 1 + fallen kingdoms.
Campaign.QUEST_STORAGE = 900000

local known = {}
for _, kingdom in ipairs(Campaign.KINGDOMS) do
	known[kingdom] = true
end

local function knightKey(kingdom, knight)
	return "knight." .. kingdom .. "." .. knight
end

local function validKnight(kingdom, knight)
	return known[kingdom] and type(knight) == "number" and knight >= 1 and knight <= Campaign.KNIGHTS_PER_KINGDOM and knight % 1 == 0
end

function Campaign.isStarted(owner)
	return Forsena.get(owner, "intro") == true
end

function Campaign.isFallen(owner, kingdom)
	return Forsena.get(owner, "stone." .. kingdom) == true
end

-- Derived from the six stone flags, never stored.
function Campaign.fallCount(owner)
	local count = 0
	for _, kingdom in ipairs(Campaign.KINGDOMS) do
		if Campaign.isFallen(owner, kingdom) then
			count = count + 1
		end
	end
	return count
end

-- One class evolution per destroyed stone.
function Campaign.classTier(owner)
	return Campaign.fallCount(owner)
end

local function updateQuest(owner)
	local player = owner:getPlayer()
	if player then
		player:setStorageValue(Campaign.QUEST_STORAGE, Campaign.isStarted(owner) and 1 + Campaign.fallCount(owner) or -1)
	end
end

function Campaign.start(owner)
	if Campaign.isStarted(owner) then
		return false
	end
	Forsena.set(owner, "schema", Campaign.SCHEMA)
	Forsena.set(owner, "intro", true)
	Forsena.set(owner, "noGain", true) -- no XP or skill grinding
	updateQuest(owner)
	return true
end

function Campaign.knightOutcome(owner, kingdom, knight)
	local outcome = Forsena.get(owner, knightKey(kingdom, knight))
	return outcome ~= "" and outcome or nil
end

function Campaign.defeatedKnights(owner, kingdom)
	local count = 0
	for knight = 1, Campaign.KNIGHTS_PER_KINGDOM do
		if Campaign.knightOutcome(owner, kingdom, knight) then
			count = count + 1
		end
	end
	return count
end

-- Records a knight once. Returns false with a reason otherwise.
function Campaign.defeatKnight(owner, kingdom, knight, outcome)
	if not validKnight(kingdom, knight) or not Campaign.OUTCOMES[outcome] then
		return false, "unknown knight or outcome"
	end
	if not Campaign.isStarted(owner) then
		return false, "campaign not started"
	end
	if Campaign.isFallen(owner, kingdom) then
		return false, "kingdom has fallen"
	end
	if Campaign.knightOutcome(owner, kingdom, knight) then
		return false, "already defeated"
	end
	Forsena.set(owner, knightKey(kingdom, knight), outcome)
	Forsena.awardMilestone(owner, knightKey(kingdom, knight))
	Forsena.unlockCompanion(owner, knightKey(kingdom, knight))
	return true
end

function Campaign.isRulerUnlocked(owner, kingdom)
	return Campaign.defeatedKnights(owner, kingdom) >= Campaign.KNIGHTS_TO_UNLOCK_RULER
end

function Campaign.isRulerDefeated(owner, kingdom)
	return Forsena.get(owner, "ruler." .. kingdom) == true
end

function Campaign.defeatRuler(owner, kingdom)
	if not known[kingdom] or not Campaign.isStarted(owner) then
		return false, "unknown kingdom or campaign not started"
	end
	if not Campaign.isRulerUnlocked(owner, kingdom) then
		return false, "defeat more knights first"
	end
	if Campaign.isRulerDefeated(owner, kingdom) then
		return false, "already defeated"
	end
	Forsena.set(owner, "ruler." .. kingdom, true)
	return true
end

local fallHooks = {}

-- Hooks must be safe to run again: reconcile() replays them after a restart.
function Campaign.onFall(name, hook)
	fallHooks[name] = hook
end

function Campaign.reconcile(owner)
	for _, kingdom in ipairs(Campaign.KINGDOMS) do
		if Campaign.isFallen(owner, kingdom) then
			for _, hook in pairs(fallHooks) do
				hook(owner, kingdom)
			end
		end
	end
	updateQuest(owner)
end

-- The single write that makes a kingdom fall.
function Campaign.destroyStone(owner, kingdom)
	if not known[kingdom] or not Campaign.isRulerDefeated(owner, kingdom) then
		return false, "the ruler still holds the stone"
	end
	if Campaign.isFallen(owner, kingdom) then
		return false, "already destroyed"
	end
	Forsena.set(owner, "stone." .. kingdom, true)
	Campaign.reconcile(owner)
	return true
end

function Campaign.defeatElite(owner, eliteId)
	if not Campaign.isStarted(owner) or Forsena.get(owner, "elite." .. eliteId) then
		return false
	end
	Forsena.set(owner, "elite." .. eliteId, true)
	local list = Forsena.get(owner, "eliteList") or ""
	Forsena.set(owner, "eliteList", list .. eliteId .. ";")
	return true
end

function Campaign.isBulnoilUnlocked(owner)
	return Campaign.fallCount(owner) == #Campaign.KINGDOMS
end

function Campaign.defeatBulnoil(owner)
	if not Campaign.isBulnoilUnlocked(owner) or Forsena.get(owner, "bulnoil") then
		return false
	end
	Forsena.set(owner, "bulnoil", true)
	return true
end

function Campaign.isOuroborosUnlocked(owner)
	return Campaign.isBulnoilUnlocked(owner) and Forsena.get(owner, "bulnoil") == true
end

function Campaign.defeatOuroboros(owner)
	if not Campaign.isOuroborosUnlocked(owner) or Forsena.get(owner, "ouroboros") then
		return false
	end
	Forsena.set(owner, "ouroboros", true)
	Forsena.Story.ending(owner)
	return true
end

function Campaign.activateSanctuary(owner, position)
	Forsena.set(owner, "sanctuary", position.x .. "," .. position.y .. "," .. position.z)
end

-- Clears only Forsena keys of this owner. Characters, items and accounts stay.
function Campaign.reset(owner)
	local keys = { "intro", "schema", "noGain", "sanctuary", "squad", "down1", "down2", "down3", "bulnoil", "ouroboros", "opening", "reveal", "element.branch", "element.rank" }
	for _, kingdom in ipairs(Campaign.KINGDOMS) do
		keys[#keys + 1] = "stone." .. kingdom
		keys[#keys + 1] = "ruler." .. kingdom
		for knight = 1, Campaign.KNIGHTS_PER_KINGDOM do
			keys[#keys + 1] = knightKey(kingdom, knight)
		end
	end
	for list, prefix in pairs({ eliteList = "elite.", rewardList = "reward." }) do
		for id in tostring(Forsena.get(owner, list) or ""):gmatch("[^;]+") do
			keys[#keys + 1] = prefix .. id
		end
		keys[#keys + 1] = list
	end
	for _, key in ipairs(keys) do
		Forsena.set(owner, key, false)
	end
	Forsena.Dungeon.cleanup(owner)
	Forsena.Companions.dismiss(owner)
	updateQuest(owner)
end

-- PLACEHOLDER fates for knights still unbeaten when their kingdom falls.
Campaign.FATES = { "missed", "corrupted", "survivor", "missed", "missed" }

function Campaign.knightFate(owner, kingdom, knight)
	if not Campaign.isFallen(owner, kingdom) or Campaign.knightOutcome(owner, kingdom, knight) then
		return nil
	end
	return Campaign.FATES[knight]
end

function Campaign.describe(owner)
	local lines = { "started: " .. tostring(Campaign.isStarted(owner)), "fallen: " .. Campaign.fallCount(owner) .. " (class tier " .. Campaign.classTier(owner) .. ")" }
	for _, kingdom in ipairs(Campaign.KINGDOMS) do
		lines[#lines + 1] = string.format("%s: knights %d/%d, ruler %s, stone %s", kingdom, Campaign.defeatedKnights(owner, kingdom), Campaign.KNIGHTS_PER_KINGDOM, Campaign.isRulerDefeated(owner, kingdom) and "defeated" or "alive", Campaign.isFallen(owner, kingdom) and "destroyed" or "intact")
		for knight = 1, Campaign.KNIGHTS_PER_KINGDOM do
			local fate = Campaign.knightFate(owner, kingdom, knight)
			if fate then
				lines[#lines + 1] = "  knight " .. knight .. ": " .. fate
			end
		end
	end
	lines[#lines + 1] = "Bulnoil " .. (Campaign.isOuroborosUnlocked(owner) and "defeated" or (Campaign.isBulnoilUnlocked(owner) and "open" or "locked"))
	lines[#lines + 1] = "Ouroboros " .. (Forsena.get(owner, "ouroboros") == true and "defeated" or (Campaign.isOuroborosUnlocked(owner) and "open" or "locked"))
	return table.concat(lines, "\n")
end
