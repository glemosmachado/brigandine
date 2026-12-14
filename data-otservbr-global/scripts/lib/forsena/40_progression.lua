-- Milestones, companion unlocks, element tree and sanctuaries.
-- Everything numeric here is a PLACEHOLDER (see docs/development/open-decisions.md).
Forsena = Forsena or {}

local function countClaims(owner, prefix)
	local count = 0
	for id in tostring(Forsena.get(owner, "rewardList") or ""):gmatch("[^;]+") do
		if id:sub(1, #prefix) == prefix then
			count = count + 1
		end
	end
	return count
end

-- Milestones: one point each, once. No budget or cap is decided yet.
function Forsena.awardMilestone(owner, id)
	return Forsena.claim(owner, "milestone." .. id)
end

function Forsena.pointsEarned(owner)
	return countClaims(owner, "milestone.")
end

-- Stable unlock IDs. Which creature an ID stands for is not decided.
function Forsena.unlockCompanion(owner, id)
	return Forsena.claim(owner, "companion." .. id)
end

function Forsena.companionsUnlocked(owner)
	return countClaims(owner, "companion.")
end

-- Element tree -----------------------------------------------------------------
-- One active branch, ranks bought in order. Ranks have no combat effect yet.
local Elements = {}
Forsena.Elements = Elements
Elements.BRANCHES = {
	fire = COMBAT_FIREDAMAGE,
	water = COMBAT_ICEDAMAGE,
	wind = COMBAT_ENERGYDAMAGE,
	earth = COMBAT_EARTHDAMAGE,
	light = COMBAT_HOLYDAMAGE,
	dark = COMBAT_DEATHDAMAGE,
}
Elements.MAX_RANK = 3
Elements.RESPEC_GOLD = 100

function Elements.branch(owner)
	local branch = Forsena.get(owner, "element.branch")
	return Elements.BRANCHES[branch or ""] and branch or nil
end

function Elements.rank(owner)
	return tonumber(Forsena.get(owner, "element.rank")) or 0
end

function Elements.available(owner)
	return Forsena.pointsEarned(owner) - Elements.rank(owner)
end

function Elements.learn(owner, branch)
	if not Elements.BRANCHES[branch] then
		return false, "unknown branch"
	end
	local active = Elements.branch(owner)
	if active and active ~= branch then
		return false, "respec to change branch"
	end
	if Elements.rank(owner) >= Elements.MAX_RANK then
		return false, "branch complete"
	end
	if Elements.available(owner) < 1 then
		return false, "no points"
	end
	Forsena.set(owner, "element.branch", branch)
	Forsena.set(owner, "element.rank", Elements.rank(owner) + 1)
	return true
end

-- Refunds every point. Players pay gold; test fixtures have none to pay.
function Elements.respec(owner)
	if not Elements.branch(owner) then
		return false, "nothing to reset"
	end
	if not Forsena.canManageSquad(owner) then
		return false, "not during combat"
	end
	local player = owner:getPlayer()
	if player and not player:removeMoney(Elements.RESPEC_GOLD) then
		return false, "not enough gold"
	end
	Forsena.set(owner, "element.branch", false)
	Forsena.set(owner, "element.rank", 0)
	return true
end

-- Sanctuaries -------------------------------------------------------------------
Forsena.sanctuaries = {
	home = Position(32112, 32112, 7),
	gate = Position(32106, 32106, 7),
}

function Forsena.useSanctuary(owner, id)
	local position = Forsena.sanctuaries[id]
	if not position or not Forsena.canManageSquad(owner) then
		return false
	end
	Forsena.set(owner, "sanctuary", position.x .. "," .. position.y .. "," .. position.z)
	Forsena.Companions.revive(owner)
	return true
end

-- PLACEHOLDER effect: +5% per rank on damage of the branch's own element, added
-- on top so that other damage is never reduced.
Elements.BONUS_PER_RANK = 0.05

function Elements.modify(attacker, damage, combatType)
	local branch = attacker and Elements.branch(attacker)
	if not branch or Elements.BRANCHES[branch] ~= combatType then
		return damage
	end
	-- incoming damage is negative
	return damage - math.floor(math.abs(damage) * Elements.rank(attacker) * Elements.BONUS_PER_RANK)
end

-- A sanctuary object: you wake where you stood when you used it. Refused in combat.
Forsena.SHRINE_ID = 10225
Forsena.SHRINE_AID = 61003

function Forsena.activateShrine(owner)
	if not Forsena.canManageSquad(owner) then
		return false
	end
	local position = owner:getPosition()
	Forsena.set(owner, "sanctuary", position.x .. "," .. position.y .. "," .. position.z)
	Forsena.Companions.revive(owner)
	return true
end
