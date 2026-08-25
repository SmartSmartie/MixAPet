--!strict
-- EggService - the free-egg pad and the hatch pipeline. Touched pads, not
-- prompts, so automation can smoke-test the whole flow (vault: the MCP play
-- client cannot drive ProximityPrompts).
--
-- Grey-box guarantee: the first two hatches are Cat then Frog (EggOdds.
-- STARTER_SEQUENCE) so a stranger always ends up with a mixable pair with
-- zero instructions; later eggs roll the Meadow odds.

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RemoteDefinitions = require(Shared.Network.RemoteDefinitions)
local RarityUtil = require(Shared.Utilities.RarityUtil)
local Species = require(Shared.Data.Species)

local EggOdds = require(script.Parent.Parent.Data.EggOdds)
local MutationInheritance = require(script.Parent.Parent.Systems.MutationInheritance)
local RateLimiter = require(script.Parent.Parent.Systems.RateLimiter)

local PAD_LIMIT_NAME = "FreeEggPad" -- Touched surface, gated like a remote
local STARTER_HATCH_SECONDS = 5

local EggService = {}

local deps: { [string]: any } = {}
local connections: { RBXScriptConnection } = {}
local hatchesByUser: { [number]: number } = {} -- starter-sequence progress
local activeEggByUser: { [number]: boolean } = {}

local rng = Random.new()

-- Test seam.
function EggService.setRandom(r: Random)
	rng = r
end

-- Which species does this player's next egg hatch into? Pure given the
-- injected RNG; exposed for the specs.
function EggService.speciesForHatch(hatchIndex: number, r: Random): string
	local starter = EggOdds.STARTER_SEQUENCE[hatchIndex]
	if starter ~= nil then
		return starter
	end
	-- pickFromArray returns the ID (not the entry); nil only on an empty
	-- table, and MEADOW is validated non-empty below.
	return RarityUtil.pickFromArray(EggOdds.MEADOW, r) or EggOdds.MEADOW[1].id
end

local function spawnEgg(player: Player)
	local userId = player.UserId
	local world = deps.WorldService
	local area = if world ~= nil then world.areaFor(userId) else nil
	if area == nil then
		return
	end

	activeEggByUser[userId] = true

	local egg = Instance.new("Part")
	egg.Name = "Egg"
	egg.Shape = Enum.PartType.Ball
	egg.Size = Vector3.new(1.6, 2, 1.6)
	egg.Color = Color3.fromRGB(240, 230, 200)
	egg.Material = Enum.Material.SmoothPlastic
	egg.Anchored = true
	egg.CanCollide = false
	egg.CFrame = area.eggSpot
	egg:SetAttribute("EggId", HttpService:GenerateGUID(false))
	egg:SetAttribute("HatchAt", workspace:GetServerTimeNow() + STARTER_HATCH_SECONDS)
	CollectionService:AddTag(egg, "Egg")
	egg.Parent = workspace:FindFirstChild("Greybox") or workspace

	local analytics = deps.AnalyticsService
	if analytics ~= nil then
		analytics:funnelMark(userId, "grab_egg")
	end

	task.delay(STARTER_HATCH_SECONDS, function()
		egg:Destroy()
		activeEggByUser[userId] = nil
		if player.Parent == nil then
			return
		end

		local hatchIndex = (hatchesByUser[userId] or 0) + 1
		hatchesByUser[userId] = hatchIndex
		local speciesId = EggService.speciesForHatch(hatchIndex, rng)
		local def = Species[speciesId]
		if def == nil then
			warn(`[EggService] hatch rolled unknown species "{tostring(speciesId)}"`)
			return
		end
		local mutations = MutationInheritance.rollHatch(rng)

		local pets = deps.PetService
		local record = pets:createPet(player, {
			speciesId = speciesId,
			displayName = def.displayName,
			tier = def.tier,
			bodySpeciesId = speciesId,
			paletteSpeciesId = speciesId,
			accessoryIds = { def.accessoryId },
			mutations = mutations,
			generation = 0,
			isNewSpecies = false, -- base species are Index entries, not the funnel's discovery beat
		})
		if record == nil then
			return
		end

		if analytics ~= nil then
			analytics:funnelMark(userId, "hatch")
			analytics:track("hatch", { userId = userId, speciesId = speciesId, mutations = #mutations })
		end
		local reveal = RemoteDefinitions.getRemote("HatchReveal") :: RemoteEvent
		reveal:FireClient(player, {
			displayName = record.displayName,
			tier = record.tier,
			mutations = record.mutations,
			isNewSpecies = false,
		})
	end)
end

local function onPadTouched(pad: BasePart, hit: BasePart)
	local character = hit.Parent
	local player = if character ~= nil then Players:GetPlayerFromCharacter(character) else nil
	if player == nil then
		return
	end
	-- Only your own area's pad hands out eggs (theft is Week 4, and eggs-
	-- on-someone-else's-pad is not a mechanic).
	local world = deps.WorldService
	local area = if world ~= nil then world.areaFor(player.UserId) else nil
	if area == nil or area.eggPad ~= pad then
		return
	end
	-- Rate limit FIRST, then the cheap state checks.
	local allowed = RateLimiter.allow(PAD_LIMIT_NAME, player.UserId)
	if not allowed then
		return
	end
	if activeEggByUser[player.UserId] == true then
		return
	end
	local pets = deps.PetService
	if pets:petCount(player.UserId) >= 8 then
		return
	end
	spawnEgg(player)
end

function EggService:Init(registryDeps: { [string]: any })
	deps = registryDeps
end

function EggService:Start(_registryDeps: { [string]: any })
	-- A pad touch is at most one egg per hatch anyway; the bucket only has
	-- to absorb Touched's chatter.
	RateLimiter.configure(PAD_LIMIT_NAME, { capacity = 2, refillPerSecond = 0.5 })

	for _, descendant in (workspace:FindFirstChild("Greybox") :: Folder):GetDescendants() do
		if descendant:IsA("BasePart") and descendant:GetAttribute("PadKind") == "FreeEgg" then
			table.insert(
				connections,
				descendant.Touched:Connect(function(hit)
					onPadTouched(descendant, hit)
				end)
			)
		end
	end

	table.insert(
		connections,
		Players.PlayerRemoving:Connect(function(player)
			hatchesByUser[player.UserId] = nil
			activeEggByUser[player.UserId] = nil
		end)
	)
end

function EggService:Stop()
	for _, c in connections do
		c:Disconnect()
	end
	connections = {}
end

return EggService
