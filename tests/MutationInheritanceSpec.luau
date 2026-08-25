--!strict
-- MutationInheritance: every branch pinned with a scripted RNG. The fake
-- pops values in call order, so each assertion documents exactly which roll
-- it is deciding.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- Duck-typed Random: rollInheritance only calls :NextNumber().
local function scriptedRng(values: { number }): Random
	local i = 0
	return {
		NextNumber = function(_self): number
			i += 1
			return values[i] or error(`scripted RNG ran out of values at call {i}`, 2)
		end,
	} :: any
end

return function(H)
	local Game = ServerScriptService:WaitForChild("Game") :: Instance
	local MutationInheritance = require((Game:WaitForChild("Systems") :: Instance):WaitForChild("MutationInheritance"))
	local Mutations = require((ReplicatedStorage:WaitForChild("Shared") :: Instance).Data.Mutations)

	H.describe("MutationInheritance.rollInheritance", function()
		H.it("one parent's mutation passes under 50% and fails over it", function()
			-- gen 1, single-parent Shiny: one pass roll each run.
			local passed = MutationInheritance.rollInheritance({ "Shiny" }, {}, 1, scriptedRng({ 0.49 }))
			H.equal(#passed, 1)
			H.equal(passed[1], "Shiny")
			local failed = MutationInheritance.rollInheritance({ "Shiny" }, {}, 1, scriptedRng({ 0.51 }))
			H.equal(#failed, 0)
		end)

		H.it("a shared mutation always passes at generation 1", function()
			-- pass roll 0.99 would fail 50% but not 100%; step-up roll 0.9 declines.
			local result = MutationInheritance.rollInheritance(
				{ "Golden" },
				{ "Golden" },
				1,
				scriptedRng({ 0.99, 0.9 })
			)
			H.equal(result[1], "Golden")
		end)

		H.it("a shared mutation steps up one tier 25% of the time", function()
			-- pass 0.0, step-up 0.2 -> 20 < 25 steps Golden up to Rainbow.
			local result = MutationInheritance.rollInheritance({ "Golden" }, { "Golden" }, 1, scriptedRng({ 0.0, 0.2 }))
			H.equal(result[1], "Rainbow")
		end)

		H.it("Void cannot step past the top of the ladder", function()
			local result = MutationInheritance.rollInheritance({ "Void" }, { "Void" }, 1, scriptedRng({ 0.0, 0.0 }))
			H.equal(result[1], "Void")
		end)

		H.it("pass-down decays 10% per generation", function()
			-- gen 2 -> factor 0.9: single-parent threshold becomes 45%.
			local passed = MutationInheritance.rollInheritance({ "Shiny" }, {}, 2, scriptedRng({ 0.44 }))
			H.equal(#passed, 1)
			local failed = MutationInheritance.rollInheritance({ "Shiny" }, {}, 2, scriptedRng({ 0.46 }))
			H.equal(#failed, 0)
		end)

		H.it("stacks cap at MAX_STACKED", function()
			local shared = { "Shiny", "Giant", "Frozen", "Golden" }
			-- 4 shared mutations, all pass (0.0), no step-ups (0.9).
			local rolls = { 0.0, 0.9, 0.0, 0.9, 0.0, 0.9, 0.0, 0.9 }
			local result = MutationInheritance.rollInheritance(shared, shared, 1, scriptedRng(rolls))
			H.equal(#result, Mutations.MAX_STACKED)
		end)

		H.it("never mutates its inputs", function()
			local parentA = { "Shiny", "Golden" }
			local parentB = { "Golden" }
			MutationInheritance.rollInheritance(parentA, parentB, 1, scriptedRng({ 0.0, 0.0, 0.0, 0.0 }))
			H.equal(#parentA, 2)
			H.equal(#parentB, 1)
			H.equal(parentA[1], "Shiny")
		end)
	end)

	H.describe("MutationInheritance.rollHatch", function()
		H.it("rolls each mutation at its disclosed base odds", function()
			-- Shiny (6%): 0.05 -> 5 < 6 passes; everything else 0.99 fails.
			local result = MutationInheritance.rollHatch(scriptedRng({ 0.05, 0.99, 0.99, 0.99, 0.99, 0.99 }))
			H.equal(#result, 1)
			H.equal(result[1], "Shiny")
		end)

		H.it("a clean roll yields a plain pet", function()
			local result = MutationInheritance.rollHatch(scriptedRng({ 0.99, 0.99, 0.99, 0.99, 0.99, 0.99 }))
			H.equal(#result, 0)
		end)
	end)

	H.describe("Mutations data", function()
		H.it("the ladder and the defs agree", function()
			for _, id in Mutations.ORDER do
				H.notNil(Mutations.DEFS[id], `def for {id}`)
			end
			H.equal(#Mutations.ORDER, 6)
		end)
	end)
end
