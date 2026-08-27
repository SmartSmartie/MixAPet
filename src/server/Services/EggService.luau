--!strict
-- EggService - every way an egg enters the game, and the one hatch
-- pipeline they all share:
--   free pad  -> guaranteed starter sequence (Cat, Frog), then Meadow odds
--   wild eggs -> spawn on the Meadow; TOUCH to carry; they only count once
--                the carrier stands on their OWN plot floor (the plot-line
--                rule - also the carry infra Week 4's theft reuses)
--   shop pad  -> Basic egg at a fixed price, odds on the sign
--
-- Touched pads, not prompts (the MCP play client cannot drive prompts).
-- Hatch count and everything else durable lives in the profile.

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local RemoteDefinitions = require(Shared.Network.RemoteDefinitions)
local RarityUtil = require(Shared.Utilities.RarityUtil)
local Species = require(Shared.Data.Species)

local EggOdds = require(script.Parent.Parent.Data.EggOdds)
local MutationInheritance = require(script.Parent.Parent.Systems.MutationInheritance)
local RateLimiter = require(script.Parent.Parent.Systems.RateLimiter)

local PAD_LIMIT_NAME = "FreeEggPad"
local SHOP_LIMIT_NAME = "ShopPad"

local EggService = {}

local deps: { [string]: any } = {}
local connections: { RBXScriptConnection } = {}
local activeEggByUser: { [number]: boolean } = {}
local carriedEggByUser: { [number]: BasePart } = {}
-- Shop spatial re-arm state (see the shop section for why it is distance).
local REARM_DISTANCE = 6
local shopArmed: { [number]: boolean } = {} -- nil/true = armed, false = must leave first
local wildEggs: { [BasePart]: boolean } = {}
local spawning = false

local rng = Random.new()

function EggService.setRandom(r: Random)
	rng = r
end

-- Which species a hatch yields. Starter sequence first (a stranger must end
-- up holding two DIFFERENT species unprompted), then the given odds table.
function EggService.speciesForHatch(hatchIndex: number, odds: { EggOdds.OddsEntry }, r: Random): string
	local starter = EggOdds.STARTER_SEQUENCE[hatchIndex]
	if starter ~= nil then
		return starter
	end
	-- pickFromArray returns the ID (not the entry); nil only for an empty table.
	return RarityUtil.pickFromArray(odds, r) or odds[1].id
end

local function makeEggPart(cframe: CFrame, hatchSeconds: number): BasePart
	local egg = Instance.new("Part")
	egg.Name = "Egg"
	egg.Shape = Enum.PartType.Ball
	egg.Size = Vector3.new(1.6, 2, 1.6)
	egg.Color = Color3.fromRGB(240, 230, 200)
	egg.Material = Enum.Material.SmoothPlastic
	egg.Anchored = true
	egg.CanCollide = false
	egg.CFrame = cframe
	egg:SetAttribute("EggId", HttpService:GenerateGUID(false))
	if hatchSeconds > 0 then
		egg:SetAttribute("HatchAt", workspace:GetServerTimeNow() + hatchSeconds)
	end
	CollectionService:AddTag(egg, "Egg")
	return egg
end

-- The shared hatch pipeline: roll species + mutations, mint the pet, fire
-- the reveal, mark the funnel.
local function hatch(player: Player, odds: { EggOdds.OddsEntry })
	local userId = player.UserId
	local profile = deps.DataService:getProfile(userId)
	if profile == nil or player.Parent == nil then
		return
	end
	profile.hatchCount += 1
	deps.DataService:markDirty(userId)

	local speciesId = EggService.speciesForHatch(profile.hatchCount, odds, rng)
	local def = Species[speciesId]
	if def == nil then
		warn(`[EggService] hatch rolled unknown species "{tostring(speciesId)}"`)
		return
	end
	local mutations = MutationInheritance.rollHatch(rng)
	local record = deps.PetService:createPet(player, {
		speciesId = speciesId,
		displayName = def.displayName,
		tier = def.tier,
		bodySpeciesId = speciesId,
		paletteSpeciesId = speciesId,
		accessoryIds = { def.accessoryId },
		mutations = mutations,
		generation = 0,
		isNewSpecies = false, -- base species never complete the funnel's discovery beat
	})
	if record == nil then
		local toast = RemoteDefinitions.getRemote("Toast") :: RemoteEvent
		toast:FireClient(player, "Pet Box full - mix something first!")
		return
	end

	local analytics = deps.AnalyticsService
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
		inBox = record.standSlot == nil,
	})
