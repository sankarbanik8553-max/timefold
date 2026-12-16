--!strict
-- AudioController.luau
-- Plays music, ambience and SFX from AudioConfig. Ids are empty until real,
-- licensed audio is chosen, in which case every call is a silent no-op.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AudioConfig = require(Shared.Config.AudioConfig)

local ClientState = require(script.Parent.Parent.ClientState)

local AudioController = {}

local sfxCache: { [string]: Sound } = {}
local currentMusic: Sound? = nil
local currentMusicKey: string? = nil

local function group(name: string): SoundGroup?
	return SoundService:FindFirstChild(name) :: SoundGroup?
end

local function makeSound(id: string, groupName: string, looped: boolean): Sound
	local sound = Instance.new("Sound")
	sound.SoundId = if id:match("^rbxassetid://") then id else "rbxassetid://" .. id
	sound.Looped = looped
	sound.SoundGroup = group(groupName)
	sound.Parent = SoundService
	return sound
end

function AudioController.Play(name: string)
	local id = (AudioConfig.SFX :: any)[name]
	if type(id) ~= "string" or id == "" then
		return
	end
	local sound = sfxCache[name]
	if not sound then
		sound = makeSound(id, "SFX", false)
		sfxCache[name] = sound
	end
	sound:Play()
end

function AudioController.PlayMusic(key: string)
	if key == currentMusicKey then
		return
	end
	currentMusicKey = key
	if currentMusic then
		currentMusic:Stop()
		currentMusic:Destroy()
		currentMusic = nil
	end
	local id = (AudioConfig.Music :: any)[key]
	if type(id) ~= "string" or id == "" then
		return
	end
	local music = makeSound(id, "Music", true)
	music:Play()
	currentMusic = music
end

local function applyVolumes()
	local music = group("Music")
	local sfx = group("SFX")
	local ambience = group("Ambience")
	if music then
		music.Volume = ClientState.Settings.MusicVolume
	end
	if sfx then
		sfx.Volume = ClientState.Settings.SfxVolume
	end
	if ambience then
		ambience.Volume = ClientState.Settings.MusicVolume * 0.8
	end
end

function AudioController.Init()
	applyVolumes()
	ClientState.SettingsChanged:Connect(applyVolumes)
	ClientState.Landed:Connect(function()
		AudioController.Play("Land")
	end)
	ClientState.Jumped:Connect(function()
		AudioController.Play("Jump")
	end)
end

return AudioController
