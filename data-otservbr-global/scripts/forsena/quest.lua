-- Quest log probe (task 1.5).
Forsena.QUEST_STORAGE = 908000

Game.addQuest({
	name = "Forsena Test Quest",
	startStorageId = Forsena.QUEST_STORAGE,
	startStorageValue = 1,
	missions = {
		[1] = {
			name = "Test Mission",
			storageId = Forsena.QUEST_STORAGE,
			missionId = 61000,
			startValue = 1,
			endValue = 3,
			states = {
				[1] = "Step one: travel east.",
				[2] = "Step two: speak with the scholar.",
				[3] = "Step three: return home.",
			},
		},
	},
})
