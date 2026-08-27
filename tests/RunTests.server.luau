--!strict
-- The suite gate. Present only when dev.project.json is served.
-- Runs ONLY if ServerScriptService has the attribute RunTests = true.
-- Never remove the gate: an auto-running suite once played the game on a real
-- account and inflated its profile (vault: "An auto-running test suite
-- mutates live player state").

local ServerScriptService = game:GetService("ServerScriptService")

if ServerScriptService:GetAttribute("RunTests") ~= true then
	print("[Tests] RunTests attribute is not true; suite skipped")
	return
end

-- Let the Game script finish booting first. Poll instead of a fixed wait:
-- a 1s guess lost the race once when DataStore boot ran long, turning the
-- SmokeSpec Registry check into a false red. 15s cap so a genuinely stuck
-- boot still fails loudly in SmokeSpec.
local Registry = require((ServerScriptService:WaitForChild("Game") :: Instance):WaitForChild("Registry"))
local deadline = os.clock() + 15
while not Registry.isStarted() and os.clock() < deadline do
	task.wait(0.25)
end

local ok = require(script.Parent.RunAll)()
if not ok then
	warn("[Tests] SUITE RED")
end
