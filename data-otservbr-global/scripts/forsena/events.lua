local companionDeath = CreatureEvent("ForsenaCompanionDeath")
function companionDeath.onDeath(creature)
	Forsena.Companions.markDown(creature:getId())
	return true
end
companionDeath:register()

local companionCombat = CreatureEvent("ForsenaCompanionCombat")
function companionCombat.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType)
	local entry = Forsena.Companions.entry(creature:getId())
	local owner = entry and Creature(entry.owner)
	if owner and attacker then
		Forsena.markCombat(owner)
	end
	primaryDamage = Forsena.Dungeon.scaleDamage(attacker, primaryDamage, primaryType)
	secondaryDamage = Forsena.Dungeon.scaleDamage(attacker, secondaryDamage, secondaryType)
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
companionCombat:register()

local surrender = CreatureEvent("ForsenaSurrender")
function surrender.onPrepareDeath(creature, killer)
	return not Forsena.interceptSurrender(creature, killer)
end
surrender:register()

local surrenderGuard = CreatureEvent("ForsenaSurrenderGuard")
function surrenderGuard.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType)
	if Forsena.isResolved(creature:getId()) then
		return 0, primaryType, 0, secondaryType
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
surrenderGuard:register()

local royalBond = CreatureEvent("ForsenaRoyalBond")
function royalBond.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType)
	if primaryType ~= COMBAT_HEALING and Forsena.livingGuards(creature) > 0 then
		creature:getPosition():sendMagicEffect(CONST_ME_BLOCKHIT)
		return 0, primaryType, 0, secondaryType
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
royalBond:register()

-- Player events. Both do nothing until the player turns the checkpoint spike on.
local checkpoint = CreatureEvent("ForsenaCheckpoint")
function checkpoint.onPrepareDeath(player)
	if Forsena.get(player, "checkpoint") then
		return not Forsena.interceptDeath(player)
	end
	return true
end
checkpoint:register()

local playerCombat = CreatureEvent("ForsenaPlayerCombat")
function playerCombat.onHealthChange(player, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType)
	if attacker and primaryType ~= COMBAT_HEALING then
		Forsena.markCombat(player)
	end
	primaryDamage = Forsena.Dungeon.scaleDamage(attacker, primaryDamage, primaryType)
	secondaryDamage = Forsena.Dungeon.scaleDamage(attacker, secondaryDamage, secondaryType)
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
playerCombat:register()

local login = CreatureEvent("ForsenaLogin")
function login.onLogin(player)
	if Forsena.SPIKES_ENABLED then
		player:registerEvent("ForsenaCheckpoint")
		player:registerEvent("ForsenaPlayerCombat")
		Forsena.Dungeon.cleanup(player) -- left over after a death
		Forsena.Companions.restore(player)
	end
	return true
end
login:register()

local surrenderedRestore = GlobalEvent("ForsenaRestoreSurrendered")
function surrenderedRestore.onStartup()
	Forsena.restoreSurrendered()
	return true
end
surrenderedRestore:register()

local eliteDeath = CreatureEvent("ForsenaEliteDeath")
function eliteDeath.onDeath(creature)
	Forsena.Dungeon.eliteDied(creature:getId())
	return true
end
eliteDeath:register()

local elementBonus = CreatureEvent("ForsenaElementBonus")
function elementBonus.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType)
	primaryDamage = Forsena.Elements.modify(attacker, primaryDamage, primaryType)
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
elementBonus:register()

local logout = CreatureEvent("ForsenaLogout")
function logout.onLogout(player)
	Forsena.Dungeon.cleanup(player)
	return true
end
logout:register()

local stone = Action()
local function breakStone(player, position)
	if Forsena.Dungeon.useStone(player, position) then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The Rune Stone breaks. The kingdom falls.")
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Nothing happens.")
	end
end

function stone.onUse(player, item)
	local position = item:getPosition()
	local unbeaten = Forsena.Dungeon.unbeatenKnights(player)
	if unbeaten == 0 then
		breakStone(player, position)
		return true
	end
	local window = ModalWindow({
		title = "Rune Stone",
		message = unbeaten .. " knights of this kingdom are unbeaten. Breaking the stone loses them for good.",
	})
	window:addButton("Break", function(who)
		breakStone(who, position)
	end)
	window:addButton("Cancel")
	window:setDefaultEnterButton(1)
	window:setDefaultEscapeButton(1)
	window:sendToPlayer(player)
	return true
end
stone:aid(Forsena.Dungeon.STONE_AID)
stone:register()

local shrine = Action()
function shrine.onUse(player)
	if Forsena.activateShrine(player) then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Sanctuary activated. Your companions may return.")
		Forsena.Companions.restore(player)
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Not during combat.")
	end
	return true
end
shrine:aid(Forsena.SHRINE_AID)
shrine:register()
