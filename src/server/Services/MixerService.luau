--!strict
-- MixerService - the two-slot picker's server side: validate, consume the
-- parents, incubate, resolve the deterministic recipe, roll inheritance,
-- reveal. The reveal IS the game (Build Plan Week 1); everything else in
-- this file exists to make that moment server-authoritative.
--
-- Handler discipline (AGENTS.md): rate limit first, ids only over the wire,
-- (ok, err) returns, SAME error for forged and foreign ids.

local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local RemoteDefinitions = require(Shared.Network.RemoteDefinitions)
local Tiers = require(Shared.Data.Tiers)

local HybridRecipe = require(script.Parent.Parent.Systems.HybridRecipe)
local MutationInheritance = require(script.Parent.Parent.Systems.MutationInheritance)
local PetAssembler = require(script.Parent.Parent.Systems.PetAssembler)
local RateLimiter = require(script.Parent.Parent.Systems.RateLimiter)

local REMOTE_NAME = "MixRequest"
local POD_LIMIT_NAME = "MixerPod"
local ERR_INVALID = "INVALID_PET" -- one error for forged AND foreign ids
local ERR_BUSY = "MIXER_BUSY"

local MixerService = {}

local deps: { [string]: any } = {}
local connections: { RBXScriptConnection } = {}
local activeMixByUser: { [number]: boolean } = {}

local rng = Random.new()

-- Test seam.
function MixerService.setRandom(r: Random)
	rng = r
end

