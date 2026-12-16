--!strict
-- Panels.luau
-- Modal panels: Pause, Settings, Characters, Credits, Level Complete, Confirm.
-- Only one panel is open at a time.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AbilityConfig = require(Shared.Config.AbilityConfig)
local CharacterConfig = require(Shared.Config.CharacterConfig)
local ControlsConfig = require(Shared.Config.ControlsConfig)
local GameConfig = require(Shared.Config.GameConfig)

local Theme = require(script.Parent.Theme)

export type Callbacks = {
	Resume: () -> (),
	MainMenu: () -> (),
	SettingsChanged: (settings: { [string]: any }) -> (),
	SwitchCharacter: (id: string) -> (),
	Replay: (levelId: number) -> (),
	ContinueNext: () -> (),
	Back: () -> (), -- leave a sub-panel
}

local Panels = {}

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function modal(parent: Instance, name: string, width: number, height: number): (Frame, Frame)
	local backdrop = Instance.new("TextButton") -- swallows clicks behind the panel
	backdrop.Name = name
	backdrop.Text = ""
	backdrop.AutoButtonColor = false
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.new(0, 0, 0)
	backdrop.BackgroundTransparency = 0.45
	backdrop.Visible = false
	backdrop.Parent = parent
	local panel = Theme.Panel(
		backdrop,
		"Panel",
		UDim2.fromOffset(width, height),
		UDim2.fromScale(0.5, 0.5),
		Vector2.new(0.5, 0.5)
	)
	local constraint = Instance.new("UISizeConstraint")
	constraint.MaxSize = Vector2.new(width, height)
	constraint.Parent = panel
	panel.Size = UDim2.new(0.94, 0, 0.9, 0)
	Theme.Padding(panel, 18)
	return backdrop :: any, panel
end

local function heading(parent: Instance, text: string, order: number)
	Theme.Label(parent, "Heading", text, 28, {
		Font = Theme.Fonts.Title,
		TextColor3 = Theme.Colors.Gold,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 40),
	})
end

