-- Temporary Phase 1 test creatures. Not content.
local function define(name, spec)
	local mType = Game.createMonsterType(name)
	local monster = {
		description = name:lower(),
		experience = 0,
		outfit = { lookType = spec.lookType, lookHead = 20, lookBody = 30, lookLegs = 40, lookFeet = 50 },
		health = spec.health,
		maxHealth = spec.health,
		race = "blood",
		corpse = 0,
		speed = spec.speed or 200,
		changeTarget = { interval = 4000, chance = 10 },
		flags = {
			summonable = false,
			attackable = true,
			hostile = spec.hostile or false,
			familiar = spec.familiar or false,
			convinceable = false,
			pushable = false,
			canPushCreatures = true,
			targetDistance = spec.distance or 1,
			runHealth = 0,
		},
		light = { level = 0, color = 0 },
		attacks = { { name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -spec.melee } },
		defenses = { defense = 10, armor = 10 },
		elements = {},
		immunities = {},
		loot = {},
		events = spec.events,
	}
	if spec.ranged then
		table.insert(monster.attacks, { name = "combat", interval = 2000, chance = 80, type = COMBAT_FIREDAMAGE, minDamage = -math.floor(spec.ranged * 2 / 3), maxDamage = -spec.ranged, range = 6, shootEffect = CONST_ANI_FIRE, target = true })
	end
	if spec.heal then
		local elapsed = 0
		mType.onThink = function(healer, interval)
			elapsed = elapsed + interval
			if elapsed < 2000 then
				return
			end
			elapsed = 0
			local owner = healer:getMaster()
			if not owner then
				return
			end
			local target, lowest = nil, 1
			local group = { owner }
			for _, summon in ipairs(owner:getSummons()) do
				group[#group + 1] = summon
			end
			for _, member in ipairs(group) do
				local fraction = member:getHealth() / member:getMaxHealth()
				if fraction < lowest then
					target, lowest = member, fraction
				end
			end
			if target then
				target:addHealth(spec.heal)
				target:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
			end
		end
	end
	mType:register(monster)
end

for role, base in pairs(Forsena.Companions.roles) do
	for rank, power in ipairs(Forsena.Companions.RANK_MULTIPLIER) do
		define(Forsena.Companions.typeName(role, rank), {
			health = math.floor(base.health * power),
			speed = base.speed,
			distance = base.distance,
			lookType = base.lookType,
			melee = math.floor(base.melee * power),
			ranged = base.ranged and math.floor(base.ranged * power),
			heal = base.heal and math.floor(base.heal * power),
			familiar = true, -- teleports back to its owner when out of range
		})
	end
end

define("Forsena Test Enemy", { health = 600, lookType = 131, melee = 30, hostile = true, events = { "ForsenaElementBonus" } })
define("Forsena Test Knight", { health = 500, lookType = 128, melee = 30, hostile = true, events = { "ForsenaSurrender", "ForsenaSurrenderGuard" } })
define("Forsena Test Duelist", { health = 500, lookType = 129, melee = 30, hostile = true }) -- fights to the death
define("Forsena Test Ruler", { health = 800, lookType = 133, melee = 30, hostile = true, events = { "ForsenaRoyalBond" } })

define("Forsena Test Bulnoil", { health = 1500, lookType = 201, melee = 50, hostile = true })
define("Forsena Test Ouroboros", { health = 2500, lookType = 39, melee = 60, hostile = true })
