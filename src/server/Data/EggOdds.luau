--!strict
-- Egg species odds. SERVER-ONLY: these are roll weights. What the CLIENT
-- shows on an odds card comes from RarityUtil.oddsPercent over these same
-- tables, served by the owning service - one source, disclosed by policy,
-- never duplicated in shared data.
--
-- Weights are percents from design doc s6. "Retune weights, never reorder."

export type OddsEntry = { id: string, weight: number }

local EggOdds = {}

-- The grey-box free pad guarantees the first-60-seconds script: a stranger
-- must end up holding two DIFFERENT common species with zero instructions.
-- Roll odds only apply from the third egg on.
EggOdds.STARTER_SEQUENCE = { "Cat", "Frog" }

-- Meadow wild eggs (the free zone). Shark at 2% is the pond-only drop that
-- keeps the thumbnail hybrid reachable at launch.
EggOdds.MEADOW = {
	{ id = "Cat", weight = 44 },
	{ id = "Frog", weight = 30 },
	{ id = "Bee", weight = 19 },
	{ id = "Mushroom", weight = 5 },
	{ id = "Shark", weight = 2 },
}

-- Basic Egg in the shop ($25). Never blocks: worst case a player buys their
-- way to a mixable pair.
EggOdds.BASIC_SHOP = {
	{ id = "Cat", weight = 55 },
	{ id = "Frog", weight = 35 },
	{ id = "Bee", weight = 9 },
	{ id = "Mushroom", weight = 1 },
}

return EggOdds
