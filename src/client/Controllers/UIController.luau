--!strict
-- UIController.luau
-- Owns every screen (menu, HUD, panels, overlay) and turns UI choices into
-- remote requests. It reacts to ClientState signals and to the presentation
-- remotes (dialogue, notifications); it never decides progression itself.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared.Constants)
local LevelConfig = require(Shared.Config.LevelConfig)
local DataSchema = require(Shared.Logic.DataSchema)
local Remotes = require(Shared.Net.Remotes)

local ClientState = require(script.Parent.Parent.ClientState)
local UI = script.Parent.Parent:WaitForChild("UI")
local Theme = require(UI.Theme)
local MainMenu = require(UI.MainMenu)
local HUD = require(UI.HUD)
local Panels = require(UI.Panels)

local InputController = require(script.Parent.InputController)
local MovementController = require(script.Parent.MovementController)
local CameraController = require(script.Parent.CameraController)
local AudioController = require(script.Parent.AudioController)
local EffectsController = require(script.Parent.EffectsController)
local TimeCoreController = require(script.Parent.TimeCoreController)
local HintController = require(script.Parent.HintController)

local UIController = {}

local player = Players.LocalPlayer
local R = Constants.Remotes

local SWITCH_REASONS = {
	Locked = "That character has not joined you yet.",
	NotAtCheckpoint = "Stand on an activated checkpoint to switch characters.",
	LimitReached = "No character switches left in this level.",
	AlreadyActive = "That character is already active.",
	UnknownCharacter = "Unknown character.",
}

local function send(name: string, ...: any)
	Remotes.Get(name):FireServer(...)
end

