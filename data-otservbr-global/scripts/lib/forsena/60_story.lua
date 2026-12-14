-- Story order with PLACEHOLDER text only: no names, dialogue or places are canon.
local Campaign = Forsena.Campaign
local Story = {}
Forsena.Story = Story

-- Opening quest (Phase 5). Steps can only happen once, in this order.
Story.OPENING = {
	{ id = "visit", text = "[placeholder] You visit a neighbouring kingdom." },
	{ id = "return", text = "[placeholder] You return home." },
	{ id = "traveler", text = "[placeholder] A traveler asks for shelter." },
	{ id = "relic", text = "[placeholder] You touch the relic. The curse takes hold and the traveler is gone." },
	{ id = "scholar", text = "[placeholder] The scholar examines you in private and names a cure." },
}
-- Phase 8: the scholar must reveal the truth before the last stone can fall.
Story.REVEAL_AT = 5

local function tell(owner, text)
	local player = owner:getPlayer()
	if player then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, text)
	end
end

function Story.openingDone(owner)
	return tonumber(Forsena.get(owner, "opening")) or 0
end

function Story.nextStep(owner)
	local step = Story.OPENING[Story.openingDone(owner) + 1]
	return step and step.id or nil
end

-- Returns false with the expected step when called out of order.
function Story.advance(owner, id)
	local done = Story.openingDone(owner)
	local step = Story.OPENING[done + 1]
	if not step or step.id ~= id then
		return false, step and step.id or "finished"
	end
	Forsena.set(owner, "opening", done + 1)
	tell(owner, step.text)
	if done + 1 == #Story.OPENING then
		Campaign.start(owner)
	end
	return true
end

function Story.isRevealed(owner)
	return Forsena.get(owner, "reveal") == true
end

-- Runs from reconcile() too, so it must only speak once.
Campaign.onFall("scholarReveal", function(owner)
	if not Story.isRevealed(owner) and Campaign.fallCount(owner) >= Story.REVEAL_AT then
		Forsena.set(owner, "reveal", true)
		tell(owner, "[placeholder] The scholar reveals that the scriptures were altered: the stones were a seal.")
	end
end)

function Story.ending(owner)
	tell(owner, "[placeholder] The voices stop. You keep what you have and go home.")
end