end

-- An egg incubating on the player's plot (starter, wild-delivered or shop).
local function incubateAtPlot(player: Player, odds: { EggOdds.OddsEntry })
	local userId = player.UserId
	local area = deps.WorldService.areaFor(userId)
	if area == nil then
		return
	end
	activeEggByUser[userId] = true
	local egg = makeEggPart(area.eggSpot, GameConfig.STARTER_HATCH_SECONDS)
	egg.Parent = workspace:FindFirstChild("Greybox") or workspace

	local analytics = deps.AnalyticsService
	if analytics ~= nil then
		analytics:funnelMark(userId, "grab_egg")
	end

	task.delay(GameConfig.STARTER_HATCH_SECONDS, function()
		egg:Destroy()
		activeEggByUser[userId] = nil
		hatch(player, odds)
	end)
end

-- ============================================================================
-- Wild eggs: spawn, carry, plot-line delivery
-- ============================================================================

local function countWildEggs(): number
	local n = 0
	for egg in wildEggs do
		if egg.Parent ~= nil then
			n += 1
		else
			wildEggs[egg] = nil
		end
	end
	return n
end

local function spawnWildEgg()
	local egg = makeEggPart(deps.WorldService.meadowSpawnCFrame(rng), 0)
	egg.Name = "WildEgg"
	egg.Color = Color3.fromRGB(214, 240, 180)
	egg.CanTouch = true
	egg:SetAttribute("Wild", true)
	wildEggs[egg] = true
	egg.Parent = workspace:FindFirstChild("Greybox") or workspace
end

-- Walk NEAR a wild egg to pick it up (one-thumb rule: no tap, no prompt -
-- and a Touched handler on a small non-colliding ball never fires anyway,
-- because characters stop beside it, not inside it; live-probe finding).
local PICKUP_RADIUS = 6

local function grabWildEgg(player: Player, egg: BasePart)
	local character = player.Character
	local root = if character ~= nil then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
	if root == nil then
		return
	end
	wildEggs[egg] = nil
	egg.Anchored = false
	egg.Massless = true
	egg.CanTouch = false
	egg.CFrame = root.CFrame * CFrame.new(0, 3.2, 0)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = egg
	weld.Parent = egg
	carriedEggByUser[player.UserId] = egg
	local analytics = deps.AnalyticsService
	if analytics ~= nil then
		analytics:track("wild_egg_grabbed", { userId = player.UserId })
	end
end

local function sweepPickups()
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = if character ~= nil then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
		if root == nil then
			continue
		end
		-- Shop re-arm: walked far enough away -> the pad sells again.
		if shopArmed[player.UserId] == false then
			local area = deps.WorldService.areaFor(player.UserId)
			if area ~= nil and (area.shopPad.Position - root.Position).Magnitude > REARM_DISTANCE then
				shopArmed[player.UserId] = nil
			end
		end
		if carriedEggByUser[player.UserId] ~= nil or deps.DataService:getProfile(player.UserId) == nil then
			continue
		end
		for egg in wildEggs do
			if egg.Parent == nil then
				wildEggs[egg] = nil
			elseif (egg.Position - root.Position).Magnitude <= PICKUP_RADIUS then
				grabWildEgg(player, egg)
				break
			end
		end
	end
end

