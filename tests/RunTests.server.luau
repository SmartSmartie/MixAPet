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

-- Let the Game script finish booting first.
task.wait(1)

local ok = require(script.Parent.RunAll)()
if not ok then
	warn("[Tests] SUITE RED")
end
