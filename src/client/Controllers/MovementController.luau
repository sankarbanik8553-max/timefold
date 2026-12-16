--!strict
-- MovementController.luau
-- Side-view movement on top of Roblox's default controls:
-- * Input from the default ControlModule (keyboard, gamepad, mobile thumbstick)
--   is reduced to its left/right component and applied along world X.
-- * The character is held on the lane plane Z = LaneZ.
-- * Run speed while the Run action is held (touch: toggle button).
-- * Jump / landing events for audio and effects.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)

local ClientState = require(script.Parent.Parent.ClientState)
local InputController = require(script.Parent.InputController)

local MovementController = {}

local player = Players.LocalPlayer
local controls: any = nil
local running = false
local touchRunToggle = false
local humanoid: Humanoid? = nil
local root: BasePart? = nil

local M = GameConfig.Movement

local function bindCharacter(character: Model)
	humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
	root = character:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	if not humanoid then
		return
	end
	local h = humanoid :: Humanoid
	h.StateChanged:Connect(function(_, new)
		if new == Enum.HumanoidStateType.Landed then
			ClientState.Landed:Fire()
		elseif new == Enum.HumanoidStateType.Jumping then
			ClientState.Jumped:Fire()
		end
	end)
end

function MovementController.SetTouchRun(enabled: boolean)
	touchRunToggle = enabled
end

function MovementController.IsRunning(): boolean
	return running or touchRunToggle
end

function MovementController.Init()
	local ok, playerModule = pcall(function()
		return require(
				player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule") :: ModuleScript
			) :: any
	end)
	if ok then
		controls = playerModule:GetControls()
	else
		warn("[Movement] PlayerModule unavailable; side-view input override disabled")
	end

	InputController.Action:Connect(function(name, state)
		if name == "Run" then
			running = state == "Begin"
		end
	end)

	if player.Character then
		task.spawn(bindCharacter, player.Character)
	end
	player.CharacterAdded:Connect(bindCharacter)

	-- Runs after the default ControlModule (bound at RenderPriority.Input), so
	-- this Move call is the one the Humanoid uses this frame.
	RunService:BindToRenderStep("TF_SideViewMove", Enum.RenderPriority.Input.Value + 1, function()
		local h = humanoid
		if not h or not h.Parent then
			return
		end
		local moveX = 0
		if controls and not ClientState.InputLocked then
			local vector: Vector3 = controls:GetMoveVector()
			moveX = vector.X
			if math.abs(moveX) < 0.15 then
				moveX = 0
			end
		end
		h:Move(Vector3.new(moveX, 0, 0), false)
		h.WalkSpeed = if MovementController.IsRunning() then M.RunSpeed else M.WalkSpeed
		if ClientState.InputLocked then
			h.Jump = false
		end
	end)

	-- Lane lock: remove sideways drift without fighting the physics solver.
	RunService.Heartbeat:Connect(function()
		local r = root
		if not r or not r.Parent or r.Anchored then
			return
		end
		local offset = M.LaneZ - r.Position.Z
		if math.abs(offset) > 4 then
			r.CFrame = r.CFrame + Vector3.new(0, 0, offset)
			return
		end
		local v = r.AssemblyLinearVelocity
		r.AssemblyLinearVelocity = Vector3.new(v.X, v.Y, offset * M.LaneCorrectionSpeed)
	end)
end

return MovementController
