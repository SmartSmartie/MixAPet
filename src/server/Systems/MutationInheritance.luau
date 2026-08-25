--!strict
-- MutationInheritance - the inheritance roll (ADR: run 3's rule).
--
--   - one parent carries a mutation  -> 50% pass
--   - both parents share it          -> 100% pass, 25% chance to step UP
--     one ladder tier ("two Goldens can make a Rainbow")
--   - pass-down decays 10% per CHILD generation (gen 1 full, gen 2 x0.9...)
--     so Golden does not become the default by day 3
--   - max 3 stacked, no duplicates
--
-- PURE: injectable RNG (a `Random` instance) so the specs pin every branch;
-- never mutates its inputs (the Magic Mailroom lesson worth keeping from
-- PackageMutationV2).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Mutations = require(Shared.Data.Mutations)

local MutationInheritance = {}

-- Fresh hatch roll (wild/basic eggs): each mutation rolls independently at
-- its disclosed base odds, rarest last so a lucky run keeps its rarest
-- three. The Index shows exactly these numbers.
function MutationInheritance.rollHatch(rng: Random): { string }
	local out: { string } = {}
	for _, id in Mutations.ORDER do
		if #out >= Mutations.MAX_STACKED then
			break
		end
		local def = Mutations.DEFS[id]
		if rng:NextNumber() * 100 < def.baseRollPercent then
			table.insert(out, id)
		end
	end
	return out
end

-- The decay factor for a child of this generation. Generation 1 (base x
-- base) inherits at full strength; each generation after loses 10%.
function MutationInheritance.decayFactor(childGeneration: number): number
	local steps = math.max(childGeneration - 1, 0)
	return math.max(1 - (Mutations.GENERATION_DECAY_PERCENT / 100) * steps, 0)
end

-- The Mixer's inheritance roll.
-- parentsA/parentsB: the parents' mutation id lists. childGeneration: the
-- child's generation number (max(parent gens) + 1 at the call site).
-- Returns a NEW list, capped at MAX_STACKED, ladder-ordered.
function MutationInheritance.rollInheritance(
	parentA: { string },
	parentB: { string },
	childGeneration: number,
	rng: Random
): { string }
	local setA: { [string]: boolean } = {}
	for _, id in parentA do
		setA[id] = true
	end
	local setB: { [string]: boolean } = {}
	for _, id in parentB do
		setB[id] = true
	end

	local decay = MutationInheritance.decayFactor(childGeneration)
	local inherited: { [string]: boolean } = {}

	-- Walk the ladder so the output order is stable and step-ups from a
	-- lower tier are decided before we reach the tier above.
	for _, id in Mutations.ORDER do
		local inA, inB = setA[id] == true, setB[id] == true
		if not inA and not inB then
			continue
		end
		local passPercent = if inA and inB then 100 else Mutations.INHERIT_PERCENT
		if rng:NextNumber() * 100 >= passPercent * decay then
			continue
		end
		local resultId = id
		if inA and inB and rng:NextNumber() * 100 < Mutations.SHARED_STEP_UP_PERCENT then
			resultId = Mutations.stepUp(id)
		end
		inherited[resultId] = true
	end

	local out: { string } = {}
	for _, id in Mutations.ORDER do
		if inherited[id] then
			table.insert(out, id)
			if #out >= Mutations.MAX_STACKED then
				break
			end
		end
	end
	return out
end

return MutationInheritance
