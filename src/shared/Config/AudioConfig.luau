--!strict
-- AudioConfig.luau
-- Sound asset ids. They are deliberately EMPTY: no audio has been chosen or
-- licensed yet, and ids must not be guessed. Fill each one with an asset you
-- own or that Roblox permits (Creator Store, uploaded original audio), then the
-- AudioController plays it automatically. Empty ids are silently skipped.

return {
	Music = {
		MainMenu = "",
		AncientForest = "",
		SunkenRuins = "",
		CrystalCanyons = "",
		AbandonedCity = "",
		EchoCaverns = "",
		TemporalPeaks = "",
		TimeLab = "",
		FinalTimeline = "",
	} :: { [string]: string },
	Ambience = {
		AncientForest = "",
	} :: { [string]: string },
	SFX = {
		Footstep = "",
		Jump = "",
		Land = "",
		Interact = "",
		TimeShiftToPast = "",
		TimeShiftToPresent = "",
		EchoSightOn = "",
		EchoSightOff = "",
		RuneCorrect = "",
		RuneWrong = "",
		PuzzleSolved = "",
		NatureGrow = "",
		Checkpoint = "",
		LevelComplete = "",
		UIClick = "",
	} :: { [string]: string },
}
