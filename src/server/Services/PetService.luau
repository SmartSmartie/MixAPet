--!strict
-- PetService - runtime pet inventory + discovery record. NO persistence on
-- purpose: the data layer is Week 2 work and is written new (the old
-- PlayerDataService is not ported - vault bug list). Everything here is
-- per-session state behind server-authoritative ids.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RemoteDefinitions = require(Shared.Network.RemoteDefinitions)

local PetAssembler = require(script.Parent.Parent.Systems.PetAssembler)

export type PetRecord = {
	id: string,
	speciesId: string,
	displayName: string,
	tier: string,
	bodySpeciesId: string,
	paletteSpeciesId: string,
	accessoryIds: { string },
	mutations: { string },
	generation: number,
	standSlot: number,
}

local MAX_PETS = 8 -- grey-box cap = stand count; the Pet Box arrives Week 2

local PetService = {}

local deps: { [string]: any } = {}
local connections: { RBXScriptConnection } = {}

local petsByUser: { [number]: { PetRecord } } = {}
local modelsByPetId: { [string]: Model } = {}
-- Discovery: per-player Index seed + per-SERVER first-discovery credit set.
local discoveredByUser: { [number]: { [string]: boolean } } = {}
local serverDiscovered: { [string]: boolean } = {}

local function listFor(userId: number): { PetRecord }
	local list = petsByUser[userId]
	if list == nil then
		list = {}
		petsByUser[userId] = list
	end
	return list
end

-- Owner-only whole-state sync; the client re-renders idempotently from it.
function PetService:syncTo(player: Player)
	local payload = {}
	for _, pet in listFor(player.UserId) do
		table.insert(payload, {
			id = pet.id,
			displayName = pet.displayName,
			tier = pet.tier,
			mutations = pet.mutations,
			generation = pet.generation,
		})
	end
	local remote = RemoteDefinitions.getRemote("PetSync") :: RemoteEvent
	remote:FireClient(player, payload)
end

function PetService:getPet(userId: number, petId: string): PetRecord?
	for _, pet in listFor(userId) do
		if pet.id == petId then
			return pet
		end
	end
	return nil
end

function PetService:petCount(userId: number): number
	return #listFor(userId)
end

local function freeStandSlot(userId: number): number?
	local used: { [number]: boolean } = {}
	for _, pet in listFor(userId) do
		used[pet.standSlot] = true
	end
	for slot = 1, MAX_PETS do
		if not used[slot] then
			return slot
		end
	end
	return nil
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
	isNewSpecies: boolean, -- recipe said this pair CAN be a first discovery
}

-- The one write path for new pets. Returns (record, isNewForPlayer).
function PetService:createPet(player: Player, spec: CreateSpec): (PetRecord?, boolean)
	local userId = player.UserId
	local slot = freeStandSlot(userId)
	if slot == nil then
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
	table.insert(listFor(userId), record)

	-- World model on the player's stand.
	local world = deps.WorldService
	local area = if world ~= nil then world.areaFor(userId) else nil
	if area ~= nil then
		local model = PetAssembler.assemble({
			petId = record.id,
			displayName = record.displayName,
			tier = record.tier,
			bodySpeciesId = record.bodySpeciesId,
			paletteSpeciesId = record.paletteSpeciesId,
			accessoryIds = record.accessoryIds,
			mutations = record.mutations,
		})
		model:PivotTo(world.standCFrame(area, slot))
		model.Parent = workspace:FindFirstChild("Greybox") or workspace
		modelsByPetId[record.id] = model
	end

	-- Discovery record: per-player Index entry; server-wide credit toast.
	local discovered = discoveredByUser[userId]
	if discovered == nil then
		discovered = {}
		discoveredByUser[userId] = discovered
	end
	local isNewForPlayer = discovered[record.speciesId] ~= true
	discovered[record.speciesId] = true

	if isNewForPlayer and spec.isNewSpecies then
		local analytics = deps.AnalyticsService
		if analytics ~= nil then
			-- 'discovery' means a HYBRID Index entry; base hatches are not
			-- the funnel's terminal moment.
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

-- The Mixer consumes parents. Removes record + world model.
function PetService:consumePet(player: Player, petId: string): boolean
	local list = listFor(player.UserId)
	for i, pet in list do
		if pet.id == petId then
			table.remove(list, i)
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
	table.insert(
		connections,
		Players.PlayerRemoving:Connect(function(player)
			for _, pet in listFor(player.UserId) do
				local model = modelsByPetId[pet.id]
				if model ~= nil then
					model:Destroy()
					modelsByPetId[pet.id] = nil
				end
			end
			petsByUser[player.UserId] = nil
			discoveredByUser[player.UserId] = nil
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
