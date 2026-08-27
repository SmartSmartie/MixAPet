--!strict
-- PetService - pet inventory + discovery record, now BACKED BY THE PROFILE:
-- `profile.pets` is the one storage; this service owns reading and writing
-- it, spawning world models, and the discovery Index. Pets on a pedestal
-- (standSlot 1..pedestalsUnlocked) earn; pets in the Pet Box (standSlot =
-- nil) keep their species for the Index but earn nothing - that split is
-- the design's "mix it or keep it earning" choice.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local RemoteDefinitions = require(Shared.Network.RemoteDefinitions)

local PetAssembler = require(script.Parent.Parent.Systems.PetAssembler)
local ProfileSchema = require(script.Parent.Parent.Data.ProfileSchema)

export type PetRecord = ProfileSchema.PersistedPet

local PetService = {}

local deps: { [string]: any } = {}
local connections: { RBXScriptConnection } = {}
local modelsByPetId: { [string]: Model } = {}
-- Server-wide first-discovery credit set (session-scoped; the permanent
-- per-shard credit ledger is Week 3 Index work).
local serverDiscovered: { [string]: boolean } = {}

local function profileFor(userId: number): ProfileSchema.Profile?
	local data = deps.DataService
	return if data ~= nil then data:getProfile(userId) else nil
end

local function petsFor(userId: number): { PetRecord }
	local profile = profileFor(userId)
	return if profile ~= nil then profile.pets else {}
end

function PetService:syncTo(player: Player)
	local payload = {}
	for _, pet in petsFor(player.UserId) do
		table.insert(payload, {
			id = pet.id,
			displayName = pet.displayName,
			tier = pet.tier,
			mutations = pet.mutations,
			generation = pet.generation,
			inBox = pet.standSlot == nil,
		})
	end
	local remote = RemoteDefinitions.getRemote("PetSync") :: RemoteEvent
	remote:FireClient(player, payload)
end

function PetService:getPet(userId: number, petId: string): PetRecord?
	for _, pet in petsFor(userId) do
		if pet.id == petId then
			return pet
		end
	end
	return nil
end

function PetService:petCount(userId: number): number
	return #petsFor(userId)
end

-- Lowest unlocked pedestal without a pet; nil = the Pet Box.
local function freeStandSlot(profile: ProfileSchema.Profile): number?
	local used: { [number]: boolean } = {}
	for _, pet in profile.pets do
		if pet.standSlot ~= nil then
			used[pet.standSlot] = true
		end
	end
	for slot = 1, profile.pedestalsUnlocked do
		if not used[slot] then
			return slot
		end
	end
	return nil
end

local function spawnModel(userId: number, record: PetRecord)
	if record.standSlot == nil then
		return -- Box pets have no world model
	end
	local world = deps.WorldService
	local area = if world ~= nil then world.areaFor(userId) else nil
	if area == nil then
		return
	end
	local model = PetAssembler.assemble({
		petId = record.id,
		displayName = record.displayName,
		tier = record.tier,
		bodySpeciesId = record.bodySpeciesId,
		paletteSpeciesId = record.paletteSpeciesId,
		accessoryIds = record.accessoryIds,
		mutations = record.mutations,
	})
	model:PivotTo(world.standCFrame(area, record.standSlot :: number))
	model:SetAttribute("OwnerUserId", userId)
	model.Parent = workspace:FindFirstChild("Greybox") or workspace
	modelsByPetId[record.id] = model
end

export type CreateSpec = {
	speciesId: string,
	displayName: string,
	tier: string,
	bodySpeciesId: string,
	paletteSpeciesId: string,
	accessoryIds: { string },
	mutations: { string },
	generation: number,
	isNewSpecies: boolean,
}