local function onPlotFloorTouched(floor: BasePart, hit: BasePart)
	local character = hit.Parent
	local player = if character ~= nil then Players:GetPlayerFromCharacter(character) else nil
	if player == nil then
		return
	end
	local carried = carriedEggByUser[player.UserId]
	if carried == nil then
		return
	end
	-- Only YOUR plot line counts (Steal An Egg's rule).
	local area = deps.WorldService.areaFor(player.UserId)
	if area == nil or area.floor ~= floor then
		return
	end
	if activeEggByUser[player.UserId] == true then
		return -- one incubating egg at a time; keep carrying
	end
	carriedEggByUser[player.UserId] = nil
	carried:Destroy()
	local analytics = deps.AnalyticsService
	if analytics ~= nil then
		analytics:track("wild_egg_delivered", { userId = player.UserId })
	end
	incubateAtPlot(player, EggOdds.MEADOW)
end

-- ============================================================================
-- Pads
-- ============================================================================

local function onFreePadTouched(pad: BasePart, hit: BasePart)
	local character = hit.Parent
	local player = if character ~= nil then Players:GetPlayerFromCharacter(character) else nil
	if player == nil then
		return
	end
	local area = deps.WorldService.areaFor(player.UserId)
	if area == nil or area.eggPad ~= pad then
		return
	end
	local allowed = RateLimiter.allow(PAD_LIMIT_NAME, player.UserId)
	if not allowed then
		return
	end
	if activeEggByUser[player.UserId] == true then
		return
	end
	local profile = deps.DataService:getProfile(player.UserId)
	if profile == nil then
		return
	end
	-- The free pad IS the FTUE, not an income source: it hands out exactly
	-- the starter pair, then goes inert (standing on it farmed an egg every
	-- ~7 s in the live probe). Wild eggs and the shop are the sustain.
	if profile.hatchCount >= #EggOdds.STARTER_SEQUENCE then
		return
	end
	incubateAtPlot(player, EggOdds.MEADOW)
end

-- Shop purchases re-arm SPATIALLY: after a buy, the player must move
-- REARM_DISTANCE away from the pad before it sells again. Time-based gates
-- failed twice in live probes (standing farms via physics jitter;
-- Touched/TouchEnded counters deadlock because the pairs are asymmetric) -
-- distance is the only signal that cannot fire while parked.

local function onShopPadTouched(pad: BasePart, hit: BasePart)
	local character = hit.Parent
	local player = if character ~= nil then Players:GetPlayerFromCharacter(character) else nil
	if player == nil then
		return
	end
	local userId = player.UserId
	if shopArmed[userId] == false then
		return -- bought already; must leave the pad first
	end
	local area = deps.WorldService.areaFor(userId)
	if area == nil or area.shopPad ~= pad then
		return
	end
	local allowed = RateLimiter.allow(SHOP_LIMIT_NAME, userId)
	if not allowed then
		return
	end
	if activeEggByUser[userId] == true then
		return
	end
	if not deps.EconomyService:trySpend(player, GameConfig.BASIC_EGG_PRICE) then
		return
	end
	shopArmed[userId] = false
	local analytics = deps.AnalyticsService
	if analytics ~= nil then
		analytics:track("egg_bought", { userId = userId, price = GameConfig.BASIC_EGG_PRICE })
	end
	incubateAtPlot(player, EggOdds.BASIC_SHOP)
end

-- ============================================================================
-- Lifecycle
-- ============================================================================

function EggService:Init(registryDeps: { [string]: any })
	deps = registryDeps
end

function EggService:Start(_registryDeps: { [string]: any })
	RateLimiter.configure(PAD_LIMIT_NAME, { capacity = 2, refillPerSecond = 0.5 })
	RateLimiter.configure(SHOP_LIMIT_NAME, { capacity = 2, refillPerSecond = 0.5 })

	local greybox = workspace:FindFirstChild("Greybox") :: Folder
	for _, descendant in greybox:GetDescendants() do
		if not descendant:IsA("BasePart") then
			continue
		end
		local kind = descendant:GetAttribute("PadKind")
		if kind == "FreeEgg" then
			table.insert(
				connections,
				descendant.Touched:Connect(function(hit)
					onFreePadTouched(descendant, hit)
				end)
			)
		elseif kind == "Shop" then
			table.insert(
				connections,
				descendant.Touched:Connect(function(hit)
					onShopPadTouched(descendant, hit)
				end)
			)
		elseif kind == "PlotFloor" then
			table.insert(
				connections,
				descendant.Touched:Connect(function(hit)
					onPlotFloorTouched(descendant, hit)
				end)
			)
		end
	end

	spawning = true
	task.spawn(function()
		while spawning do
			task.wait(GameConfig.WILD_EGG_SPAWN_SECONDS)
			if countWildEggs() < GameConfig.WILD_EGG_MAX and #Players:GetPlayers() > 0 then
				spawnWildEgg()
			end
		end
	end)
	task.spawn(function()
		while spawning do
			task.wait(0.25)
			sweepPickups()
		end
	end)

	table.insert(
		connections,
		Players.PlayerRemoving:Connect(function(player)
			activeEggByUser[player.UserId] = nil
			shopArmed[player.UserId] = nil
			local carried = carriedEggByUser[player.UserId]
			if carried ~= nil then
				carried:Destroy()
				carriedEggByUser[player.UserId] = nil
			end
		end)
	)
end

function EggService:Stop()
	spawning = false
	for _, c in connections do
		c:Disconnect()
	end
	connections = {}
end

return EggService
