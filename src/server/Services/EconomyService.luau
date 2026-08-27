--!strict
-- EconomyService - the coin ledger and the pedestal income tick. Every
-- coin mutation in the game goes through addCoins/trySpend so income
-- sanity guards (Week 5) have one choke point. Balance lives in the
-- profile; the client reads it from the replicated "Coins" player
-- attribute - no remote needed for a number the owner may see.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local Mutations = require(Shared.Data.Mutations)

local TICK_SECONDS = 1

local EconomyService = {}

local deps: { [string]: any } = {}
local ticking = false

-- One pet's earning rate: tier income x mutation multipliers
-- (multiplicative when stacked - Golden Giant Frozen = x30, design s6).
-- Pure and shared: PetService ranks pets with the SAME function the tick
-- pays with, so placement and payout can never disagree.
function EconomyService.rateFor(pet: any): number
	local rate = GameConfig.INCOME_PER_SECOND_BY_TIER[pet.tier] or 0
	for _, mutationId in (pet.mutations or {}) :: { string } do
		local def = Mutations.DEFS[mutationId]
		if def ~= nil then
			rate *= def.multiplier
		end
	end
	return rate
end

-- Coins per second for a pet list given the unlocked pedestal count. Only
-- pets ON an unlocked pedestal earn.
function EconomyService.incomePerSecond(pets: { any }, pedestalsUnlocked: number): number
	local total = 0
	for _, pet in pets do
		local slot = pet.standSlot
		if slot ~= nil and slot <= pedestalsUnlocked then
			total += EconomyService.rateFor(pet)
		end
	end
	return total
end

local function syncAttribute(player: Player, coins: number)
	player:SetAttribute("Coins", coins)
end

function EconomyService:getCoins(userId: number): number
	local profile = deps.DataService:getProfile(userId)
	return if profile ~= nil then profile.coins else 0
end

function EconomyService:addCoins(player: Player, amount: number)
	if amount <= 0 then
		return
	end
	local profile = deps.DataService:getProfile(player.UserId)
	if profile == nil then
		return
	end
	profile.coins += math.floor(amount)
	deps.DataService:markDirty(player.UserId)
	syncAttribute(player, profile.coins)
end

-- Server-authoritative spend. Returns false when the balance cannot cover
-- it; NEVER goes negative.
function EconomyService:trySpend(player: Player, amount: number): boolean
	local profile = deps.DataService:getProfile(player.UserId)
	if profile == nil or amount < 0 or profile.coins < amount then
		return false
	end
	profile.coins -= math.floor(amount)
	deps.DataService:markDirty(player.UserId)
	syncAttribute(player, profile.coins)
	return true
end

function EconomyService:Init(registryDeps: { [string]: any })
	deps = registryDeps
end

function EconomyService:Start(_registryDeps: { [string]: any })
	deps.DataService.onProfileLoaded(function(player: Player, profile)
		syncAttribute(player, profile.coins)
	end)

	ticking = true
	task.spawn(function()
		while ticking do
			task.wait(TICK_SECONDS)
			for _, player in Players:GetPlayers() do
				local profile = deps.DataService:getProfile(player.UserId)
				if profile ~= nil then
					local income = EconomyService.incomePerSecond(profile.pets, profile.pedestalsUnlocked)
					if income > 0 then
						EconomyService:addCoins(player, income * TICK_SECONDS)
					end
				end
			end
		end
	end)
end

function EconomyService:Stop()
	ticking = false
end

return EconomyService
