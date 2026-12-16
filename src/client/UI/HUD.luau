--!strict
-- HUD.luau
-- In-level interface: character card, Time Core status, Echo Sight meter,
-- level banner, toast messages, dialogue box, menu button and touch buttons.
-- Lives in a ScreenGui with CoreUISafeInsets so nothing sits under Roblox's
-- own buttons or a phone notch.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterConfig = require(Shared.Config.CharacterConfig)
local DialogueConfig = require(Shared.Config.DialogueConfig)
local LevelConfig = require(Shared.Config.LevelConfig)

local Theme = require(script.Parent.Theme)

export type Callbacks = {
	Menu: () -> (),
	TouchAction: (action: string, state: string) -> (),
}

local HUD = {}

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function touchButton(parent: Instance, name: string, text: string, position: UDim2): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.Text = text
	b.Size = UDim2.fromOffset(76, 76)
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.Position = position
	b.BackgroundColor3 = Theme.Colors.Panel
	b.BackgroundTransparency = 0.25
	b.TextColor3 = Theme.Colors.Cyan
	b.Font = Theme.Fonts.Heading
	b.TextSize = 15
	b:SetAttribute("BaseTextSize", 15)
	Theme.Corner(b, 38)
	Theme.Stroke(b, Theme.Colors.Cyan, 2, 0.2)
	b.Parent = parent
	return b
end

