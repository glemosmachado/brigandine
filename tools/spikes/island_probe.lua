-- Checks docs/make_island_map.ps1: run.ps1 -Map island -Probe island_probe.lua
local function at(x, y, z) return Position(32096 + x, 32096 + y, z or 7) end
local function walk(x, y, z)
	local t = Tile(at(x, y, z))
	if not t or not t:getGround() then return "none" end
	return t:hasProperty(CONST_PROP_BLOCKSOLID) and "blocked" or "open"
end
local e = GlobalEvent("IslandProbe")
function e.onStartup()
	addEvent(function()
		local function check(n, got, want) logger.info("PROBE {} {} {}", got == want and "PASS" or "FAIL", n, tostring(got)) end
		check("temple", walk(16, 16), "open")
		check("sea", walk(1, 1), "blocked")
		local shore, stuck = 0, 0
		for x = 0, 31 do for y = 0, 31 do
			local t = Tile(at(x, y))
			for _, it in ipairs(t:getItems() or {}) do
				if it:getId() >= 4633 and it:getId() <= 4644 then
					shore = shore + 1
					if walk(x, y) ~= "blocked" then stuck = stuck + 1 logger.info("PROBE INFO open shore {},{} {}", x, y, it:getId()) end
					break
				end
			end
		end end
		logger.info("PROBE INFO shore tiles {}", shore)
		check("shoreBlocked", shore > 0 and stuck == 0, true)
		check("roof", walk(11, 8, 5), "open")
		check("wall", walk(8, 8), "blocked")
		check("door", walk(11, 11), "blocked")
		check("insideHouse", walk(11, 9), "open")
		check("path", walk(11, 14), "open")
		check("fence", walk(19, 14), "blocked")
		check("gate", walk(19, 16), "open")
		check("fieldAisle", walk(22, 13), "open")
		check("stairsUp", Tile(at(9, 8)):hasFlag(TILESTATE_FLOORCHANGE_NORTH), true)
		check("landingUp", walk(9, 7, 6), "open")
		check("stairsDown", Tile(at(9, 8, 6)):hasFlag(TILESTATE_FLOORCHANGE_DOWN), true)
		check("landingDown", walk(9, 9, 7), "open")
		for _, p in ipairs({ { 12, 8, 7 }, { 11, 7, 6 }, { 16, 9, 7 }, { 22, 14, 7 } }) do
			local names = {}
			for _, it in ipairs(Tile(at(p[1], p[2], p[3])):getItems() or {}) do names[#names + 1] = it:getName() end
			logger.info("PROBE INFO {},{},{} {}", p[1], p[2], p[3], table.concat(names, ";"))
		end
		logger.info("PROBE DONE")
	end, 4000)
	return true
end
e:register()
