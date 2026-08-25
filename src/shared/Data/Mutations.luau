--!strict
-- The 6 mutations (design doc s6). Client-visible BY POLICY: paid-random
-- rules require odds shown before purchase, and the Index shows base rolls -
-- so multipliers and odds are disclosed data, not secrets.
--
-- ORDER IS THE DATA: step-up ("two Goldens make a Rainbow") moves one index
-- up this ladder. Retune numbers, never reorder.

export type MutationDef = {
	id: string,
	displayName: string,
	multiplier: number,
	baseRollPercent: number, -- chance per hatch, shown in the Index
	visual: string, -- documentation for the art pass; not runtime-read
}

local Mutations = {}

Mutations.ORDER = { "Shiny", "Giant", "Frozen", "Golden", "Rainbow", "Void" }

Mutations.MAX_STACKED = 3 -- multiplicative; Golden Giant Frozen = x30
Mutations.SHARED_STEP_UP_PERCENT = 25 -- both parents share it -> 25% step-up
Mutations.INHERIT_PERCENT = 50 -- one parent carries it
Mutations.GENERATION_DECAY_PERCENT = 10 -- pass-down decays 10% per generation

Mutations.DEFS = {
	Shiny = {
		id = "Shiny",
		displayName = "Shiny",
		multiplier = 1.5,
		baseRollPercent = 6,
		visual = "sparkle particles",
	},
	Giant = { id = "Giant", displayName = "Giant", multiplier = 2, baseRollPercent = 3, visual = "1.6x scale" },
	Frozen = {
		id = "Frozen",
		displayName = "Frozen",
		multiplier = 3,
		baseRollPercent = 1.5,
		visual = "ice tint + mist",
	},
	Golden = {
		id = "Golden",
		displayName = "Golden",
		multiplier = 5,
		baseRollPercent = 0.8,
		visual = "gold material + glow",
	},
	Rainbow = {
		id = "Rainbow",
		displayName = "Rainbow",
		multiplier = 10,
		baseRollPercent = 0.15,
		visual = "hue cycle",
	},
	Void = {
		id = "Void",
		displayName = "Void",
		multiplier = 25,
		baseRollPercent = 0.02,
		visual = "black with purple particles",
	},
}

local indexById: { [string]: number } = {}
for i, id in Mutations.ORDER do
	indexById[id] = i
end

function Mutations.indexOf(id: string): number
	local index = indexById[id]
	if index == nil then
		error(`[Mutations] unknown mutation "{id}"`, 2)
	end
	return index
end

-- One tier up the ladder; Void stays Void.
function Mutations.stepUp(id: string): string
	return Mutations.ORDER[math.min(Mutations.indexOf(id) + 1, #Mutations.ORDER)]
end

return Mutations
