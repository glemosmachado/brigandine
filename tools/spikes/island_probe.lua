-- Checks docs/make_island_map.ps1: run.ps1 -Map island -Probe island_probe.lua
local function at(x, y, z) return Position(32088 + x, 32088 + y, z or 7) end
local function walk(x, y, z)
	local t = Tile(at(x, y, z))
	if not t or not t:getGround() then return "none" end
	return t:hasProperty(CONST_PROP_BLOCKSOLID) and "blocked" or "open"
end

-- 20,25 and 17,27 are the barn doors (road side and pen side).
local doors = { ["16,17"] = true, ["50,14"] = true, ["61,14"] = true, ["69,16"] = true, ["51,23"] = true,
	["20,25"] = true, ["17,27"] = true }

-- Can a player walk from the temple to this spot on the ground floor?
local function reachable(tx, ty)
	local seen, queue = { ["24,24"] = true }, { { 24, 24 } }
	local i = 1
	while queue[i] do
		local x, y = queue[i][1], queue[i][2]
		i = i + 1
		if x == tx and y == ty then return true end
		for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
			local a, b = x + d[1], y + d[2]
			local key = a .. "," .. b
			if not seen[key] and a >= 0 and b >= 0 and a < 80 and b < 48 and (walk(a, b) == "open" or doors[key]) then
				seen[key] = true
				queue[#queue + 1] = { a, b }
			end
		end
	end
	return false
end

local e = GlobalEvent("IslandProbe")
function e.onStartup()
	addEvent(function()
		local function check(n, got, want) logger.info("PROBE {} {} {}", got == want and "PASS" or "FAIL", n, tostring(got)) end
		local town = Town(1)
		local temple = town and town:getTemplePosition()
		check("town", town and string.format("%s %d,%d,%d", town:getName(), temple.x, temple.y, temple.z), "Test Island 32112,32112,7")
		check("temple", walk(24, 24), "open")
		check("sea", walk(1, 1), "blocked")
		for key in pairs(doors) do
			local x, y = key:match("(%d+),(%d+)")
			check("door " .. key, walk(tonumber(x), tonumber(y)), "blocked")
		end
		for n, p in pairs({ kitchen = { 20, 12 }, stairs = { 13, 13 }, wheatField = { 34, 24 }, animalPen = { 11, 25 },
			orchard = { 30, 12 }, barn = { 20, 28 }, beach = { 24, 39 }, ruin = { 24, 6 }, square = { 58, 18 }, tavern = { 50, 11 },
			shop = { 61, 11 }, scholar = { 69, 14 }, smithy = { 51, 25 }, dockEnd = { 58, 45 } }) do
			check(n, reachable(p[1], p[2]), true)
		end
		local described = 0
		for _, detail in ipairs(ForsenaIslandDetails) do
			local x, y, z, id, text = unpack(detail)
			local tile = Tile(Position(x, y, z))
			local item = tile and tile:getItemById(id)
			if item and item:getAttribute(ITEM_ATTRIBUTE_DESCRIPTION) == text then described = described + 1 end
		end
		check("describedDetails", described, #ForsenaIslandDetails)
		check("penGap", walk(10, 29), "open")
		check("shrine", reachable(56, 32), true)
		check("penFence", walk(7, 25), "blocked")
		check("stairsUp", Tile(at(13, 12)):hasFlag(TILESTATE_FLOORCHANGE_NORTH), true)
		check("landingUp", walk(13, 11, 6), "open")
		check("stairsDown", Tile(at(13, 12, 6)):hasFlag(TILESTATE_FLOORCHANGE_DOWN), true)
		check("landingDown", walk(13, 13), "open")
		check("childRoomDoorway", walk(17, 14, 6), "open")
		local counts = {}
		for _, c in ipairs(Game.getSpectators(at(40, 24), false, false, 42, 42, 30, 30)) do
			counts[c:getName()] = (counts[c:getName()] or 0) + 1
		end
		for name, want in pairs({ ["Farm Chicken"] = 3, ["Farm Pig"] = 1, ["Farm Sheep"] = 2, ["Farm Dog"] = 1,
			["Farm Cat"] = 1, ["Farm Seagull"] = 2, Wren = 1, Tomi = 1, Hobb = 1, ["Forsena Merchant"] = 1,
			Brann = 1, Oren = 1, Ada = 1 }) do
			check(name, counts[name] or 0, want)
		end
		-- Continent (world/custom/forsena-continent.otbm): Esgares capital and a Caerleon peak.
		local function ground(x, y, z) local t = Tile(Position(x, y, z)) return t and t:getGround() and t:getGround():getId() or 0 end
		check("esgaresCapital", ground(31243, 31201, 7) ~= 0, true)
		check("caerleonPeak", ground(31245, 31349, 6), 1128)
		-- Leonia: castle stairs from the guard room to the royal floor, the cellar and the crypt.
		check("leoniaStairsUp", Tile(Position(31358, 31201, 7)):hasFlag(TILESTATE_FLOORCHANGE_NORTH), true)
		check("leoniaStairsTop", Tile(Position(31358, 31201, 6)):hasFlag(TILESTATE_FLOORCHANGE_DOWN), true)
		check("leoniaCellar", Tile(Position(31380, 31201, 7)):hasFlag(TILESTATE_FLOORCHANGE_DOWN), true)
		check("leoniaCrypt", ground(31370, 31200, 10) ~= 0, true)
		check("leoniaKeepTerrace", ground(31364, 31195, 4) ~= 0, true)
		-- Leonia's farmyard animals (spawned from forsena-continent-monster.xml).
		local farm = {}
		for _, c in ipairs(Game.getSpectators(Position(31361, 31262, 7), false, false, 8, 8, 12, 12)) do
			farm[c:getName()] = (farm[c:getName()] or 0) + 1
		end
		check("leoniaFarmSheep", farm["Farm Sheep"] or 0, 3)
		check("leoniaFarmChicken", farm["Farm Chicken"] or 0, 3)
		-- The pilgrims' maze east of the walls: its three hedge arches can be walked through.
		for i, y in ipairs({ 31223, 31211, 31219 }) do
			local t = Tile(Position(31408, y, 7))
			check("leoniaMazeArch" .. i, t ~= nil and not t:hasProperty(CONST_PROP_BLOCKSOLID), true)
		end
		-- Doors are the plain closed ones (1672), not the locked variant (1671): the
		-- vintner's street door and the training hall's.
		for name, p in pairs({ leoniaVintnerDoor = Position(31361, 31236, 7), leoniaGymDoor = Position(31407, 31237, 7) }) do
			local t = Tile(p)
			check(name, t ~= nil and t:getItemById(1672) ~= nil and t:getItemById(1671) == nil, true)
		end
		-- The training hall's four sparring machines.
		local trainers = 0
		for _, c in ipairs(Game.getSpectators(Position(31407, 31241, 7), false, false, 5, 5, 4, 4)) do
			if c:getName() == "Training Machine" then trainers = trainers + 1 end
		end
		check("leoniaGymTrainers", trainers, 4)
for name, d in pairs({ leoniaPostDoor = { Position(31328, 31236, 7), 1672 }, leoniaStableDoor = { Position(31325, 31224, 7), 6252 }, leoniaPaddockGate = { Position(31328, 31230, 7), 2179 }, leoniaMailbox = { Position(31326, 31235, 7), 3501 }, leoniaSmithyAnvil = { Position(31335, 31240, 7), 3458 }, leoniaSmithyDoor = { Position(31335, 31237, 7), 1672 }, leoniaMillstone = { Position(31331, 31249, 7), 1943 }, leoniaMillDoor = { Position(31336, 31252, 7), 6249 }, leoniaWheatGate = { Position(31340, 31252, 7), 2177 } }) do
	local t = Tile(d[1])
	check(name, t ~= nil and t:getItemById(d[2]) ~= nil, true)
end
local horses = 0
for _, c in ipairs(Game.getSpectators(Position(31331, 31226, 7), false, false, 8, 8, 8, 8)) do
	if c:getName():find("Stable Horse") then horses = horses + 1 end
end
check("leoniaStableHorses", horses, 3)
		logger.info("PROBE DONE")	end, 4000)
	return true
end
e:register()
