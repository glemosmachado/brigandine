-- GM inspector for the campaign state of an online character.
-- /campaign Name, status | start | knight, 1, 1 | ruler, 1 | stone, 1 | bulnoil | ouroboros | reset, confirm
Forsena.Campaign = Forsena.Campaign or {}

Game.addQuest({
	name = "Project Forsena",
	startStorageId = Forsena.Campaign.QUEST_STORAGE,
	startStorageValue = 1,
	missions = {
		[1] = {
			name = "The Six Stones",
			storageId = Forsena.Campaign.QUEST_STORAGE,
			missionId = 61001,
			startValue = 1,
			endValue = 7,
			states = {
				[1] = "Six Rune Stones bind the curse. Choose a kingdom.",
				[2] = "One stone is broken. Five remain.",
				[3] = "Two stones are broken. Four remain.",
				[4] = "Three stones are broken. Three remain.",
				[5] = "Four stones are broken. Two remain.",
				[6] = "Five stones are broken. One remains.",
				[7] = "All six stones are broken.",
			},
		},
	},
})

local talk = TalkAction("/campaign")

function talk.onSay(player, words, param)
	logCommand(player, words, param)
	local args = {}
	for part in param:gmatch("[^,]+") do
		args[#args + 1] = part:trim()
	end
	local target = args[1] and Player(args[1])
	if not target then
		player:sendCancelMessage("Usage: /campaign Name, status|start|knight,k,n|ruler,k|stone,k|bulnoil|ouroboros|reset,confirm (player online)")
		return true
	end

	local Campaign = Forsena.Campaign
	local action = (args[2] or "status"):lower()
	local kingdom = Campaign.KINGDOMS[tonumber(args[3]) or 0]
	local ok, reason = true, nil
	if action == "start" then
		ok = Campaign.start(target)
	elseif action == "knight" then
		ok, reason = Campaign.defeatKnight(target, kingdom, tonumber(args[4]), "death")
	elseif action == "ruler" then
		ok, reason = Campaign.defeatRuler(target, kingdom)
	elseif action == "stone" then
		ok, reason = Campaign.destroyStone(target, kingdom)
	elseif action == "bulnoil" then
		ok = Campaign.defeatBulnoil(target)
	elseif action == "ouroboros" then
		ok = Campaign.defeatOuroboros(target)
	elseif action == "reset" then
		if args[3] ~= "confirm" then
			player:sendCancelMessage("This erases the campaign of " .. target:getName() .. ". Add: reset, confirm")
			return true
		end
		Campaign.reset(target)
	end
	player:showTextDialog(1949, target:getName() .. "\n" .. (ok and "" or "Refused: " .. (reason or "not allowed now") .. "\n") .. Campaign.describe(target))
	return true
end

talk:separator(" ")
talk:groupType("god")
talk:register()
