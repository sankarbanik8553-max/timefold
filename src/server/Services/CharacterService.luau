--!strict
-- CharacterService.luau
-- Spawns the player as the active story character and validates switching.
--
-- Appearance: a HumanoidDescription built from CharacterConfig colours plus a
-- few welded parts for the silhouette (hair, scarf/accent, Time Core). These
-- are greybox stand-ins: replace them with proper meshes/accessories in Studio
-- by editing addSignatureParts (see docs/CHARACTER_BIBLE.md).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterConfig = require(Shared.Config.CharacterConfig)
local GameConfig = require(Shared.Config.GameConfig)
local SwitchRules = require(Shared.Logic.SwitchRules)
local Constants = require(Shared.Constants)
local Remotes = require(Shared.Net.Remotes)

local PlayerDataService = require(script.Parent.PlayerDataService)
local ProgressionService = require(script.Parent.ProgressionService)
local SessionService = require(script.Parent.SessionService)
local SecurityService = require(script.Parent.SecurityService)

local CharacterService = {}

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function buildDescription(def: CharacterConfig.CharacterDef): HumanoidDescription
	local desc = Instance.new("HumanoidDescription")
	local a = def.Appearance
	desc.HeadColor = rgb(a.Skin)
	desc.LeftArmColor = rgb(a.Jacket)
	desc.RightArmColor = rgb(a.Jacket)
	desc.TorsoColor = rgb(a.Jacket)
	desc.LeftLegColor = rgb(a.Trousers)
	desc.RightLegColor = rgb(a.Trousers)
	desc.Shirt = 0
	desc.Pants = 0
	desc.GraphicTShirt = 0
	return desc
end

local function weld(part: BasePart, to: BasePart, offset: CFrame)
	part.CFrame = to.CFrame * offset
	local w = Instance.new("WeldConstraint")
	w.Part0 = to
	w.Part1 = part
	w.Parent = part
end

