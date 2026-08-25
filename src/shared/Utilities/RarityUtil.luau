--!strict
-- Weighted pick over a { [key]: weight } table with an injectable Random.
-- Iteration order over a hash table is not stable, so callers that need
-- reproducible rolls should pass an ordered array via pickFromArray.

local RarityUtil = {}

local defaultRng = Random.new()

function RarityUtil.pick(weights: { [string]: number }, rng: Random?): string?
	local r = rng or defaultRng
	local total = 0
	for _, w in weights do
		total += w
	end
	if total <= 0 then
		return nil
	end
	local roll = r:NextNumber() * total
	local last: string? = nil
	for key, w in weights do
		roll -= w
		last = key
		if roll <= 0 then
			return key
		end
	end
	return last
end

export type WeightedEntry = { id: string, weight: number }

-- Ordered version: stable, and the floating-point residue lands on the LAST
-- entry, so author tables rarest-last.
function RarityUtil.pickFromArray(entries: { WeightedEntry }, rng: Random?): string?
	local r = rng or defaultRng
	local total = 0
	for _, e in entries do
		total += e.weight
	end
	if total <= 0 or #entries == 0 then
		return nil
	end
	local roll = r:NextNumber() * total
	for _, e in entries do
		roll -= e.weight
		if roll <= 0 then
			return e.id
		end
	end
	return entries[#entries].id
end

-- For the odds display: weight/total per entry, summing to 100.
function RarityUtil.oddsPercent(entries: { WeightedEntry }): { [string]: number }
	local total = 0
	for _, e in entries do
		total += e.weight
	end
	local out = {}
	for _, e in entries do
		out[e.id] = if total > 0 then e.weight / total * 100 else 0
	end
	return out
end

return RarityUtil
