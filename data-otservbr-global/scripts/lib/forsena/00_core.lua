-- Project Forsena, Phase 1 spikes. See docs/development/phase-01-technical-spikes.md.
Forsena = Forsena or {}

-- Turns the !forsena test commands on. Remove the spikes before release.
Forsena.SPIKES_ENABLED = true
Forsena.COMBAT_DELAY = 10 -- seconds without squad combat before squad management

local memory = {}

-- Stable key for an owner: players by guid, other creatures (test fixtures) by id.
function Forsena.ownerKey(owner)
	local player = owner:getPlayer()
	if player then
		return "p" .. player:getGuid()
	end
	return "c" .. owner:getId()
end

-- Players persist in their KV store; fixtures live in memory only.
function Forsena.get(owner, name)
	local player = owner:getPlayer()
	if player then
		return player:kv():scoped("forsena"):get(name)
	end
	return (memory[Forsena.ownerKey(owner)] or {})[name]
end

function Forsena.set(owner, name, value)
	local player = owner:getPlayer()
	if player then
		player:kv():scoped("forsena"):set(name, value)
		return
	end
	local key = Forsena.ownerKey(owner)
	memory[key] = memory[key] or {}
	memory[key][name] = value
end

-- One-time grant. Returns true only the first time.
function Forsena.claim(owner, reward)
	if Forsena.get(owner, "reward." .. reward) then
		return false
	end
	Forsena.set(owner, "reward." .. reward, true)
	Forsena.set(owner, "rewardList", (Forsena.get(owner, "rewardList") or "") .. reward .. ";")
	return true
end

local lastCombat = {}

function Forsena.markCombat(owner)
	lastCombat[Forsena.ownerKey(owner)] = os.time()
end

function Forsena.canManageSquad(owner)
	return os.time() - (lastCombat[Forsena.ownerKey(owner)] or 0) >= Forsena.COMBAT_DELAY
end
