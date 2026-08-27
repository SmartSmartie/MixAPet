--!strict
-- PetAssembler: the five real bodies (the gate set) must build with the
-- shared attachment set (HeadTop, Face, Back, Tail) so ANY accessory snaps
-- to ANY body - that contract is what makes hybrids reparent-only swaps.
-- Instance-creating on purpose: the suite only runs in Play mode behind
-- the RunTests attribute gate, and every model is destroyed afterwards.

local ServerScriptService = game:GetService("ServerScriptService")

return function(H)
	local Game = ServerScriptService:WaitForChild("Game") :: Instance
	local PetAssembler = require((Game:WaitForChild("Systems") :: Instance):WaitForChild("PetAssembler"))

	local REAL_BODIES = { "Cat", "Frog", "Bee", "Dragon", "Shark" }
	local ATTACHMENTS = { "HeadTop", "Face", "Back", "Tail" }

	local function specFor(bodyId: string, paletteId: string, accessoryIds: { string })
		return {
			petId = `SPEC-{bodyId}`,
			displayName = `Spec{bodyId}`,
			tier = "Common",
			bodySpeciesId = bodyId,
			paletteSpeciesId = paletteId,
			accessoryIds = accessoryIds,
			mutations = {},
		}
	end

	H.describe("PetAssembler", function()
		H.it("all five gate bodies have a real builder (no Blob fallback)", function()
			for _, id in REAL_BODIES do
				H.notNil(PetAssembler.BODY_BUILDERS[id], `{id} should have a real body builder`)
			end
		end)

		for _, id in REAL_BODIES do
			H.it(`{id} assembles with the 4 shared attachments and a "body" root`, function()
				local model = PetAssembler.assemble(specFor(id, "Cat", {}))
				for _, name in ATTACHMENTS do
					local attachment = model:FindFirstChild(name, true)
					H.notNil(attachment, `{id} is missing attachment {name}`)
					H.check((attachment :: Instance):IsA("Attachment"), `{id}.{name} must be an Attachment`)
				end
				H.notNil(model.PrimaryPart, `{id} must set PrimaryPart`)
				H.equal((model.PrimaryPart :: BasePart).Name, "body", `{id} root part`)
				model:Destroy()
			end)
		end

		H.it("gate-set signature accessories are real builds, not crest fallbacks", function()
			-- Bee|Dragon carries BeeWings + DragonHorns; Frog|Cat carries
			-- FrogEyes + CatEars - between them all five signatures appear.
			local models = {
				PetAssembler.assemble(specFor("Bee", "Dragon", { "BeeWings", "DragonHorns" })),
				PetAssembler.assemble(specFor("Frog", "Cat", { "FrogEyes", "CatEars" })),
				PetAssembler.assemble(specFor("Cat", "Shark", { "CatEars", "SharkFin" })),
			}
			for _, model in models do
				for _, descendant in model:GetDescendants() do
					H.check(descendant.Name ~= "crest", `crest fallback found in {model.Name}`)
				end
				model:Destroy()
			end
		end)

		H.it("a Blob-fallback species still assembles with all 4 attachments", function()
			local model = PetAssembler.assemble(specFor("Ghost", "Cat", { "GhostWisps" }))
			for _, name in ATTACHMENTS do
				H.notNil(model:FindFirstChild(name, true), `Blob fallback missing attachment {name}`)
			end
			model:Destroy()
		end)
	end)
end
