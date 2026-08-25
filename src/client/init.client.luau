--!strict
-- Client entry point. Rojo maps src/client -> StarterPlayer.StarterPlayerScripts.Game (a LocalScript).
-- Controllers live under this script as ModuleScripts and are started here.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RemoteDefinitions = require(Shared.Network.RemoteDefinitions)

-- Input heartbeat: one ping per 30 s of real input, drives idle decay server-side.
local activityPing = RemoteDefinitions.getRemote("ActivityPing") :: RemoteEvent
local lastPing = 0
UserInputService.InputBegan:Connect(function(_input, processed)
	if processed then
		return
	end
	local now = os.clock()
	if now - lastPing >= 30 then
		lastPing = now
		activityPing:FireServer()
	end
end)

require(script.Controllers.GreyboxUI).start()
require(script.Controllers.EggFX).start()

print("[MixAPet] client booted")
