-- In-game test commands for the Phase 1 spikes: !forsena help
local ITEM_WALL = 1112

local function near(player, dx, dy)
	local position = player:getPosition()
	return Position(position.x + dx, position.y + dy, position.z)
end

local fixtures = {}

local function fixture(name, position)
	local monster = Game.createMonster(name, position, true, true)
	if monster then
		fixtures[#fixtures + 1] = monster:getId()
	end
	return monster
end

local commands = {}

function commands.help(player)
	player:showTextDialog(1949, "!forsena squad front damage support\n!forsena dismiss | recall | status | revive\n!forsena dummy [1-8] | knight | bond | clear\n!forsena checkpoint on|off|here\n!forsena outfit head body legs feet [looktype]\n!forsena dungeon [2-6|leave] | finale | element [fire|water|wind|earth|light|dark|respec] | tree | merchant | shrine\n!forsena sanctuary home|gate | intro\n!forsena modal | quest | corridor\n!forsena xp off|on\n!forsena item")
end

function commands.squad(player, args)
	if not Forsena.canManageSquad(player) then
		return "Wait " .. Forsena.COMBAT_DELAY .. " seconds after combat."
	end
	local roles = {}
	for i = 2, #args do
		roles[#roles + 1] = args[i]
	end
	return "Companions summoned: " .. Forsena.Companions.summon(player, roles)
end

function commands.dismiss(player)
	Forsena.Companions.dismiss(player)
	Forsena.set(player, "squad", "")
	return "Squad dismissed."
end

function commands.recall(player)
	return "Recalled: " .. Forsena.Companions.recall(player)
end

function commands.revive(player)
	if not Forsena.canManageSquad(player) then
		return "Not during combat."
	end
	Forsena.Companions.revive(player)
	return "Sanctuary: restored " .. Forsena.Companions.restore(player)
end

function commands.status(player)
	local members = Forsena.Companions.members(player)
	local lines = {}
	for slot, role in ipairs(Forsena.Companions.savedRoles(player)) do
		local creature = members[slot]
		local state = creature and (creature:getHealth() .. "/" .. creature:getMaxHealth()) or (Forsena.Companions.isDown(player, slot) and "down" or "absent")
		lines[#lines + 1] = slot .. " " .. role .. ": " .. state
	end
	return #lines > 0 and table.concat(lines, ", ") or "No squad."
end

function commands.dummy(player, args)
	local wanted = math.min(tonumber(args[2]) or 1, 8)
	local spawned = 0
	for i = 1, wanted do
		if fixture("Forsena Test Enemy", near(player, 3, (i % 5) - 2)) then
			spawned = spawned + 1
		end
	end
	return "Enemies spawned: " .. spawned
end

function commands.knight(player)
	local knight = fixture("Forsena Test Knight", near(player, 3, 0))
	return knight and "Knight spawned." or "No room."
end

function commands.bond(player)
	local ruler = Forsena.startEncounter(player, near(player, 4, 0), { near(player, 4, -2), near(player, 4, 2) })
	return ruler and "Ruler bound to 2 guards. Being defeated resets it." or "No room."
end

function commands.merchant(player)
	local npc = Game.createNpc("Forsena Merchant", near(player, 2, 0), true, true)
	if not npc then
		return "No room."
	end
	fixtures[#fixtures + 1] = npc:getId()
	return "Say hi, then trade. !forsena clear removes the merchant."
end

local shrines = {}

function commands.shrine(player)
	local position = near(player, 1, 0)
	local shrine = Game.createItem(Forsena.SHRINE_ID, 1, position)
	if not shrine then
		return "No room."
	end
	shrine:setActionId(Forsena.SHRINE_AID)
	shrines[#shrines + 1] = position
	return "Use the shrine to set your return point. !forsena clear removes it."
end

function commands.clear(player)
	for _, position in ipairs(shrines) do
		local tile = Tile(position)
		local shrine = tile and tile:getItemById(Forsena.SHRINE_ID)
		if shrine then
			shrine:remove()
		end
	end
	shrines = {}
	Forsena.removeEncounter(player)
	Forsena.Dungeon.cleanup(player)
	Forsena.forgetSurrendered()
	for _, id in ipairs(fixtures) do
		local creature = Creature(id)
		if creature then
			creature:remove()
		end
	end
	fixtures = {}
	return "Fixtures removed."
end

function commands.checkpoint(player, args)
	if args[2] == "here" then
		local p = player:getPosition()
		Forsena.set(player, "sanctuary", p.x .. "," .. p.y .. "," .. p.z)
		return "Sanctuary set."
	end
	Forsena.set(player, "checkpoint", args[2] == "on")
	return "Checkpoint recovery " .. (args[2] == "on" and "on." or "off.")
end

function commands.outfit(player, args)
	local outfit = { lookType = tonumber(args[6]) or 128, lookHead = tonumber(args[2]) or 94, lookBody = tonumber(args[3]) or 0, lookLegs = tonumber(args[4]) or 114, lookFeet = tonumber(args[5]) or 132 }
	local monster = fixture("Forsena Test Knight", near(player, 2, -1))
	local npc = Game.createNpc("Forsena Palette Npc", near(player, 2, 1), true, true)
	if not monster or not npc then
		return "No room."
	end
	fixtures[#fixtures + 1] = npc:getId()
	monster:setOutfit(outfit)
	npc:setOutfit(outfit)
	return "Monster north, NPC south. Compare head, body, legs, feet, then !forsena clear."
end

function commands.dungeon(player, args)
	if not Forsena.canManageSquad(player) then
		return "Not during combat."
	end
	if args[2] == "leave" then
		return Forsena.Dungeon.leave(player) and "Left the dungeon." or "Not in a dungeon."
	end
	local n = tonumber(args[2])
	local ok, reason = Forsena.Dungeon.enter(player, (n and n > 1) and "kingdom" .. n or "test")
	return ok and "Dungeon spawned to the east. Clear both elites." or reason
end

function commands.finale(player)
	if not Forsena.canManageSquad(player) then
		return "Not during combat."
	end
	local ok, result = Forsena.Dungeon.finale(player)
	return ok and result .. " waits to the east." or result
end

function commands.intro(player)
	local Story = Forsena.Story
	local step = Story.nextStep(player)
	if not step then
		return "The opening is finished."
	end
	Story.advance(player, step)
	return "Step " .. Story.openingDone(player) .. "/" .. #Story.OPENING .. " (" .. step .. ")"
end

function commands.tree(player)
	local Elements = Forsena.Elements
	local window = ModalWindow({
		title = "Element tree (test)",
		message = "Branch " .. (Elements.branch(player) or "none") .. ", rank " .. Elements.rank(player) .. "/" .. Elements.MAX_RANK .. ", free points " .. Elements.available(player),
	})
	for _, name in ipairs({ "fire", "water", "wind", "earth", "light", "dark", "respec" }) do
		window:addChoice(name == "respec" and "respec (" .. Elements.RESPEC_GOLD .. " gold)" or name, function(who, button)
			if button.name ~= "Select" then
				return true
			end
			local ok, reason
			if name == "respec" then
				ok, reason = Elements.respec(who)
			else
				ok, reason = Elements.learn(who, name)
			end
			who:sendTextMessage(MESSAGE_EVENT_ADVANCE, ok and "Done. Free points " .. Elements.available(who) or "Refused: " .. reason)
			return true
		end)
	end
	window:addButton("Select")
	window:addButton("Close")
	window:setDefaultEnterButton(0)
	window:setDefaultEscapeButton(1)
	window:sendToPlayer(player)
end

function commands.element(player, args)
	local Elements = Forsena.Elements
	local ok, reason
	if args[2] == "respec" then
		ok, reason = Elements.respec(player)
	elseif args[2] then
		ok, reason = Elements.learn(player, args[2])
	end
	local state = "Branch " .. (Elements.branch(player) or "none") .. ", rank " .. Elements.rank(player) .. ", free points " .. Elements.available(player) .. ", companions unlocked " .. Forsena.companionsUnlocked(player)
	return (ok == false and ("Refused: " .. reason .. ". ") or "") .. state
end

function commands.sanctuary(player, args)
	return Forsena.useSanctuary(player, args[2] or "home") and "Sanctuary activated." or "Use home or gate, and not during combat."
end

function commands.xp(player, args)
	Forsena.set(player, "noGain", args[2] == "off")
	return "Experience and skill gain " .. (args[2] == "off" and "off." or "on.")
end

-- Task 1.5: does the client show per-item attributes?
function commands.item(player)
	local item = player:addItem(3264, 1)
	if not item then
		return "No room."
	end
	item:setAttribute(ITEM_ATTRIBUTE_NAME, "Forsena test blade")
	item:setAttribute(ITEM_ATTRIBUTE_ATTACK, 61)
	item:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Attribute probe.")
	return "Look at the sword in your inventory."
end

function commands.modal(player)
	local window = ModalWindow({ title = "Squad (test)", message = "Choose a squad" })
	for _, squad in ipairs({ "front,damage,support", "damage,damage,damage", "front,front,support" }) do
		window:addChoice(squad, function(who, button)
			if button.name == "Select" then
				local roles = {}
				for role in squad:gmatch("[^,]+") do
					roles[#roles + 1] = role
				end
				who:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Summoned " .. Forsena.Companions.summon(who, roles))
			end
			return true
		end)
	end
	window:addButton("Select")
	window:addButton("Close")
	window:setDefaultEnterButton(0)
	window:setDefaultEscapeButton(1)
	window:sendToPlayer(player)
end

function commands.quest(player)
	local step = math.min(math.max(player:getStorageValue(Forsena.QUEST_STORAGE), 0) + 1, 3)
	player:setStorageValue(Forsena.QUEST_STORAGE, step)
	return "Quest step " .. step .. ". Open the quest log."
end

function commands.corridor(player)
	local count = 0
	for dx = 2, 8 do
		for _, dy in ipairs({ -2, 3 }) do
			if Game.createItem(ITEM_WALL, 1, near(player, dx, dy)) then
				count = count + 1
			end
		end
	end
	return "Built a four-tile corridor to the east (" .. count .. " walls). Restart the server to remove."
end

local talk = TalkAction("!forsena")

function talk.onSay(player, words, param)
	if not Forsena.SPIKES_ENABLED then
		return true
	end
	local args = {}
	for word in param:lower():gmatch("%S+") do
		args[#args + 1] = word
	end
	local command = commands[args[1] or "help"] or commands.help
	local reply = command(player, args)
	if reply then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, reply)
	end
	return true
end

talk:separator(" ")
talk:groupType("normal")
talk:register()