function HUD.Build(parent: Instance, callbacks: Callbacks)
	local root = Instance.new("Frame")
	root.Name = "HUD"
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundTransparency = 1
	root.Visible = false
	root.Parent = parent

	-- Character card -------------------------------------------------------
	local card = Theme.Panel(root, "CharacterCard", UDim2.fromOffset(250, 64), UDim2.fromOffset(12, 12))
	local portrait = Instance.new("TextLabel")
	portrait.Name = "Portrait"
	portrait.Size = UDim2.fromOffset(48, 48)
	portrait.Position = UDim2.fromOffset(8, 8)
	portrait.Font = Theme.Fonts.Title
	portrait.TextSize = 28
	portrait.TextColor3 = Color3.new(1, 1, 1)
	Theme.Corner(portrait, 24)
	Theme.Stroke(portrait, Theme.Colors.Cyan, 2)
	portrait.Parent = card
	local nameLabel = Theme.Label(card, "Name", "Aaron", 20, {
		Font = Theme.Fonts.Heading,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(66, 8),
		Size = UDim2.new(1, -74, 0, 24),
	})
	local titleLabel = Theme.Label(card, "Title", "The Time Explorer", 14, {
		TextColor3 = Theme.Colors.Muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(66, 34),
		Size = UDim2.new(1, -74, 0, 20),
	})

	-- Time Core status -----------------------------------------------------
	local core = Theme.Panel(root, "TimeCore", UDim2.fromOffset(250, 78), UDim2.fromOffset(12, 84))
	core.Visible = false
	local stateLabel = Theme.Label(core, "State", "PRESENT", 20, {
		Font = Theme.Fonts.Heading,
		TextColor3 = Theme.Colors.Cyan,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(14, 6),
		Size = UDim2.new(1, -28, 0, 26),
	})
	local echoLabel = Theme.Label(core, "Echo", "Echo Sight: ready", 14, {
		TextColor3 = Theme.Colors.Muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(14, 34),
		Size = UDim2.new(1, -28, 0, 18),
	})
	local barBack = Instance.new("Frame")
	barBack.Size = UDim2.new(1, -28, 0, 8)
	barBack.Position = UDim2.fromOffset(14, 58)
	barBack.BackgroundColor3 = Theme.Colors.PanelLight
	barBack.BorderSizePixel = 0
	Theme.Corner(barBack, 4)
	barBack.Parent = core
	local bar = Instance.new("Frame")
	bar.Size = UDim2.fromScale(1, 1)
	bar.BackgroundColor3 = Theme.Colors.Cyan
	bar.BorderSizePixel = 0
	Theme.Corner(bar, 4)
	bar.Parent = barBack

	-- Menu button ------------------------------------------------------------
	local menuButton = Theme.Button(root, "MenuButton", "Menu", callbacks.Menu, {
		Size = UDim2.fromOffset(96, 52),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 12),
	})
	menuButton.Name = "MenuButton"

	-- Level banner -----------------------------------------------------------
	local banner = Instance.new("CanvasGroup")
	banner.Name = "Banner"
	banner.AnchorPoint = Vector2.new(0.5, 0)
	banner.Position = UDim2.new(0.5, 0, 0, 16)
	banner.Size = UDim2.fromOffset(520, 100)
	banner.BackgroundTransparency = 1
	banner.GroupTransparency = 1
	banner.Parent = root
	Theme.List(banner, 2)
	local chapterLabel = Theme.Label(
		banner,
		"Chapter",
		"",
		15,
		{ TextColor3 = Theme.Colors.Cyan, Font = Theme.Fonts.Heading, LayoutOrder = 1 }
	)
	local levelLabel = Theme.Label(
		banner,
		"Level",
		"",
		30,
		{ TextColor3 = Theme.Colors.Gold, Font = Theme.Fonts.Title, LayoutOrder = 2 }
	)
	local objectiveLabel = Theme.Label(banner, "Objective", "", 16, { LayoutOrder = 3 })

	-- Toast ------------------------------------------------------------------
	local toast =
		Theme.Panel(root, "Toast", UDim2.fromOffset(460, 52), UDim2.new(0.5, 0, 0, 128), Vector2.new(0.5, 0))
	toast.Visible = false
	local toastLabel = Theme.Label(toast, "Text", "", 17, {
		Size = UDim2.new(1, -24, 1, 0),
		Position = UDim2.fromOffset(12, 0),
	})
	local toastToken = 0

	-- Dialogue box -------------------------------------------------------------
	local dialogue = Theme.Panel(
		root,
		"Dialogue",
		UDim2.new(0.6, 0, 0, 112),
		UDim2.new(0.5, 0, 1, -16),
		Vector2.new(0.5, 1)
	)
	dialogue.Visible = false
	local sizeConstraint = Instance.new("UISizeConstraint")
	sizeConstraint.MaxSize = Vector2.new(720, 200)
	sizeConstraint.MinSize = Vector2.new(300, 90)
	sizeConstraint.Parent = dialogue
	local speakerLabel = Theme.Label(dialogue, "Speaker", "", 17, {
		Font = Theme.Fonts.Heading,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(18, 10),
		Size = UDim2.new(1, -36, 0, 22),
	})
	local lineLabel = Theme.Label(dialogue, "Line", "", 18, {
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Position = UDim2.fromOffset(18, 36),
		Size = UDim2.new(1, -36, 1, -56),
	})
	Theme.Label(dialogue, "Advance", "tap / click to continue", 12, {
		TextColor3 = Theme.Colors.Muted,
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -14, 1, -4),
		Size = UDim2.fromOffset(200, 16),
	})
	local advanceButton = Instance.new("TextButton")
	advanceButton.Name = "AdvanceArea"
	advanceButton.Text = ""
	advanceButton.BackgroundTransparency = 1
	advanceButton.Size = UDim2.fromScale(1, 1)
	advanceButton.Parent = dialogue

	-- Touch buttons (right side, above the default jump button) ---------------
	local touch = Instance.new("Frame")
	touch.Name = "TouchButtons"
	touch.Size = UDim2.fromScale(1, 1)
	touch.BackgroundTransparency = 1
	touch.Visible = false
	touch.Parent = root
	local shiftButton = touchButton(touch, "Shift", "SHIFT", UDim2.new(1, -70, 1, -230))
	local echoButton = touchButton(touch, "Echo", "ECHO", UDim2.new(1, -160, 1, -180))
	local runButton = touchButton(touch, "Run", "RUN", UDim2.new(1, -250, 1, -130))
	shiftButton.Activated:Connect(function()
		callbacks.TouchAction("TimeShift", "Begin")
	end)
	echoButton.Activated:Connect(function()
		callbacks.TouchAction("EchoSight", "Begin")
	end)
	local runOn = false
	runButton.Activated:Connect(function()
		runOn = not runOn
		runButton.BackgroundColor3 = if runOn then Theme.Colors.PanelLight else Theme.Colors.Panel
		runButton.Text = if runOn then "RUN ON" else "RUN"
		callbacks.TouchAction("RunToggle", if runOn then "Begin" else "End")
	end)

	-- API ----------------------------------------------------------------------
	local api = {}
	local dialogueQueue: { DialogueConfig.Line } = {}
	local dialogueToken = 0
	local hasCore = false
	local isTouch = false
	local activeId = "Aaron"

	-- Aaron's panel shows the Time Core; Aerin's shows Nature Manipulation.
	local function abilityReady(): boolean
		return (activeId == "Aaron" and hasCore) or activeId == "Aerin"
	end

	local function refreshAbilities()
		local ready = abilityReady()
		core.Visible = ready
		touch.Visible = isTouch and ready
		shiftButton.Visible = ready
		echoButton.Visible = activeId == "Aaron" and hasCore
		barBack.Visible = activeId == "Aaron"
		shiftButton.Text = if activeId == "Aerin" then "GROW" else "SHIFT"
		if activeId == "Aerin" then
			stateLabel.Text = "NATURE  ·  wake sleeping plants"
			stateLabel.TextColor3 = Theme.Colors.Nature
			echoLabel.Text = "Nature Manipulation: ready"
		end
	end

	function api.SetVisible(visible: boolean)
		root.Visible = visible
	end

	function api.SetDevice(device: string)
		isTouch = device == "Touch"
		refreshAbilities()
		-- Keep the dialogue clear of the thumbstick and buttons on phones.
		dialogue.Size = if isTouch then UDim2.new(0.46, 0, 0, 112) else UDim2.new(0.6, 0, 0, 112)
		dialogue.Position = if isTouch then UDim2.new(0.47, 0, 1, -16) else UDim2.new(0.5, 0, 1, -16)
	end

	function api.SetProfile(profile: { [string]: any })
		local def = CharacterConfig.Get(profile.ActiveCharacter) or CharacterConfig.Get("Aaron")
		if def then
			nameLabel.Text = def.DisplayName
			titleLabel.Text = def.Title
			portrait.Text = def.DisplayName:sub(1, 1)
			portrait.BackgroundColor3 = rgb(def.Appearance.Jacket)
		end
		hasCore = profile.HasTimeCore == true
		local previous = activeId
		activeId = if def then def.Id else "Aaron"
		refreshAbilities()
		if previous ~= activeId and activeId == "Aaron" then
			api.SetTimeState("Present")
			echoLabel.Text = "Echo Sight: ready"
		end
	end

	function api.SetTimeState(state: string)
		if activeId ~= "Aaron" then
			return
		end
		stateLabel.Text = if state == "Past" then "PAST  ·  what was" else "PRESENT  ·  what is"
		stateLabel.TextColor3 = if state == "Past" then Theme.Colors.Past else Theme.Colors.Cyan
	end

	function api.SetEcho(active: boolean, duration: number)
		if activeId ~= "Aaron" then
			return
		end
		if active then
			echoLabel.Text = "Echo Sight: active"
			bar.Size = UDim2.fromScale(1, 1)
			TweenService
				:Create(
					bar,
					TweenInfo.new(duration, Enum.EasingStyle.Linear),
					{ Size = UDim2.fromScale(0, 1) }
				)
				:Play()
		else
			echoLabel.Text = "Echo Sight: recharging"
			TweenService
				:Create(bar, TweenInfo.new(2, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(1, 1) })
				:Play()
			task.delay(2, function()
				if echoLabel.Text == "Echo Sight: recharging" then
					echoLabel.Text = "Echo Sight: ready"
				end
			end)
		end
	end

	function api.ShowBanner(levelId: number)
		local def = LevelConfig.Get(levelId)
		local chapter = LevelConfig.ChapterForLevel(levelId)
		if not def or not chapter then
			return
		end
		chapterLabel.Text = ("CHAPTER %d  ·  %s"):format(chapter.Id, string.upper(chapter.Name))
		levelLabel.Text = ("Level %d: %s"):format(def.Id, def.Name)
		objectiveLabel.Text = def.Objective
		banner.GroupTransparency = 1
		TweenService:Create(banner, TweenInfo.new(0.8), { GroupTransparency = 0 }):Play()
		task.delay(5.5, function()
			TweenService:Create(banner, TweenInfo.new(1.2), { GroupTransparency = 1 }):Play()
		end)
	end

	function api.Toast(text: string, seconds: number?)
		toastToken += 1
		local token = toastToken
		toastLabel.Text = text
		toast.Visible = true
		task.delay(seconds or 4, function()
			if token == toastToken then
				toast.Visible = false
			end
		end)
	end

	local function showNextLine()
		dialogueToken += 1
		local token = dialogueToken
		local line = table.remove(dialogueQueue, 1)
		if not line then
			dialogue.Visible = false
			return
		end
		local color = (DialogueConfig.SpeakerColors :: any)[line.Speaker]
		speakerLabel.Text = line.Speaker
		speakerLabel.TextColor3 = if color then rgb(color) else Theme.Colors.Gold
		lineLabel.Text = line.Text
		lineLabel.Font = if line.Style == "Inscription" then Theme.Fonts.Title else Theme.Fonts.Body
		lineLabel.TextColor3 = if line.Style == "Whisper" then Theme.Colors.Muted else Theme.Colors.Text
		dialogue.Visible = true
		local readTime = 2 + #line.Text * 0.05
		task.delay(readTime, function()
			if token == dialogueToken then
				showNextLine()
			end
		end)
	end

	function api.PlayDialogue(sequenceId: string)
		local sequence = (DialogueConfig.Sequences :: any)[sequenceId]
		if not sequence then
			return
		end
		local wasIdle = #dialogueQueue == 0 and not dialogue.Visible
		for _, line in sequence.Lines do
			table.insert(dialogueQueue, line)
		end
		if wasIdle then
			showNextLine()
		end
	end

	function api.ClearDialogue()
		table.clear(dialogueQueue)
		dialogueToken += 1
		dialogue.Visible = false
	end

	advanceButton.Activated:Connect(showNextLine)

	return api
end

return HUD
