--!strict
-- Remotes.luau
-- The server creates one RemoteEvent per name in Constants.Remotes inside
-- ReplicatedStorage.Remotes. Clients wait for them. All traffic is events;
-- there are no RemoteFunctions, so a client can never block a server thread.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Constants = require(script.Parent.Parent.Constants)

local FOLDER_NAME = "Remotes"
local Remotes = {}

local folder: Folder? = nil

function Remotes.Setup()
	assert(RunService:IsServer(), "Remotes.Setup is server-only")
	local existing = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
	local f = if existing and existing:IsA("Folder") then existing else Instance.new("Folder")
	f.Name = FOLDER_NAME
	for _, name in Constants.Remotes do
		if not f:FindFirstChild(name) then
			local remote = Instance.new("RemoteEvent")
			remote.Name = name
			remote.Parent = f
		end
	end
	f.Parent = ReplicatedStorage
	folder = f
end

function Remotes.Get(name: string): RemoteEvent
	assert((Constants.Remotes :: any)[name] == name, "Unknown remote " .. name)
	if not folder then
		folder = ReplicatedStorage:WaitForChild(FOLDER_NAME) :: Folder
	end
	return (folder :: Folder):WaitForChild(name) :: RemoteEvent
end

return Remotes
