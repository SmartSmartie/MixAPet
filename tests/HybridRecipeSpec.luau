--!strict
-- HybridRecipe: the determinism the whole Index depends on.

local ServerScriptService = game:GetService("ServerScriptService")

return function(H)
	local Game = ServerScriptService:WaitForChild("Game") :: Instance
	local HybridRecipe = require((Game:WaitForChild("Systems") :: Instance):WaitForChild("HybridRecipe"))

	local function base(speciesId: string)
		return { speciesId = speciesId, generation = 0 }
	end

	H.describe("HybridRecipe", function()
		H.it("the same pair always resolves to the same species", function()
			local a = HybridRecipe.resolve(base("Cat"), base("Frog"))
			local b = HybridRecipe.resolve(base("Cat"), base("Frog"))
			H.equal(a.speciesId, b.speciesId)
			H.equal(a.displayName, b.displayName)
		end)

		H.it("ordered pairs are distinct species (Cat+Shark != Shark+Cat)", function()
			local ab = HybridRecipe.resolve(base("Cat"), base("Shark"))
			local ba = HybridRecipe.resolve(base("Shark"), base("Cat"))
			H.notEqual(ab.speciesId, ba.speciesId)
		end)

		H.it("body comes from parent A, palette from parent B", function()
			local result = HybridRecipe.resolve(base("Cat"), base("Shark"))
			H.equal(result.bodySpeciesId, "Cat")
			H.equal(result.paletteSpeciesId, "Shark")
		end)

		H.it("one signature accessory from each parent", function()
			local result = HybridRecipe.resolve(base("Cat"), base("Shark"))
			H.equal(#result.accessoryIds, 2)
			H.equal(result.accessoryIds[1], "CatEars")
			H.equal(result.accessoryIds[2], "SharkFin")
		end)

		H.it("hybrid tier is ceil(avg)+1: two Commons make an Uncommon", function()
			H.equal(HybridRecipe.resolve(base("Cat"), base("Frog")).tier, "Uncommon")
		end)

		H.it("hybrid tier caps at Mythic (Shark+Dragon)", function()
			H.equal(HybridRecipe.resolve(base("Shark"), base("Dragon")).tier, "Mythic")
		end)

		H.it("portmanteau composes prefix(A)..suffix(B): Frog+Cat = Frocat", function()
			H.equal(HybridRecipe.resolve(base("Frog"), base("Cat")).displayName, "Frocat")
		end)

		H.it("the override list wins: Cat+Shark = Shargon", function()
			H.equal(HybridRecipe.resolve(base("Cat"), base("Shark")).displayName, "Shargon")
		end)

		H.it("hybrid x anything re-rolls on parent A's species, never a new one", function()
			local hybridParent = { speciesId = "Cat|Shark", generation = 1 }
			local result = HybridRecipe.resolve(hybridParent, base("Frog"))
			H.equal(result.speciesId, "Cat|Shark")
			H.check(not result.isNewSpecies, "re-roll is not a discovery")
		end)

		H.it("same base species twice re-rolls, never a species", function()
			local result = HybridRecipe.resolve(base("Cat"), base("Cat"))
			H.equal(result.speciesId, "Cat")
			H.check(not result.isNewSpecies, "same-pair mix is not a discovery")
		end)

		H.it("a true hybrid is flagged as a possible discovery", function()
			H.check(HybridRecipe.resolve(base("Cat"), base("Frog")).isNewSpecies, "isNewSpecies")
		end)

		H.it("all 56 ordered pairs resolve without error and are unique", function()
			local speciesIds = { "Cat", "Frog", "Bee", "Mushroom", "Robot", "Ghost", "Shark", "Dragon" }
			local seen: { [string]: boolean } = {}
			local count = 0
			for _, a in speciesIds do
				for _, b in speciesIds do
					if a ~= b then
						local result = HybridRecipe.resolve(base(a), base(b))
						H.check(not seen[result.speciesId], `duplicate species {result.speciesId}`)
						H.check(#result.displayName > 0, "name must not be empty")
						seen[result.speciesId] = true
						count += 1
					end
				end
			end
			H.equal(count, 56)
		end)
	end)
end
