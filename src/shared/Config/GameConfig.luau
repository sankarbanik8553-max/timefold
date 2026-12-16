--!strict
-- GameConfig.luau
-- Global tuning values. Keep numbers here, not in implementation files.
-- Dependency-free so it can be unit tested outside Roblox.

local GameConfig = {
	Title = "TIMEFOLD",
	Subtitle = "The World That Changes",
	Version = "0.3.0-prototype",

	Data = {
		StoreName = "TimefoldPlayerData_v1",
		SchemaVersion = 1,
		AutosaveSeconds = 120,
		MaxRetries = 4,
		SessionLockSeconds = 1800, -- a lock older than this is treated as stale
	},

	Movement = {
		WalkSpeed = 16,
		RunSpeed = 24,
		JumpPower = 50,
		-- Every level is laid out along the world X axis. The character is held
		-- on the plane Z = LaneZ so play stays side-on.
		LaneZ = 0,
		LaneCorrectionSpeed = 12,
		FallResetY = -40,
	},

	Camera = {
		FieldOfView = 40,
		Distance = 46, -- studs from the character along +Z
		Height = 6, -- studs above the character
		LookAhead = 6, -- studs ahead in the facing direction
		Smoothing = 8, -- higher = snappier
		ZoomMin = 0.8,
		ZoomMax = 1.3,
		ReducedMotionSmoothing = 14,
	},

	TimeCore = {
		ShiftCooldown = 0.6,
		TransitionSeconds = 0.45,
		-- Objects from the inactive state are drawn as faint ghosts so players can
		-- read a puzzle by observation. Set to 1 to hide them fully.
		GhostTransparency = 0.88,
	},

	Switching = {
		MaxSwitchesPerLevel = 3,
		CheckpointRadius = 14, -- studs from an activated checkpoint
	},

	Security = {
		-- Requests per second allowed per remote, per player (token bucket).
		DefaultRate = 4,
		DefaultBurst = 6,
	},

	Debug = {
		-- Studio only (RunService:IsStudio()); ignored on live servers.
		-- Aerin, Kael and Nyra are recruited in levels that are not built yet, so
		-- this lets testers switch to them. The unlock is applied in memory and is
		-- never written to the save.
		UnlockAllCharactersInStudio = true,
	},
}

return GameConfig