function UIController.Init()
	local playerGui = player:WaitForChild("PlayerGui")

	local gui = Instance.new("ScreenGui")
	gui.Name = "TF_Main"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.Parent = playerGui

	local overlayGui = Instance.new("ScreenGui")
	overlayGui.Name = "TF_Overlay"
	overlayGui.ResetOnSpawn = false
	overlayGui.IgnoreGuiInset = true
	overlayGui.DisplayOrder = 10
	overlayGui.Parent = playerGui
	local overlay = Instance.new("Frame")
	overlay.Name = "Overlay"
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundColor3 = Color3.new(0, 0, 0)
	overlay.BackgroundTransparency = 0
	overlay.BorderSizePixel = 0
	overlay.Active = false
	overlay.Parent = overlayGui
	EffectsController.SetOverlay(overlay)

	-- Scale the whole UI for small phones and large monitors.
	local scale = Instance.new("UIScale")
	scale.Parent = gui
	local function rescale()
		local viewport = workspace.CurrentCamera.ViewportSize
		scale.Scale = math.clamp(math.min(viewport.X, viewport.Y) / 760, 0.65, 1.25)
	end
	rescale()
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)

	local panels: any
	local menu: any
	local hud: any
	local settingsDirty = 0

	local function goToMenu()
		send(R.ReturnToMenu)
		ClientState.InLevel = false
		ClientState.InputLocked = false
		hud.SetVisible(false)
		hud.ClearDialogue()
		panels.Open(nil)
		menu.SetVisible(true)
		CameraController.SetMode("Menu")
		AudioController.PlayMusic("MainMenu")
	end

	local function startGame(mode: string, levelId: number?)
		if not ClientState.Profile then
			return
		end
		panels.Open(nil)
		EffectsController.Fade(true, 0.4)
		send(R.StartGame, mode, levelId)
		-- If the server refuses (e.g. level not built), fade back in.
		task.delay(3, function()
			if not ClientState.InLevel then
				EffectsController.Fade(false, 0.4)
			end
		end)
	end

	menu = MainMenu.Build(gui, {
		Continue = function()
			startGame("Continue")
		end,
		NewGame = function()
			local profile = ClientState.Profile
			if not profile then
				return
			end
			if profile.CanContinue then
				panels.Confirm("Start a new game? Your current progress will be replaced.", function()
					startGame("New")
				end)
			else
				startGame("New")
			end
		end,
		Replay = function(levelId)
			startGame("Replay", levelId)
		end,
		Settings = function()
			panels.Open("Settings")
		end,
		Credits = function()
			panels.Open("Credits")
		end,
	})

	hud = HUD.Build(gui, {
		Menu = function()
			if ClientState.InLevel then
				panels.Open(if panels.IsOpen() then nil else "Pause")
			end
		end,
		TouchAction = function(action, state)
			if action == "RunToggle" then
				MovementController.SetTouchRun(state == "Begin")
			else
				InputController.Trigger(action, state)
			end
		end,
	})

	panels = Panels.Build(gui, {
		Resume = function()
			panels.Open(nil)
		end,
		MainMenu = goToMenu,
		SettingsChanged = function(raw)
			ClientState.Settings = DataSchema.SanitizeSettings(raw, ClientState.Settings)
			ClientState.SettingsChanged:Fire(ClientState.Settings)
			settingsDirty += 1
			local token = settingsDirty
			task.delay(0.8, function()
				if token == settingsDirty then
					send(R.UpdateSettings, ClientState.Settings)
				end
			end)
		end,
		SwitchCharacter = function(id)
			send(R.RequestCharacterSwitch, id)
			panels.Open(nil)
		end,
		Replay = function(levelId)
			startGame("Replay", levelId)
		end,
		ContinueNext = function()
			startGame("Continue")
		end,
		Back = function()
			panels.Open(if ClientState.InLevel then "Pause" else nil)
		end,
	})

	-- Settings that affect presentation.
	ClientState.SettingsChanged:Connect(function(settings)
		panels.SetSettings(settings)
		Theme.ApplyTextScale(gui, if settings.LargeText then 1.25 else 1)
	end)
	panels.SetSettings(ClientState.Settings)

	ClientState.DeviceChanged:Connect(function(device)
		hud.SetDevice(device)
		panels.SetDevice(device)
	end)
	hud.SetDevice(ClientState.Device)
	panels.SetDevice(ClientState.Device)

	ClientState.ProfileChanged:Connect(function(profile)
		menu.UpdateProfile(profile)
		hud.SetProfile(profile)
		hud.SetDevice(ClientState.Device)
		panels.SetProfile(profile)
	end)

	ClientState.TimeStateChanged:Connect(hud.SetTimeState)
	ClientState.EchoChanged:Connect(hud.SetEcho)
	hud.SetTimeState("Present")

	ClientState.LevelStarted:Connect(function(levelId)
		panels.Open(nil)
		menu.SetVisible(false)
		hud.SetVisible(true)
		hud.ClearDialogue()
		hud.ShowBanner(levelId)
		CameraController.SetMode("Follow")
		local chapter = LevelConfig.ChapterForLevel(levelId)
		if chapter then
			AudioController.PlayMusic(chapter.MusicKey)
		end
	end)

	ClientState.LevelEnded:Connect(function(levelId, summary)
		AudioController.Play("LevelComplete")
		task.delay(3.5, function()
			if not ClientState.InLevel then
				panels.ShowLevelComplete(levelId, summary)
			end
		end)
	end)

	Remotes.Get(R.Respawned).OnClientEvent:Connect(function(reason: string)
		CameraController.SetMode("Follow")
		if reason == "Fell" or reason == "Hazard" or reason == "Died" then
			hud.Toast("Back to the last checkpoint.", 2.5)
		end
		EffectsController.Fade(false, 0.5)
	end)

	Remotes.Get(R.PlayDialogue).OnClientEvent:Connect(function(sequenceId: string)
		if type(sequenceId) == "string" then
			hud.PlayDialogue(sequenceId)
		end
	end)

	Remotes.Get(R.Notify).OnClientEvent:Connect(function(kind: string, detail: string)
		if kind == "Checkpoint" then
			hud.Toast("Checkpoint reached.", 2.5)
			AudioController.Play("Checkpoint")
			EffectsController.Flash(Color3.fromRGB(150, 245, 255), 0.2)
		elseif kind == "CoreAcquired" then
			hud.Toast("Time Core acquired.", 3)
			EffectsController.Flash(Color3.fromRGB(150, 245, 255), 0.6)
		elseif kind == "Discovery" then
			hud.Toast("Memory fragment discovered.", 3)
		elseif kind == "WrongTime" then
			if detail == "Past" or detail == "Present" then
				hud.Toast(("Nothing happens. This only responds in the %s."):format(detail), 3)
			end
		elseif kind == "Grown" then
			hud.Toast("The roots wake.", 2.5)
		elseif kind == "NothingToGrow" then
			hud.Toast("No sleeping plant close enough. Find a glowing bud.", 3)
		elseif kind == "Switched" then
			local id, left = string.match(detail, "^(%w+)|(%d+)$")
			if id and left then
				local plural = if left == "1" then "switch" else "switches"
				local note = if id ~= "Aaron" then " Only Aaron can use the Time Core." else ""
				hud.Toast(
					("Now playing as %s. %s %s left in this level.%s"):format(id, left, plural, note),
					4.5
				)
			end
		elseif kind == "SwitchRefused" then
			hud.Toast((SWITCH_REASONS :: any)[detail] or "You cannot switch characters right now.", 3.5)
		elseif kind == "NotBuilt" then
			local def = LevelConfig.Get(tonumber(detail) or 0)
			local text = ("Level %s%s arrives in a later milestone. You can replay completed levels."):format(
				detail,
				if def then ": " .. def.Name else ""
			)
			menu.SetStatus(text)
			hud.Toast(text, 5)
		end
	end)

	HintController.ShowHint:Connect(function(hintId)
		hud.Toast(InputController.FormatHint(hintId), 6)
	end)
	HintController.PlayDialogue:Connect(hud.PlayDialogue)

	TimeCoreController.Blocked:Connect(function()
		hud.Toast("Something solid stands here in the other time. Move first.", 3)
	end)

	InputController.Action:Connect(function(name, state)
		if name == "Menu" and state == "Begin" then
			if ClientState.InLevel then
				local openName = panels.OpenName()
				panels.Open(if openName == "Pause" then nil else "Pause")
			end
		end
	end)

	-- Start on the menu with the forest behind it.
	menu.SetVisible(true)
	CameraController.SetMode("Menu")
	AudioController.PlayMusic("MainMenu")
	EffectsController.Fade(false, 1.2)
end

return UIController
