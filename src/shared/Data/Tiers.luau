--!strict
-- Tier ladder. ORDER IS THE DATA: hybrid tier math, mix timers and step-up
-- logic all index into this list, so retune values, never reorder.

export type TierName = "Common" | "Uncommon" | "Rare" | "Epic" | "Legendary" | "Mythic"

local Tiers = {}

Tiers.ORDER = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic" }

-- Nameplate / pedestal-ring colours (design doc s6: grey/green/blue/purple/
-- orange/red; Secret's black-rainbow arrives with Tri-Mix).
Tiers.COLOR = {
	Common = Color3.fromRGB(178, 178, 178),
	Uncommon = Color3.fromRGB(88, 200, 108),
	Rare = Color3.fromRGB(66, 138, 245),
	Epic = Color3.fromRGB(168, 85, 235),
	Legendary = Color3.fromRGB(245, 150, 40),
	Mythic = Color3.fromRGB(232, 56, 56),
}

-- Base model scale per tier (Common x1.0 -> Mythic x1.5, design doc s6).
Tiers.SIZE_SCALE = {
	Common = 1.0,
	Uncommon = 1.1,
	Rare = 1.2,
	Epic = 1.3,
	Legendary = 1.4,
	Mythic = 1.5,
}

local indexByName: { [string]: number } = {}
for i, name in Tiers.ORDER do
	indexByName[name] = i
end

function Tiers.indexOf(name: string): number
	local index = indexByName[name]
	if index == nil then
		error(`[Tiers] unknown tier "{name}"`, 2)
	end
	return index
end

function Tiers.byIndex(index: number): TierName
	return Tiers.ORDER[math.clamp(index, 1, #Tiers.ORDER)]
end

-- Hybrid tier rule (design doc s6): round-UP of the parents' average, +1,
-- capped at Mythic. Cat(1)+Frog(1) -> Uncommon; Shark(4)+Dragon(5) -> Mythic.
function Tiers.hybridTier(tierA: string, tierB: string): TierName
	local avg = (Tiers.indexOf(tierA) + Tiers.indexOf(tierB)) / 2
	return Tiers.byIndex(math.ceil(avg) + 1)
end

return Tiers
