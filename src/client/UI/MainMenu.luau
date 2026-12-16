--!strict
-- MainMenu.luau
-- Title screen: TIMEFOLD logo, Continue, New Game, Replay (one button per
-- completed, built level), Settings, Credits.
-- Buttons only send requests; the server decides what actually starts.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local LevelConfig = require(Shared.Config.LevelConfig)

local Theme = require(script.Parent.Theme)

export type Callbacks = {
	Continue: () -> (),
	NewGame: () -> (),
	Replay: (levelId: number) -> (),
	Settings: () -> (),
	Credits: () -> (),
}

local MainMenu = {}

function MainMenu.Build(parent: Instance, callbacks: Callbacks)
	local root = Instance.new("Frame")
	root.Name = "MainMenu"
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundTransparency = 1
	root.Parent = parent

	-- Left-side shade so the logo reads over the live forest backdrop.
	local shade = Instance.new("Frame")
	shade.Size = UDim2.fromScale(0.7, 1)
	shade.BackgroundColor3 = Color3.fromRGB(6, 12, 28)
	shade.BorderSizePixel = 0
	local gradient = Instance.new("UIGradient")
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(0.6, 0.55),
		NumberSequenceKeypoint.new(1, 1),
	})
	gradient.Parent = shade
	shade.Parent = root

	local column = Instance.new("Frame")
	column.Name = "Column"
	column.AnchorPoint = Vector2.new(0, 0.5)
	column.Position = UDim2.new(0.06, 0, 0.5, 0)
	column.Size = UDim2.new(0, 380, 0, 640)
	column.BackgroundTransparency = 1
	column.Parent = root
	Theme.List(column, 10)

	local logo = Theme.Label(column, "Logo", GameConfig.Title, 72, {
		Font = Theme.Fonts.Title,
		TextColor3 = Theme.Colors.Gold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, 0, 0, 84),
		LayoutOrder = 1,
	})
	local logoStroke = Instance.new("UIStroke")
	logoStroke.Color = Theme.Colors.Cyan
	logoStroke.Thickness = 1.5
	logoStroke.Transparency = 0.35
	logoStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	logoStroke.Parent = logo

	Theme.Label(column, "Subtitle", string.upper(GameConfig.Subtitle), 18, {
		Font = Theme.Fonts.Heading,
		TextColor3 = Theme.Colors.Cyan,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 2,
	})
	local spacer = Instance.new("Frame")
	spacer.Size = UDim2.new(1, 0, 0, 18)
	spacer.BackgroundTransparency = 1
	spacer.LayoutOrder = 3
	spacer.Parent = column

	local continueButton =
		Theme.Button(column, "Continue", "Continue", callbacks.Continue, { LayoutOrder = 4, Visible = false })
	local newGameButton = Theme.Button(column, "NewGame", "New Game", callbacks.NewGame, { LayoutOrder = 5 })
	-- One replay button per completed level that is built (filled in later).
	local replayRow = Instance.new("Frame")
	replayRow.Name = "ReplayRow"
	replayRow.Size = UDim2.new(1, 0, 0, 0)
	replayRow.AutomaticSize = Enum.AutomaticSize.Y
	replayRow.BackgroundTransparency = 1
	replayRow.LayoutOrder = 6
	replayRow.Visible = false
	replayRow.Parent = column
	Theme.List(replayRow, 6)
	local replayButtons: { [number]: TextButton } = {}
	Theme.Button(column, "Settings", "Settings", callbacks.Settings, { LayoutOrder = 7 })
	Theme.Button(column, "Credits", "Credits", callbacks.Credits, { LayoutOrder = 8 })

	local status = Theme.Label(column, "Status", "Loading your journey...", 15, {
		TextColor3 = Theme.Colors.Muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 9,
		Size = UDim2.new(1, 0, 0, 44),
	})

	local version = Theme.Label(root, "Version", GameConfig.Version, 12, {
		TextColor3 = Theme.Colors.Muted,
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -10),
		Size = UDim2.new(0, 220, 0, 18),
	})
	version.TextWrapped = false

	newGameButton.Active = false
	newGameButton.AutoButtonColor = false

	local api = {}

	function api.SetVisible(visible: boolean)
		root.Visible = visible
	end

	function api.SetStatus(text: string)
		status.Text = text
	end

	function api.UpdateProfile(profile: { [string]: any })
		newGameButton.Active = true
		newGameButton.AutoButtonColor = true
		local canContinue = profile.CanContinue == true
		continueButton.Visible = canContinue
		local current = LevelConfig.Get(profile.CurrentLevel)
		if canContinue and current then
			continueButton.Text = ("Continue  ·  Level %d: %s"):format(current.Id, current.Name)
		end
		local any = false
		for _, def in LevelConfig.Levels do
			local completed = table.find(profile.CompletedLevels or {}, def.Id) ~= nil
			local show = completed and def.Built
			if show and not replayButtons[def.Id] then
				local levelId = def.Id
				replayButtons[levelId] = Theme.Button(
					replayRow,
					"Replay" .. levelId,
					("Replay Level %d: %s"):format(levelId, def.Name),
					function()
						callbacks.Replay(levelId)
					end,
					{ LayoutOrder = levelId, Size = UDim2.new(1, 0, 0, 44), TextSize = 17 }
				)
			end
			if replayButtons[def.Id] then
				replayButtons[def.Id].Visible = show
			end
			any = any or show
		end
		replayRow.Visible = any
		if profile.CanSave == false then
			status.Text = "Saving is unavailable in this session. Progress will not be kept."
		else
			status.Text = ""
		end
	end

	return api
end

return MainMenu
