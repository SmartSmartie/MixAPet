--!strict
-- HybridRecipe - the deterministic recipe + portmanteau namer (ADR:
-- "Deterministic hybrids with inherited mutations"). PURE: no Instances, no
-- services, no RNG - the same pair always resolves to the same species,
-- which is what makes the Index, first-discovery credits and "ALL 64"
-- videos possible.
--
-- Rules encoded here:
--   1. Ordered pairs are distinct: Cat+Shark != Shark+Cat (64 species).
--   2. Hybrid x anything never makes a new species - it re-rolls mutations
--      on parent A's species (generation is cosmetic).
--   3. Same base species twice re-rolls mutations on that species.
--   4. Hybrid tier = ceil(avg(parent tiers)) + 1, capped at Mythic (Tiers).
--   5. Name = prefix(A) .. suffix(B), NameOverrides first.
--   6. Body from A, palette from B, one signature accessory from each.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Species = require(Shared.Data.Species)
local Tiers = require(Shared.Data.Tiers)

local NameOverrides = require(script.Parent.Parent.Data.NameOverrides)

export type ParentInfo = {
	speciesId: string, -- base species id, or a hybrid id like "Cat|Shark"
	generation: number, -- 0 = hatched base pet
}

export type RecipeResult = {
	speciesId: string, -- "Cat|Shark" for hybrids, base id for re-rolls
	displayName: string,
	tier: string,
	bodySpeciesId: string, -- body from parent A's base line
	paletteSpeciesId: string, -- palette from parent B's base line
	accessoryIds: { string }, -- one signature accessory from each parent
	isNewSpecies: boolean, -- false when the mix re-rolls instead
}

local HybridRecipe = {}

-- A hybrid id is "A|B"; its base line (for body/palette/re-roll purposes)
-- is the FIRST parent - body from A is the recognisable half.
function HybridRecipe.baseLineOf(speciesId: string): string
	local bar = string.find(speciesId, "|", 1, true)
	if bar == nil then
		return speciesId
	end
	return string.sub(speciesId, 1, bar - 1)
end

function HybridRecipe.isHybridId(speciesId: string): boolean
	return string.find(speciesId, "|", 1, true) ~= nil
end

local function defFor(baseId: string)
	local def = Species[baseId]
	if def == nil then
		error(`[HybridRecipe] unknown base species "{baseId}"`, 2)
	end
	return def
end

-- Resolve a base pair's display name: overrides first, else composition.
function HybridRecipe.nameFor(baseA: string, baseB: string): string
	local override = NameOverrides[`{baseA}|{baseB}`]
	if override ~= nil then
		return override
	end
	local composed = defFor(baseA).prefix .. defFor(baseB).suffix
	-- Capitalise exactly the first letter; syllables control the rest.
	return string.upper(string.sub(composed, 1, 1)) .. string.sub(composed, 2)
end

-- The Mixer's one question: what comes out of this pair?
function HybridRecipe.resolve(parentA: ParentInfo, parentB: ParentInfo): RecipeResult
	local baseA = HybridRecipe.baseLineOf(parentA.speciesId)
	local baseB = HybridRecipe.baseLineOf(parentB.speciesId)
	local defA = defFor(baseA)
	local defB = defFor(baseB)

	local eitherIsHybrid = HybridRecipe.isHybridId(parentA.speciesId) or HybridRecipe.isHybridId(parentB.speciesId)
	local samePair = baseA == baseB

	if eitherIsHybrid or samePair then
		-- Re-roll on parent A's species: same species out, fresh mutation
		-- roll (the caller does the rolling; this is the recipe only).
		local resolvedId = parentA.speciesId
		local resolvedBase = baseA
		local isHybrid = HybridRecipe.isHybridId(resolvedId)
		local displayName: string
		local tier: string
		if isHybrid then
			local bar = string.find(resolvedId, "|", 1, true) :: number
			local otherBase = string.sub(resolvedId, bar + 1)
			displayName = HybridRecipe.nameFor(resolvedBase, otherBase)
			tier = Tiers.hybridTier(defFor(resolvedBase).tier, defFor(otherBase).tier)
		else
			displayName = defA.displayName
			tier = defA.tier
		end
		return {
			speciesId = resolvedId,
			displayName = displayName,
			tier = tier,
			bodySpeciesId = resolvedBase,
			paletteSpeciesId = if isHybrid
				then string.sub(resolvedId, (string.find(resolvedId, "|", 1, true) :: number) + 1)
				else resolvedBase,
			accessoryIds = { defA.accessoryId },
			isNewSpecies = false,
		}
	end

	-- Two distinct base pets: a true hybrid.
	return {
		speciesId = `{baseA}|{baseB}`,
		displayName = HybridRecipe.nameFor(baseA, baseB),
		tier = Tiers.hybridTier(defA.tier, defB.tier),
		bodySpeciesId = baseA,
		paletteSpeciesId = baseB,
		accessoryIds = { defA.accessoryId, defB.accessoryId },
		isNewSpecies = true,
	}
end

return HybridRecipe
