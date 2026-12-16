--!strict
-- PlayerDataService.luau
-- Loads, holds and saves each player's SaveData.
--
-- * The DataStore record is { Data = SaveData, Lock = { JobId, Time } }.
--   UpdateAsync with a session lock stops two servers writing the same save.
-- * Everything loaded is passed through DataSchema.Sanitize.
-- * If loading fails, the player plays on defaults but CanSave = false, so a
--   temporary outage can never overwrite a real save with defaults.
-- * In Studio without "Enable Studio Access to API Services" the service runs
--   in memory and says so in the output.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local CharacterConfig = require(Shared.Config.CharacterConfig)
local LevelConfig = require(Shared.Config.LevelConfig)
local DataSchema = require(Shared.Logic.DataSchema)
local Signal = require(Shared.Util.Signal)

type Profile = {
	Data: DataSchema.SaveData,
	CanSave: boolean,
	Dirty: boolean,
	Saving: boolean,
}

local PlayerDataService = {}
PlayerDataService.ProfileLoaded = Signal.new() -- (player, data)

local profiles: { [Player]: Profile } = {}
local store: DataStore? = nil
local memoryMode = false

local function keyFor(player: Player): string
	return "player_" .. player.UserId
end

local function sanitize(raw: any): DataSchema.SaveData
	return DataSchema.Sanitize(raw, CharacterConfig.Characters, LevelConfig.LevelCount)
end

local function retry<T>(label: string, fn: () -> T): (boolean, T?)
	local attempts = GameConfig.Data.MaxRetries
	for attempt = 1, attempts do
		local ok, result = pcall(fn)
		if ok then
			return true, result
		end
		warn(("[Data] %s failed (attempt %d/%d): %s"):format(label, attempt, attempts, tostring(result)))
		if attempt < attempts then
			task.wait(2 ^ attempt)
		end
	end
	return false, nil
end

local function load(player: Player): (DataSchema.SaveData, boolean)
	if memoryMode or not store then
		return DataSchema.Default(), false
	end
	local ds = store :: DataStore
	local loaded: any = nil
	local lockedElsewhere = false
	local ok = retry("load " .. player.UserId, function()
		lockedElsewhere = false
		ds:UpdateAsync(keyFor(player), function(record: any)
			record = if type(record) == "table" then record else {}
			local lock = record.Lock
			local now = os.time()
			if
				type(lock) == "table"
				and lock.JobId ~= game.JobId
				and type(lock.Time) == "number"
				and now - lock.Time < GameConfig.Data.SessionLockSeconds
			then
				lockedElsewhere = true
				loaded = record.Data
				return nil -- do not write; another server holds the session
			end
			record.Lock = { JobId = game.JobId, Time = now }
			loaded = record.Data
			return record
		end)
		if lockedElsewhere then
			error("session locked by another server")
		end
		return true
	end)
	if not ok then
		if lockedElsewhere then
			-- The other server most likely crashed. Its lock expires on its own;
			-- until then this session must not write.
			warn("[Data] Save is locked by another server; playing without saving for " .. player.Name)
		end
		return sanitize(loaded), false
	end
	return sanitize(loaded), true
end

local function write(player: Player, profile: Profile, releaseLock: boolean): boolean
	if not profile.CanSave or memoryMode or not store then
		return false
	end
	local ds = store :: DataStore
	local data = profile.Data
	local ok = retry("save " .. player.UserId, function()
		ds:UpdateAsync(keyFor(player), function(record: any)
			record = if type(record) == "table" then record else {}
			local lock = record.Lock
			if type(lock) == "table" and lock.JobId ~= game.JobId then
				return nil -- lost the lock: never overwrite another server's session
			end
			record.Data = data
			record.Lock = if releaseLock then nil else { JobId = game.JobId, Time = os.time() }
			return record
		end)
		return true
	end)
	if ok then
		profile.Dirty = false
	end
	return ok
end

function PlayerDataService.Get(player: Player): DataSchema.SaveData?
	local profile = profiles[player]
	return profile and profile.Data
end

function PlayerDataService.IsLoaded(player: Player): boolean
	return profiles[player] ~= nil
end

function PlayerDataService.CanSave(player: Player): boolean
	local profile = profiles[player]
	return profile ~= nil and profile.CanSave
end

-- Call after changing data. Saves are batched by the autosave loop unless
-- `immediate` is set (used for level completion).
function PlayerDataService.MarkDirty(player: Player, immediate: boolean?)
	local profile = profiles[player]
	if not profile then
		return
	end
	profile.Dirty = true
	if immediate and not profile.Saving then
		profile.Saving = true
		task.spawn(function()
			write(player, profile, false)
			profile.Saving = false
		end)
	end
end

local function onPlayerAdded(player: Player)
	local data, canSave = load(player)
	if player.Parent ~= Players then
		return -- left while loading; do not touch the lock again
	end
	profiles[player] = { Data = data, CanSave = canSave, Dirty = false, Saving = false }
	PlayerDataService.ProfileLoaded:Fire(player, data)
end

local function onPlayerRemoving(player: Player)
	local profile = profiles[player]
	if not profile then
		return
	end
	write(player, profile, true)
	profiles[player] = nil
end

function PlayerDataService.Init()
	if RunService:IsStudio() and game.PlaceId == 0 then
		memoryMode = true
	else
		local ok, result = pcall(function()
			return DataStoreService:GetDataStore(GameConfig.Data.StoreName)
		end)
		if ok then
			store = result
		else
			memoryMode = true
		end
	end
	if memoryMode then
		warn(
			"[Data] DataStores unavailable (unpublished place or Studio API access disabled). "
				.. "Progress is kept in memory for this session only."
		)
	end

	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end

	task.spawn(function()
		while true do
			task.wait(GameConfig.Data.AutosaveSeconds)
			for player, profile in profiles do
				if profile.Dirty and not profile.Saving then
					task.spawn(write, player, profile, false)
				end
			end
		end
	end)

	game:BindToClose(function()
		local pending = 0
		for player, profile in profiles do
			pending += 1
			task.spawn(function()
				write(player, profile, true)
				pending -= 1
			end)
		end
		local deadline = os.clock() + 25
		while pending > 0 and os.clock() < deadline do
			task.wait(0.1)
		end
	end)
end

return PlayerDataService
