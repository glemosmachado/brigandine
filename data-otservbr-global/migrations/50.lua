function onUpdateDatabase()
	logger.info("Updating database to version 50 (fix: player_deaths.participants, written by creaturescripts/player/death.lua)")

	local existing = db.storeQuery("SHOW COLUMNS FROM `player_deaths` LIKE 'participants'")
	if existing ~= false then
		Result.free(existing)
		return true
	end

	db.query("ALTER TABLE `player_deaths` ADD `participants` text DEFAULT NULL;")
end
