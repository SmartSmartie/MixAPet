--!strict
-- Economy math: pedestal income gating and the pedestal price ladder.
-- Pure reads only - no live profile is touched.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

return function(H)
	local Game = ServerScriptService:WaitForChild("Game") :: Instance
	local Services = Game:WaitForChild("Services") :: Instance
	local EconomyService = require(Services:WaitForChild("EconomyService"))
	local WorldService = require(Services:WaitForChild("WorldService"))
	local GameConfig = require((ReplicatedStorage:WaitForChild("Shared") :: Instance).Config.GameConfig)

	H.describe("EconomyService.incomePerSecond", function()
		H.it("sums tier income for pets on unlocked pedestals", function()
			local pets = {
				{ standSlot = 1, tier = "Common" }, -- 1/s
				{ standSlot = 2, tier = "Uncommon" }, -- 5/s
			}
			H.equal(EconomyService.incomePerSecond(pets, 2), 6)
		end)

		H.it("Pet Box pets earn nothing", function()
			local pets = { { standSlot = nil, tier = "Mythic" } }
			H.equal(EconomyService.incomePerSecond(pets, 8), 0)
		end)

		H.it("a pet on a slot beyond the unlocked count earns nothing", function()
			local pets = { { standSlot = 3, tier = "Common" } }
			H.equal(EconomyService.incomePerSecond(pets, 2), 0)
		end)

		H.it("mutations multiply income, multiplicatively when stacked", function()
			-- Golden(5) x Giant(2) x Frozen(3) on a Common = 30/s (design s6)
			local pets = { { standSlot = 1, tier = "Common", mutations = { "Golden", "Giant", "Frozen" } } }
			H.equal(EconomyService.incomePerSecond(pets, 2), 30)
			local shiny = { { standSlot = 1, tier = "Common", mutations = { "Shiny" } } }
			H.equal(EconomyService.incomePerSecond(shiny, 2), 1.5)
		end)

		H.it("rateFor ranks pets exactly as the tick pays them", function()
			H.equal(EconomyService.rateFor({ tier = "Rare", mutations = {} }), 25)
			H.equal(EconomyService.rateFor({ tier = "Common", mutations = { "Golden" } }), 5)
			-- A Golden Common (5/s) out-earns a plain Uncommon (5/s)? No -
			-- equal; a Shiny Uncommon (7.5/s) beats both.
			H.equal(EconomyService.rateFor({ tier = "Uncommon", mutations = { "Shiny" } }), 7.5)
		end)

		H.it("income scales ~x5 per tier as designed", function()
			H.equal(GameConfig.INCOME_PER_SECOND_BY_TIER.Mythic, 3125)
			H.equal(GameConfig.INCOME_PER_SECOND_BY_TIER.Rare, 25)
		end)
	end)

	H.describe("WorldService.pedestalPrice", function()
		H.it("the two starting pedestals are free", function()
			H.isNil(WorldService.pedestalPrice(1))
			H.isNil(WorldService.pedestalPrice(2))
		end)
		H.it("pads 3..8 follow the design's price ladder", function()
			H.equal(WorldService.pedestalPrice(3), 50)
			H.equal(WorldService.pedestalPrice(8), 100000)
		end)
	end)
end