local function makePart(
	name: string,
	size: Vector3,
	color: Color3,
	material: Enum.Material,
	shape: Enum.PartType?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = material
	p.Shape = shape or Enum.PartType.Block
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CastShadow = false
	return p
end

local function addSignatureParts(character: Model, def: CharacterConfig.CharacterDef, hasCore: boolean)
	local a = def.Appearance
	local head = character:FindFirstChild("Head") :: BasePart?
	local torso = (character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")) :: BasePart?
	local arm = (character:FindFirstChild("LeftLowerArm") or character:FindFirstChild("Left Arm")) :: BasePart?
	local folder = Instance.new("Folder")
	folder.Name = "Signature"
	folder.Parent = character

	if head then
		local hair = makePart("Hair", Vector3.new(1.35, 0.9, 1.35), rgb(a.Hair), Enum.Material.SmoothPlastic)
		weld(hair, head, CFrame.new(0, 0.45, 0.1))
		hair.Parent = folder
		local fringe =
			makePart("HairFringe", Vector3.new(1.3, 0.35, 0.4), rgb(a.Hair), Enum.Material.SmoothPlastic)
		weld(fringe, head, CFrame.new(0.1, 0.3, -0.5) * CFrame.Angles(math.rad(-15), 0, math.rad(8)))
		fringe.Parent = folder
	end
	if torso then
		-- Scarf (Aaron's red scarf; other characters use their accent colour).
		local scarf = makePart("Scarf", Vector3.new(1.7, 0.4, 1.2), rgb(a.Accent), Enum.Material.Fabric)
		weld(scarf, torso, CFrame.new(0, torso.Size.Y / 2 - 0.1, 0))
		scarf.Parent = folder
		local tail = makePart("ScarfTail", Vector3.new(0.4, 1.1, 0.15), rgb(a.Accent), Enum.Material.Fabric)
		weld(tail, torso, CFrame.new(0.45, torso.Size.Y / 2 - 0.7, 0.65) * CFrame.Angles(math.rad(12), 0, 0))
		tail.Parent = folder
	end
	-- Only Aaron wears the Time Core.
	if arm and def.Id == CharacterConfig.MandatoryCharacter then
		local core = makePart(
			"TimeCore",
			Vector3.new(0.35, 0.75, 0.75),
			rgb(a.CoreGlow),
			Enum.Material.Neon,
			Enum.PartType.Cylinder
		)
		weld(core, arm, CFrame.new(-arm.Size.X / 2 - 0.05, -0.15, 0))
		core.Transparency = if hasCore then 0 else 1
		core:SetAttribute("TimeCore", true)
		local light = Instance.new("PointLight")
		light.Color = rgb(a.CoreGlow)
		light.Range = 6
		light.Brightness = 1.2
		light.Enabled = hasCore
		light.Parent = core
		core.Parent = folder
	end
end

-- Show or hide the wrist device when the Time Core is acquired.
function CharacterService.RefreshTimeCore(player: Player)
	local data = PlayerDataService.Get(player)
	local character = player.Character
	if not data or not character then
		return
	end
	local signature = character:FindFirstChild("Signature")
	local core = signature and signature:FindFirstChild("TimeCore") :: BasePart?
	if core then
		core.Transparency = if data.HasTimeCore then 0 else 1
		local light = core:FindFirstChildOfClass("PointLight")
		if light then
			light.Enabled = data.HasTimeCore
		end
	end
end

-- Loads the character and yields until it exists. Returns the model or nil.
function CharacterService.Spawn(player: Player): Model?
	local data = PlayerDataService.Get(player)
	if not data then
		return nil
	end
	local def = CharacterConfig.Get(data.ActiveCharacter)
		or CharacterConfig.Get(CharacterConfig.DefaultCharacter)
	assert(def, "default character missing")

	local ok, err = pcall(function()
		player:LoadCharacterWithHumanoidDescription(buildDescription(def))
	end)
	if not ok then
		warn("[Character] description load failed, using avatar: " .. tostring(err))
		player:LoadCharacter()
	end
	local character = player.Character
	if not character then
		return nil
	end
	local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
	if not humanoid then
		return nil
	end
	humanoid.WalkSpeed = GameConfig.Movement.WalkSpeed
	humanoid.UseJumpPower = true
	humanoid.JumpPower = GameConfig.Movement.JumpPower
	character:SetAttribute("CharacterId", def.Id)
	addSignatureParts(character, def, data.HasTimeCore)
	return character
end

function CharacterService.Init(services: any)
	SecurityService.Connect(Constants.Remotes.RequestCharacterSwitch, function(player: Player, rawId: any)
		local target = SecurityService.String(rawId, 32)
		local data = PlayerDataService.Get(player)
		local session = SessionService.Get(player)
		if not target or not data or not session.InLevel then
			return
		end
		local checkpointPos = services.CheckpointService.GetActivePosition(player)
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local atCheckpoint = checkpointPos ~= nil
			and root ~= nil
			and (root.Position - checkpointPos).Magnitude <= GameConfig.Switching.CheckpointRadius
		local ok, reason = SwitchRules.CanSwitch({
			Target = target,
			Current = data.ActiveCharacter,
			Unlocked = ProgressionService.EffectiveUnlocks(player),
			KnownCharacters = CharacterConfig.Characters,
			SwitchesUsed = session.SwitchesUsed,
			MaxSwitches = GameConfig.Switching.MaxSwitchesPerLevel,
			AtCheckpoint = atCheckpoint,
		})
		if not ok then
			Remotes.Get(Constants.Remotes.Notify):FireClient(player, "SwitchRefused", reason)
			return
		end
		session.SwitchesUsed += 1
		-- The debug unlock is in memory only; save the character only if it is
		-- really unlocked so the save never holds a character it can't load.
		data.ActiveCharacter = target
		if data.UnlockedCharacters[target] then
			PlayerDataService.MarkDirty(player)
		end
		-- Only Aaron carries the Time Core: everyone else sees the Present.
		if target ~= CharacterConfig.MandatoryCharacter then
			services.TimeService.Reset(player)
		end
		ProgressionService.PushSnapshot(player)
		local left = GameConfig.Switching.MaxSwitchesPerLevel - session.SwitchesUsed
		Remotes.Get(Constants.Remotes.Notify):FireClient(player, "Switched", ("%s|%d"):format(target, left))
		-- Respawn at the same checkpoint as the new character. Puzzle progress
		-- is stored on the server, so nothing is reset.
		services.LevelService.Respawn(player, "Switch")
	end, { Rate = 1, Burst = 2 })
end

return CharacterService