function Panels.Build(parent: Instance, callbacks: Callbacks)
	local api = {}
	local open: Instance? = nil
	local settings: { [string]: any } = {}

	local function show(backdrop: Instance?)
		if open then
			(open :: any).Visible = false
		end
		open = backdrop
		if backdrop then
			(backdrop :: any).Visible = true
		end
	end

	-- Pause ----------------------------------------------------------------
	local pause, pausePanel = modal(parent, "Pause", 380, 380)
	Theme.List(pausePanel, 10)
	heading(pausePanel, "Paused", 1)
	Theme.Button(pausePanel, "Resume", "Resume", callbacks.Resume, { LayoutOrder = 2 })
	Theme.Button(pausePanel, "Characters", "Characters", function()
		api.Open("Characters")
	end, { LayoutOrder = 3 })
	Theme.Button(pausePanel, "Settings", "Settings", function()
		api.Open("Settings")
	end, { LayoutOrder = 4 })
	Theme.Button(pausePanel, "Menu", "Main Menu", callbacks.MainMenu, { LayoutOrder = 5 })

	-- Settings ---------------------------------------------------------------
	local settingsBackdrop, settingsPanel = modal(parent, "Settings", 520, 560)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.fromScale(1, 1)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 6
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new()
	scroll.Parent = settingsPanel
	Theme.List(scroll, 10)
	heading(scroll, "Settings", 1)
	local refreshers: { () -> () } = {}

	local function stepper(
		order: number,
		label: string,
		key: string,
		min: number,
		max: number,
		step: number,
		format: (number) -> string
	)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -12, 0, 52)
		row.BackgroundTransparency = 1
		row.LayoutOrder = order
		row.Parent = scroll
		Theme.Label(row, "Label", label, 17, {
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(0.45, 0, 1, 0),
		})
		local value = Theme.Label(row, "Value", "", 17, {
			Font = Theme.Fonts.Heading,
			Position = UDim2.new(0.62, 0, 0, 0),
			Size = UDim2.new(0.2, 0, 1, 0),
		})
		local function change(delta: number)
			local current = settings[key] or min
			settings[key] = math.clamp(math.round((current + delta) / step) * step, min, max)
			value.Text = format(settings[key])
			callbacks.SettingsChanged(settings)
		end
		Theme.Button(row, "Minus", "-", function()
			change(-step)
		end, { Size = UDim2.fromOffset(52, 52), Position = UDim2.new(0.5, 0, 0, 0) })
		Theme.Button(row, "Plus", "+", function()
			change(step)
		end, { Size = UDim2.fromOffset(52, 52), Position = UDim2.new(1, -52, 0, 0) })
		table.insert(refreshers, function()
			value.Text = format(settings[key] or min)
		end)
	end

	local function toggle(order: number, label: string, key: string)
		local button: TextButton
		button = Theme.Button(scroll, key, "", function()
			settings[key] = not settings[key]
			button.Text = ("%s: %s"):format(label, if settings[key] then "On" else "Off")
			callbacks.SettingsChanged(settings)
		end, { LayoutOrder = order, Size = UDim2.new(1, -12, 0, 52) })
		table.insert(refreshers, function()
			button.Text = ("%s: %s"):format(label, if settings[key] then "On" else "Off")
		end)
	end

	local function percent(v: number): string
		return ("%d%%"):format(math.round(v * 100))
	end
	stepper(2, "Music volume", "MusicVolume", 0, 1, 0.1, percent)
	stepper(3, "Effects volume", "SfxVolume", 0, 1, 0.1, percent)
	stepper(
		4,
		"Camera distance",
		"CameraZoom",
		GameConfig.Camera.ZoomMin,
		GameConfig.Camera.ZoomMax,
		0.1,
		function(v)
			return ("%.1fx"):format(v)
		end
	)
	toggle(5, "Reduced motion", "ReducedMotion")
	toggle(6, "Large text", "LargeText")
	local controlsLabel = Theme.Label(scroll, "Controls", "", 15, {
		TextColor3 = Theme.Colors.Muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 7,
		Size = UDim2.new(1, -12, 0, 150),
		TextYAlignment = Enum.TextYAlignment.Top,
	})
	Theme.Button(scroll, "Back", "Back", callbacks.Back, { LayoutOrder = 8, Size = UDim2.new(1, -12, 0, 52) })

	-- Characters ---------------------------------------------------------------
	local charactersBackdrop, charactersPanel = modal(parent, "Characters", 860, 470)
	Theme.List(charactersPanel, 10)
	heading(charactersPanel, "Characters", 1)
	Theme.Label(
		charactersPanel,
		"Rules",
		("Switch at an activated checkpoint · %d switches per level · progress is kept"):format(
			GameConfig.Switching.MaxSwitchesPerLevel
		),
		14,
		{ TextColor3 = Theme.Colors.Muted, LayoutOrder = 2 }
	)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 290)
	row.BackgroundTransparency = 1
	row.LayoutOrder = 3
	row.Parent = charactersPanel
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0.25, -9, 1, 0)
	grid.CellPadding = UDim2.fromOffset(9, 9)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = row
	local cards: { [string]: { status: TextLabel, button: TextButton, portrait: TextLabel } } = {}
	for _, def in CharacterConfig.Ordered() do
		local cardFrame = Instance.new("Frame")
		cardFrame.Name = def.Id
		cardFrame.LayoutOrder = def.Order
		cardFrame.BackgroundColor3 = Theme.Colors.PanelLight
		cardFrame.BorderSizePixel = 0
		Theme.Corner(cardFrame, 12)
		Theme.Padding(cardFrame, 10)
		cardFrame.Parent = row
		Theme.List(cardFrame, 4)
		local portrait = Theme.Label(cardFrame, "Portrait", def.DisplayName:sub(1, 1), 34, {
			Font = Theme.Fonts.Title,
			Size = UDim2.fromOffset(64, 64),
			BackgroundTransparency = 0,
			BackgroundColor3 = rgb(def.Appearance.Jacket),
			LayoutOrder = 1,
		})
		Theme.Corner(portrait, 32)
		Theme.Label(cardFrame, "Name", def.DisplayName, 20, { Font = Theme.Fonts.Heading, LayoutOrder = 2 })
		Theme.Label(cardFrame, "Title", def.Title, 13, { TextColor3 = Theme.Colors.Muted, LayoutOrder = 3 })
		local abilityNames = {}
		for _, abilityId in def.Abilities do
			local ability = AbilityConfig.Abilities[abilityId]
			table.insert(abilityNames, ability and ability.DisplayName or abilityId)
		end
		Theme.Label(cardFrame, "Abilities", table.concat(abilityNames, " · "), 13, {
			TextColor3 = Theme.Colors.Cyan,
			LayoutOrder = 4,
			Size = UDim2.new(1, 0, 0, 36),
		})
		local status =
			Theme.Label(cardFrame, "Status", "", 13, { LayoutOrder = 5, Size = UDim2.new(1, 0, 0, 36) })
		local button = Theme.Button(cardFrame, "Switch", "Switch", function()
			callbacks.SwitchCharacter(def.Id)
		end, { LayoutOrder = 6, Size = UDim2.new(1, 0, 0, 48) })
		cards[def.Id] = { status = status, button = button, portrait = portrait }
	end
	Theme.Button(
		charactersPanel,
		"Back",
		"Back",
		callbacks.Back,
		{ LayoutOrder = 4, Size = UDim2.new(0.4, 0, 0, 52) }
	)

	-- Credits ------------------------------------------------------------------
	local creditsBackdrop, creditsPanel = modal(parent, "Credits", 520, 420)
	Theme.List(creditsPanel, 10)
	heading(creditsPanel, "Credits", 1)
	Theme.Label(
		creditsPanel,
		"Body",
		table.concat({
			"TIMEFOLD — The World That Changes",
			"A story of the Chronari, the Great Fracture and the Time Core.",
			"",
			"Design, code and greybox levels: the TIMEFOLD team.",
			"Music and sound: to be credited when licensed audio is added.",
			"",
			"Built with Roblox Studio and Luau.",
		}, "\n"),
		16,
		{ LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 220) }
	)
	Theme.Button(creditsPanel, "Back", "Back", callbacks.Back, { LayoutOrder = 3 })

	-- Level complete -------------------------------------------------------------
	local completeBackdrop, completePanel = modal(parent, "LevelComplete", 520, 430)
	Theme.List(completePanel, 10)
	heading(completePanel, "Level Complete", 1)
	local completeName =
		Theme.Label(completePanel, "Name", "", 22, { Font = Theme.Fonts.Heading, LayoutOrder = 2 })
	local completeInfo = Theme.Label(completePanel, "Info", "", 15, {
		TextColor3 = Theme.Colors.Muted,
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 80),
	})
	local nextButton =
		Theme.Button(completePanel, "Next", "Continue", callbacks.ContinueNext, { LayoutOrder = 4 })
	local completedLevel = 1
	Theme.Button(completePanel, "Replay", "Replay Level", function()
		callbacks.Replay(completedLevel)
	end, { LayoutOrder = 5 })
	Theme.Button(completePanel, "Menu", "Main Menu", callbacks.MainMenu, { LayoutOrder = 6 })

	-- Confirm ------------------------------------------------------------------
	local confirmBackdrop, confirmPanel = modal(parent, "Confirm", 460, 260)
	Theme.List(confirmPanel, 12)
	local confirmText =
		Theme.Label(confirmPanel, "Text", "", 18, { LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 90) })
	local confirmYes: () -> () = function() end
	Theme.Button(confirmPanel, "Yes", "Yes", function()
		show(nil)
		confirmYes()
	end, { LayoutOrder = 2 })
	Theme.Button(confirmPanel, "No", "Cancel", function()
		show(nil)
	end, { LayoutOrder = 3 })

	-- API ------------------------------------------------------------------------
	local byName: { [string]: Instance } = {
		Pause = pause,
		Settings = settingsBackdrop,
		Characters = charactersBackdrop,
		Credits = creditsBackdrop,
		LevelComplete = completeBackdrop,
		Confirm = confirmBackdrop,
	}

	function api.Open(name: string?)
		show(if name then byName[name] else nil)
	end

	function api.IsOpen(): boolean
		return open ~= nil
	end

	function api.OpenName(): string?
		for name, inst in byName do
			if inst == open then
				return name
			end
		end
		return nil
	end

	function api.SetSettings(newSettings: { [string]: any })
		settings = table.clone(newSettings)
		for _, refresh in refreshers do
			refresh()
		end
	end

	function api.SetDevice(device: string)
		local labels = (ControlsConfig.Labels :: any)[device] or ControlsConfig.Labels.Keyboard
		controlsLabel.Text = ("Controls (%s)\nMove: %s   Jump: %s   Run: %s\nInteract: %s\nTime Shift: %s   Echo Sight: %s\nMenu: %s"):format(
			device,
			labels.Move,
			labels.Jump,
			labels.Run,
			labels.Interact,
			labels.TimeShift,
			labels.EchoSight,
			labels.Menu
		)
	end

	function api.SetProfile(profile: { [string]: any })
		local unlocked = profile.UnlockedCharacters or {}
		for id, card in cards do
			local def = CharacterConfig.Get(id)
			local isUnlocked = table.find(unlocked, id) ~= nil
			local isActive = profile.ActiveCharacter == id
			card.portrait.BackgroundColor3 = if isUnlocked and def
				then rgb(def.Appearance.Jacket)
				else Theme.Colors.Locked
			card.status.Text = if isActive
				then "ACTIVE"
				elseif isUnlocked then "Available"
				else ("LOCKED · joins in Level %d"):format(def and def.UnlockLevel or 0)
			card.status.TextColor3 = if isUnlocked then Theme.Colors.Text else Theme.Colors.Locked
			card.button.Visible = isUnlocked and not isActive
		end
	end

	function api.ShowLevelComplete(levelId: number, summary: { [string]: any })
		completedLevel = levelId
		completeName.Text = summary.LevelName or ""
		local lines = { ("Memory fragments found: %d"):format(summary.Discoveries or 0) }
		if summary.NextLevelName then
			if summary.NextPlayable then
				table.insert(
					lines,
					("Next: Level %d — %s"):format(summary.NextLevel, summary.NextLevelName)
				)
			else
				table.insert(
					lines,
					("Next: Level %d — %s (arrives in a later milestone)"):format(
						summary.NextLevel,
						summary.NextLevelName
					)
				)
			end
		end
		completeInfo.Text = table.concat(lines, "\n")
		nextButton.Visible = summary.NextPlayable == true
		show(completeBackdrop)
	end

	function api.Confirm(text: string, onYes: () -> ())
		confirmText.Text = text
		confirmYes = onYes
		show(confirmBackdrop)
	end

	return api
end

return Panels