-- The one write path for new pets. Box-full is the only refusal.
function PetService:createPet(player: Player, spec: CreateSpec): (PetRecord?, boolean)
	local userId = player.UserId
	local profile = profileFor(userId)
	if profile == nil then
		return nil, false
	end
	local slot = freeStandSlot(profile)
	if slot == nil and #profile.pets - profile.pedestalsUnlocked >= GameConfig.PET_BOX_SLOTS then
		return nil, false
	end

	local record: PetRecord = {
		id = HttpService:GenerateGUID(false),
		speciesId = spec.speciesId,
		displayName = spec.displayName,
		tier = spec.tier,
		bodySpeciesId = spec.bodySpeciesId,
		paletteSpeciesId = spec.paletteSpeciesId,
		accessoryIds = spec.accessoryIds,
		mutations = spec.mutations,
		generation = spec.generation,
		standSlot = slot,
	}
	table.insert(profile.pets, record)

	-- Pads full: pedestals hold the BEST earners until the Week 4
	-- inventory UI gives manual control. A new pet that out-earns the
	-- worst pedestal pet displaces it into the Box.
	if slot == nil then
		local rateFor = deps.EconomyService.rateFor
		local worst: PetRecord? = nil
		for _, pet in profile.pets do
			if pet.standSlot ~= nil and pet.id ~= record.id then
				if worst == nil or rateFor(pet) < rateFor(worst) then
					worst = pet
				end
			end
		end
		if worst ~= nil and rateFor(record) > rateFor(worst) then
			record.standSlot = worst.standSlot
			worst.standSlot = nil
			local worstModel = modelsByPetId[(worst :: PetRecord).id]
			if worstModel ~= nil then
				worstModel:Destroy()
				modelsByPetId[(worst :: PetRecord).id] = nil
			end
		end
	end
	spawnModel(userId, record)

	local isNewForPlayer = profile.discovered[record.speciesId] == nil
	if isNewForPlayer then
		profile.discovered[record.speciesId] = { firstAt = os.time() }
	end
	deps.DataService:markDirty(userId)

	if isNewForPlayer and spec.isNewSpecies then
		local analytics = deps.AnalyticsService
		if analytics ~= nil then
			analytics:funnelMark(userId, "discovery")
			analytics:track("discovery", { userId = userId, speciesId = record.speciesId })
		end
		if serverDiscovered[record.speciesId] ~= true then
			serverDiscovered[record.speciesId] = true
			local toast = RemoteDefinitions.getRemote("Toast") :: RemoteEvent
			toast:FireAllClients(`NEW SPECIES: {string.upper(record.displayName)} - discovered by {player.Name}`)
		end
	end

	self:syncTo(player)
	return record, isNewForPlayer
end

-- Pulls Box pets onto free pedestals, BEST earner first (same ranking the
-- income tick pays by). Called after a pedestal purchase and after a mix
-- result lands - NOT on consume, because the two slots a mix frees must
-- keep room for the incubating result.
function PetService:promoteFromBox(player: Player)
	local profile = profileFor(player.UserId)
	if profile == nil then
		return
	end
	local rateFor = deps.EconomyService.rateFor
	local promoted = false
	while true do
		local slot = freeStandSlot(profile)
		if slot == nil then
			break
		end
		local boxPet: PetRecord? = nil
		for _, pet in profile.pets do
			if pet.standSlot == nil then
				if boxPet == nil or rateFor(pet) > rateFor(boxPet) then
					boxPet = pet
				end
			end
		end
		if boxPet == nil then
			break
		end
		boxPet.standSlot = slot
		spawnModel(player.UserId, boxPet)
		promoted = true
	end
	if promoted then
		deps.DataService:markDirty(player.UserId)
		self:syncTo(player)
	end
end

function PetService:consumePet(player: Player, petId: string): boolean
	local profile = profileFor(player.UserId)
	if profile == nil then
		return false
	end
	for i, pet in profile.pets do
		if pet.id == petId then
			table.remove(profile.pets, i)
			deps.DataService:markDirty(player.UserId)
			local model = modelsByPetId[petId]
			if model ~= nil then
				model:Destroy()
				modelsByPetId[petId] = nil
			end
			self:syncTo(player)
			return true
		end
	end
	return false
end

function PetService:Init(registryDeps: { [string]: any })
	deps = registryDeps
end

function PetService:Start(_registryDeps: { [string]: any })
	-- Hydrate the world from the profile: models for every pedestal pet,
	-- session discovery credits seeded so rejoiners do not re-toast.
	deps.DataService.onProfileLoaded(function(player: Player, profile: ProfileSchema.Profile)
		-- Clamp stale slots (pedestalsUnlocked may have shrunk via repair).
		for _, pet in profile.pets do
			if pet.standSlot ~= nil and (pet.standSlot :: number) > profile.pedestalsUnlocked then
				pet.standSlot = nil
			end
		end
		for _, pet in profile.pets do
			spawnModel(player.UserId, pet)
		end
		for speciesId in profile.discovered do
			serverDiscovered[speciesId] = true
		end
		PetService:syncTo(player)
	end)

	table.insert(
		connections,
		Players.PlayerRemoving:Connect(function(player)
			-- By attribute, not via the profile: DataService's own removal
			-- handler may already have dropped the profile by the time this
			-- runs, and the models must not leak either way.
			for petId, model in modelsByPetId do
				if model:GetAttribute("OwnerUserId") == player.UserId then
					model:Destroy()
					modelsByPetId[petId] = nil
				end
			end
		end)
	)
end

function PetService:Stop()
	for _, c in connections do
		c:Disconnect()
	end
	connections = {}
end

return PetService
