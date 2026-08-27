--!strict
-- Runs every spec in order and prints a summary. Returns true if all green.
-- Add new specs to SPECS; order matters only where a spec depends on world
-- state another spec sets up (avoid that where possible).

local ServerScriptService = game:GetService("ServerScriptService")

local Tests = ServerScriptService:WaitForChild("Tests")
local Harness = require(Tests.Harness)

local SPECS = {
	"SmokeSpec",
	"RateLimiterSpec",
	"HybridRecipeSpec",
	"MutationInheritanceSpec",
	"FunnelSpec",
	"DataSpec",
	"EconomySpec",
	"PetAssemblerSpec",
}

return function(): boolean
	Harness.reset()
	for _, name in SPECS do
		local module = Tests:FindFirstChild(name)
		if module == nil then
			error(`[RunAll] spec "{name}" not found under ServerScriptService.Tests`, 0)
		end
		local spec = require(module :: ModuleScript) :: (typeof(Harness)) -> ()
		spec(Harness)
	end
	return Harness.summary()
end