-- Mix time follows the RARER parent (design doc: "timers scale with parent
-- tier"; a Common pair is 15 s). Pure; the spec pins it.
function MixerService.mixSeconds(tierA: string, tierB: string): number
	local higher = if Tiers.indexOf(tierA) >= Tiers.indexOf(tierB) then tierA else tierB
	return GameConfig.MIX_SECONDS_BY_TIER[higher] or GameConfig.MIX_SECONDS_BY_TIER.Common
end

local function finishMix(player: Player, parentA: any, parentB: any)
	activeMixByUser[player.UserId] = nil
	if player.Parent == nil then
		return
	end

	local recipe = HybridRecipe.resolve(
		{ speciesId = parentA.speciesId, generation = parentA.generation },
		{ speciesId = parentB.speciesId, generation = parentB.generation }
	)
	local generation = math.max(parentA.generation, parentB.generation) + 1
	local mutations = MutationInheritance.rollInheritance(parentA.mutations, parentB.mutations, generation, rng)

	local pets = deps.PetService
	local record = pets:createPet(player, {
		speciesId = recipe.speciesId,
		displayName = recipe.displayName,
		tier = recipe.tier,
		bodySpeciesId = recipe.bodySpeciesId,
		paletteSpeciesId = recipe.paletteSpeciesId,
		accessoryIds = recipe.accessoryIds,
		mutations = mutations,
		generation = generation,
		isNewSpecies = recipe.isNewSpecies,
	})
	if record == nil then
		return
	end

	local analytics = deps.AnalyticsService
	if analytics ~= nil then
		analytics:track("mix_complete", { userId = player.UserId, speciesId = record.speciesId })
	end
	local reveal = RemoteDefinitions.getRemote("HatchReveal") :: RemoteEvent
	reveal:FireClient(player, {
		displayName = record.displayName,
		tier = record.tier,
		mutations = record.mutations,
		isNewSpecies = recipe.isNewSpecies,
		inBox = record.standSlot == nil,
	})
	-- The mix consumed two pedestal pets and returned one: give the freed
	-- slot to a Box pet now that the result has claimed its own.
	pets:promoteFromBox(player)
end

-- The parent minis on the shell: the readability cue the gate measures.
-- Server-side minis replicate for free and need no ViewportFrame plumbing.
local function decorateEgg(egg: BasePart, parentA: any, parentB: any)
	for i, parent in { parentA, parentB } do
		local mini = PetAssembler.assemble({
			petId = `face_{i}`,
			displayName = parent.displayName,
			tier = parent.tier,
			bodySpeciesId = parent.bodySpeciesId,
			paletteSpeciesId = parent.paletteSpeciesId,
			accessoryIds = parent.accessoryIds,
			mutations = {},
		})
		local nameplate = mini:FindFirstChild("Nameplate", true)
		if nameplate ~= nil then
			nameplate:Destroy()
		end
		mini:ScaleTo(0.35)
		mini:PivotTo(egg.CFrame * CFrame.new(if i == 1 then -1.4 else 1.4, 1.6, 0))
		mini.Parent = egg
	end
end

local function handleMixRequest(player: Player, petIdA: unknown, petIdB: unknown): (boolean, string?)
	local allowed, limitErr = RateLimiter.allow(REMOTE_NAME, player.UserId)
	if not allowed then
		return false, limitErr
	end
	if typeof(petIdA) ~= "string" or typeof(petIdB) ~= "string" or petIdA == petIdB then
		return false, ERR_INVALID
	end
	local userId = player.UserId
	if activeMixByUser[userId] == true then
		return false, ERR_BUSY
	end
	local pets = deps.PetService
	local parentA = pets:getPet(userId, petIdA)
	local parentB = pets:getPet(userId, petIdB)
	if parentA == nil or parentB == nil then
		return false, ERR_INVALID
	end
	local world = deps.WorldService
	local area = world.areaFor(userId)
	if area == nil then
		return false, ERR_INVALID
	end

	-- Point of no return: parents are consumed (the design's real choice).
	activeMixByUser[userId] = true
	pets:consumePet(player, petIdA)
	pets:consumePet(player, petIdB)

	local seconds = MixerService.mixSeconds(parentA.tier, parentB.tier)
	local egg = Instance.new("Part")
	egg.Name = "MixerEgg"
	egg.Shape = Enum.PartType.Ball
	egg.Size = Vector3.new(2, 2.5, 2)
	egg.Color = Color3.fromRGB(226, 205, 245)
	egg.Material = Enum.Material.SmoothPlastic
	egg.Anchored = true
	egg.CanCollide = false
	egg.CFrame = area.mixerEggSpot
	egg:SetAttribute("EggId", HttpService:GenerateGUID(false))
	egg:SetAttribute("HatchAt", workspace:GetServerTimeNow() + seconds)
	CollectionService:AddTag(egg, "Egg")
	decorateEgg(egg, parentA, parentB)
	egg.Parent = workspace:FindFirstChild("Greybox") or workspace

	local analytics = deps.AnalyticsService
	if analytics ~= nil then
		analytics:funnelMark(userId, "first_mix")
		analytics:track("mix_start", {
			userId = userId,
			parentA = parentA.speciesId,
			parentB = parentB.speciesId,
			seconds = seconds,
		})
	end

	task.delay(seconds, function()
		egg:Destroy()
		finishMix(player, parentA, parentB)
	end)
	return true, nil
end

function MixerService:Init(registryDeps: { [string]: any })
	deps = registryDeps
end

function MixerService:Start(_registryDeps: { [string]: any })
	-- A legitimate player mixes at most once per timer; capacity 3 absorbs
	-- picker fumbles without opening a flood.
	RateLimiter.configure(REMOTE_NAME, { capacity = 3, refillPerSecond = 0.5 })
	RateLimiter.configure(POD_LIMIT_NAME, { capacity = 2, refillPerSecond = 0.5 })

	local mixRemote = RemoteDefinitions.getRemote(REMOTE_NAME) :: RemoteFunction
	mixRemote.OnServerInvoke = function(player, petIdA, petIdB)
		return handleMixRequest(player, petIdA, petIdB)
	end

	-- MixerPod touch opens the picker (server-pushed so the client never
	-- needs to know world geometry).
	local openRemote = RemoteDefinitions.getRemote("OpenMixer") :: RemoteEvent
	for _, descendant in (workspace:FindFirstChild("Greybox") :: Folder):GetDescendants() do
		if descendant:IsA("BasePart") and descendant:GetAttribute("PadKind") == "Mixer" then
			table.insert(
				connections,
				descendant.Touched:Connect(function(hit)
					local character = hit.Parent
					local player = if character ~= nil then Players:GetPlayerFromCharacter(character) else nil
					if player == nil then
						return
					end
					local world = deps.WorldService
					local area = world.areaFor(player.UserId)
					if area == nil or area.mixerPod ~= descendant then
						return
					end
					if RateLimiter.allow(POD_LIMIT_NAME, player.UserId) then
						openRemote:FireClient(player)
					end
				end)
			)
		end
	end

	table.insert(
		connections,
		Players.PlayerRemoving:Connect(function(player)
			activeMixByUser[player.UserId] = nil
		end)
	)
end

function MixerService:Stop()
	for _, c in connections do
		c:Disconnect()
	end
	connections = {}
end

return MixerService
