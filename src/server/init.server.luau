--!strict
-- Server entry point. Rojo maps src/server -> ServerScriptService.Game (a Script).
-- The ONLY Script on the server; everything else is ModuleScripts.
-- Creates the remotes from the catalog, then boots the service registry.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RemoteDefinitions = require(Shared.Network.RemoteDefinitions)

local remotesFolder = Instance.new("Folder")
remotesFolder.Name = RemoteDefinitions.FOLDER_NAME
remotesFolder.Parent = ReplicatedStorage
RemoteDefinitions.createRemotes(remotesFolder)

local Registry = require(script.Registry)
Registry.start()

print("[MixAPet] server booted")
