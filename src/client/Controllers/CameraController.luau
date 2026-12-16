--!strict
-- CameraController.luau
-- Cinematic side-view camera.
--   Mode "Follow": tracks the character from +Z, with look-ahead in the facing
--     direction, frame-rate independent smoothing and per-level bounds.
--   Mode "Menu": slow drift across the level behind the main menu.
--   PlayShot(): tween to a fixed framing for a story moment, then return.
-- No camera shake anywhere; Reduced Motion makes movement snappier and skips
-- the menu drift.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local LevelConfig = require(Shared.Config.LevelConfig)

local ClientState = require(script.Parent.Parent.ClientState)

local CameraController = {}

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local Cfg = GameConfig.Camera

local mode = "Menu"
local focus = Vector3.new(0, 6, 0)
local facing = 1
local shot: { from: CFrame, to: CFrame, start: number, duration: number, hold: number }? = nil
local menuTime = 0

local function bounds()
	local def = LevelConfig.Get(if ClientState.LevelId > 0 then ClientState.LevelId else 1)
	return def and def.CameraBounds
end

local function clampFocus(p: Vector3): Vector3
	local b = bounds()
	if not b then
		return p
	end
	return Vector3.new(math.clamp(p.X, b.MinX, b.MaxX), math.clamp(p.Y, b.MinY, b.MaxY), p.Z)
end

local function followCFrame(target: Vector3): CFrame
	local zoom = ClientState.Settings.CameraZoom
	local eye = target + Vector3.new(0, Cfg.Height * zoom, Cfg.Distance * zoom)
	return CFrame.lookAt(eye, target + Vector3.new(0, 1, 0))
end

function CameraController.SetMode(newMode: string)
	mode = newMode
	if newMode == "Follow" then
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root then
			focus = clampFocus(root.Position)
		end
	end
end

-- Frame a story moment: `target` is looked at from the side, slightly closer.
function CameraController.PlayShot(target: Vector3, duration: number, hold: number)
	local to = CFrame.lookAt(target + Vector3.new(0, 4, 26), target)
	shot = { from = camera.CFrame, to = to, start = os.clock(), duration = duration, hold = hold }
end

function CameraController.Init()
	camera.FieldOfView = Cfg.FieldOfView
	RunService:BindToRenderStep("TF_Camera", Enum.RenderPriority.Camera.Value + 1, function(dt)
		if camera.CameraType ~= Enum.CameraType.Scriptable then
			camera.CameraType = Enum.CameraType.Scriptable
		end
		local reduced = ClientState.Settings.ReducedMotion

		if shot then
			local s = shot
			local t = os.clock() - s.start
			if t <= s.duration then
				local alpha = if reduced then 1 else math.sin(math.min(t / s.duration, 1) * math.pi / 2)
				camera.CFrame = s.from:Lerp(s.to, alpha)
				return
			elseif t <= s.duration + s.hold then
				camera.CFrame = s.to
				return
			end
			shot = nil
		end

		if mode == "Menu" then
			menuTime += if reduced then 0 else dt
			local x = 40 + math.sin(menuTime * 0.05) * 60
			camera.CFrame = CFrame.lookAt(Vector3.new(x, 16, 60), Vector3.new(x + 20, 8, -10))
			return
		end

		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not root then
			return
		end
		local vx = root.AssemblyLinearVelocity.X
		if math.abs(vx) > 2 then
			facing = if vx > 0 then 1 else -1
		end
		local target = clampFocus(root.Position + Vector3.new(facing * Cfg.LookAhead, 0, 0))
		local smoothing = if reduced then Cfg.ReducedMotionSmoothing else Cfg.Smoothing
		local alpha = 1 - math.exp(-smoothing * dt)
		focus = focus:Lerp(target, alpha)
		camera.CFrame = followCFrame(focus)
	end)
end

return CameraController
