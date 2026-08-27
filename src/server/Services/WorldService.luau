--!strict
-- WorldService - the Week 1 grey-box world, built from code at boot so the
-- repo stays the source of truth (no Studio-authored geometry yet; real
-- plots + layout data arrive in Week 2 from the ported PlotService).
--
-- Eight areas on a ring around a centre platform. Each area: a spawn spot,
-- a FREE EGG pad (green), a MIXER pod (purple) and 8 pet stands. Everything
-- gameplay-relevant is smoke-testable by automation: pads are Touched
-- surfaces, never ProximityPrompts (vault: the MCP play client cannot drive
-- prompts).
--
-- Clients find things BY ATTRIBUTE, never by name (Magic Mailroom ADR-017).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local RarityUtil = require(Shared.Utilities.RarityUtil)

local EggOdds = require(script.Parent.Parent.Data.EggOdds)

local AREA_RADIUS = 70 -- ring radius from world centre
local STAND_SLOTS = 8

export type Area = {
	index: number,
	origin: CFrame,
	eggPad: BasePart,
	mixerPod: BasePart,
	shopPad: BasePart,
	floor: BasePart,
	stands: { BasePart }, -- pedestal discs, slot 1..8
	eggSpot: CFrame, -- where spawned eggs sit
	mixerEggSpot: CFrame,
}

local WorldService = {}

local deps: { [string]: any } = {}
local areas: { Area } = {}
local areaByUser: { [number]: Area } = {}
local connections: { RBXScriptConnection } = {}

local function flatPart(name: string, size: Vector3, cframe: CFrame, color: Color3, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Anchored = true
	part.Color = color
	part.TopSurface = Enum.SurfaceType.Smooth
	part.Material = Enum.Material.SmoothPlastic
	part.Parent = parent
	return part
end

local function buildArea(index: number, parent: Instance): Area
	local angle = (index - 1) / GameConfig.PLOT_COUNT * math.pi * 2
	local origin = CFrame.new(math.cos(angle) * AREA_RADIUS, 0, math.sin(angle) * AREA_RADIUS)
		* CFrame.Angles(0, -angle + math.pi / 2, 0)

	local folder = Instance.new("Folder")
	folder.Name = `Area{index}`
	folder:SetAttribute("AreaIndex", index)
	folder.Parent = parent

	local floor = flatPart(
		"Floor",
		Vector3.new(40, 1, 40),
		origin * CFrame.new(0, -0.5, 0),
		Color3.fromRGB(120, 120, 124),
		folder
	)
	-- The plot line, as a surface: a carried egg counts once its carrier
	-- stands on their OWN floor (Steal An Egg's rule; also the carry infra
	-- theft will reuse in Week 4 - the RULE ships now, the stealing does not).
	floor.CanTouch = true
	floor:SetAttribute("AreaIndex", index)
	floor:SetAttribute("PadKind", "PlotFloor")

	local eggPad = flatPart(
		"FreeEggPad",
		Vector3.new(6, 0.4, 6),
		origin * CFrame.new(-10, 0.2, -8),
		Color3.fromRGB(80, 200, 100),
		folder
	)
	eggPad.CanTouch = true
	eggPad:SetAttribute("AreaIndex", index)
	eggPad:SetAttribute("PadKind", "FreeEgg")

	local mixerPod = Instance.new("Part")
	mixerPod.Name = "MixerPod"
	mixerPod.Shape = Enum.PartType.Cylinder
	mixerPod.Size = Vector3.new(0.6, 8, 8)
	mixerPod.CFrame = origin * CFrame.new(10, 0.3, -8) * CFrame.Angles(0, 0, math.rad(90))
	mixerPod.Anchored = true
	mixerPod.Color = Color3.fromRGB(160, 90, 220)
	mixerPod.Material = Enum.Material.Neon -- authored darker than target (vault)
	mixerPod:SetAttribute("AreaIndex", index)
	mixerPod:SetAttribute("PadKind", "Mixer")
	mixerPod.Parent = folder

	-- Basic egg shop pad: fixed price, odds card on the sign (policy: odds
	-- visible BEFORE purchase, composed from the same server table the roll
	-- uses so they can never disagree).
	local shopPad = flatPart(
		"ShopPad",
		Vector3.new(5, 0.4, 5),
		origin * CFrame.new(0, 0.2, -14),
		Color3.fromRGB(235, 200, 80),
		folder
	)
	shopPad.CanTouch = true
	shopPad:SetAttribute("AreaIndex", index)
	shopPad:SetAttribute("PadKind", "Shop")

	-- Pedestal discs, two rows of four behind the pads. Lock state is
	-- per-player and applied by restylePedestals once the profile loads.
	local stands: { BasePart } = {}
	for slot = 1, STAND_SLOTS do
		local row = math.ceil(slot / 4)
		local col = (slot - 1) % 4
		local disc = Instance.new("Part")
		disc.Shape = Enum.PartType.Cylinder
		disc.Name = `Stand{slot}`
		disc.Size = Vector3.new(0.2, 4, 4)
		disc.CFrame = origin * CFrame.new(-9 + col * 6, 0.1, 4 + row * 7) * CFrame.Angles(0, 0, math.rad(90))
		disc.Anchored = true
		disc.CanTouch = true
		disc.Color = Color3.fromRGB(90, 90, 96)
		disc:SetAttribute("AreaIndex", index)
		disc:SetAttribute("StandSlot", slot)
		disc.Parent = folder
		stands[slot] = disc
	end

	-- Signs a stranger can read from spawn: the only "instructions" allowed.
	local shopOdds = RarityUtil.oddsPercent(EggOdds.BASIC_SHOP)
	local oddsLines = {}
	for _, entry in EggOdds.BASIC_SHOP do
		table.insert(oddsLines, string.format("%s %.0f%%", entry.id, shopOdds[entry.id]))
	end
	local signText: { [string]: string } = {
		FreeEgg = "FREE EGG",
		Mixer = "MIXER",
		Shop = `BASIC EGG ${GameConfig.BASIC_EGG_PRICE}\n{table.concat(oddsLines, " · ")}`,
	}
	for _, pad in { eggPad :: BasePart, mixerPod :: BasePart, shopPad :: BasePart } do
		local gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromScale(10, 2.6)
		-- StudsOffset (camera space): the Mixer pod is a rotated cylinder,
		-- so a WorldSpace offset walks sideways with the part's orientation
		-- instead of up (same trap as the pedestal price tags).
		gui.StudsOffset = Vector3.new(0, if pad == mixerPod then 7 else 5.5, 0)
		gui.MaxDistance = 60
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.FredokaOne
		label.TextScaled = true
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextStrokeTransparency = 0.1
		label.Text = signText[pad:GetAttribute("PadKind") :: string] or "?"
		label.Parent = gui
		gui.Parent = pad
	end

	return {
		index = index,
		origin = origin,
		eggPad = eggPad,
		mixerPod = mixerPod,
		shopPad = shopPad,
		floor = floor,
		stands = stands,
		eggSpot = origin * CFrame.new(-10, 1.5, -3),
		mixerEggSpot = origin * CFrame.new(10, 1.5, -3),
	}
end

-- Price for a pedestal slot (pads 3..8; 1-2 are free), nil when not priced.
function WorldService.pedestalPrice(slot: number): number?
	if slot <= GameConfig.PEDESTALS_UNLOCKED_AT_START then
		return nil
	end
	return GameConfig.PEDESTAL_PRICES[slot - GameConfig.PEDESTALS_UNLOCKED_AT_START]
end

-- Restyles an area's pedestals for its OWNER's progress: lit for unlocked,
-- dark + price tag for locked. Idempotent - reuses the tag gui by name
-- instead of destroy-and-reclone (the flicker lesson).
function WorldService.restylePedestals(area: Area, pedestalsUnlocked: number)
	for slot, disc in area.stands do
		local unlocked = slot <= pedestalsUnlocked
		disc.Color = if unlocked then Color3.fromRGB(180, 220, 190) else Color3.fromRGB(60, 60, 66)
		local tag = disc:FindFirstChild("PriceTag") :: BillboardGui?
		if unlocked then
			if tag ~= nil then
				tag:Destroy()
			end
			continue
		end
		local price = WorldService.pedestalPrice(slot)
		if price == nil then
			continue
		end
		if tag == nil then
			local gui = Instance.new("BillboardGui")
			gui.Name = "PriceTag"
			gui.Size = UDim2.fromScale(4, 1)
			-- StudsOffset, NOT StudsOffsetWorldSpace: the discs are cylinders
			-- rotated 90 deg, and the WorldSpace offset follows the adornee's
			-- orientation - "+5 up" became "5 studs sideways at ground level"
			-- (Yasin's play report). Camera-space +Y is always screen-up.
			gui.StudsOffset = Vector3.new(0, 5, 0)
			gui.MaxDistance = 50
			local label = Instance.new("TextLabel")
			label.Name = "Label"
			label.Size = UDim2.fromScale(1, 1)
			label.BackgroundTransparency = 1
			label.Font = Enum.Font.FredokaOne
			label.TextScaled = true
			label.TextColor3 = Color3.fromRGB(255, 224, 120)
			label.TextStrokeTransparency = 0.2
			label.Parent = gui
			gui.Parent = disc
			tag = gui
		end
		((tag :: BillboardGui):FindFirstChild("Label") :: TextLabel).Text = `${price}`
	end
end

function WorldService.areaFor(userId: number): Area?
	return areaByUser[userId]
end

function WorldService.standCFrame(area: Area, slot: number): CFrame
	local row = math.ceil(slot / 4)
	local col = (slot - 1) % 4
	return area.origin * CFrame.new(-9 + col * 6, 0.25, 4 + row * 7)
end

local function assignArea(player: Player)
	local taken: { [number]: boolean } = {}
	for _, area in areaByUser do
		taken[area.index] = true
	end
	for _, area in areas do
		if not taken[area.index] then
			areaByUser[player.UserId] = area
			local analytics = deps.AnalyticsService
			if analytics ~= nil then
				analytics:funnelMark(player.UserId, "claim")
			end
			-- Spawn the character at its area.
			local function place(character: Model)
				character:PivotTo(area.origin * CFrame.new(0, 3.5, 8))
			end
			if player.Character ~= nil then
				place(player.Character)
			end
			table.insert(connections, player.CharacterAdded:Connect(place))
			return
		end
	end
	warn(`[WorldService] no free area for {player.Name} (MaxPlayers must be <= PLOT_COUNT)`)
end

function WorldService:Init(registryDeps: { [string]: any })
	deps = registryDeps
end

-- A wild-egg landing spot on the Meadow ring (shared ground between plots).
function WorldService.meadowSpawnCFrame(rng: Random): CFrame
	local angle = rng:NextNumber() * math.pi * 2
	local radius = 14 + rng:NextNumber() * 8
	return CFrame.new(math.cos(angle) * radius, 1.2, math.sin(angle) * radius)
end

function WorldService:Start(_registryDeps: { [string]: any })
	local root = Instance.new("Folder")
	root.Name = "Greybox"
	root.Parent = workspace

	-- The Meadow: shared ground in the middle, where wild eggs land.
	flatPart("Meadow", Vector3.new(50, 1, 50), CFrame.new(0, -0.5, 0), Color3.fromRGB(110, 170, 110), root)
	for i = 1, GameConfig.PLOT_COUNT do
		table.insert(areas, buildArea(i, root))
	end

	-- Buying a pedestal is touching its disc with enough coins - tycoon
	-- button grammar, no UI needed. Rate limiting keeps Touched chatter out
	-- of the spend path.
	local function onStandTouched(disc: BasePart, hit: BasePart)
		local character = hit.Parent
		local player = if character ~= nil then Players:GetPlayerFromCharacter(character) else nil
		if player == nil then
			return
		end
		local area = areaByUser[player.UserId]
		if area == nil or area.index ~= disc:GetAttribute("AreaIndex") then
			return
		end
		local data = deps.DataService
		local economy = deps.EconomyService
		local profile = if data ~= nil then data:getProfile(player.UserId) else nil
		if profile == nil or economy == nil then
			return
		end
		local slot = disc:GetAttribute("StandSlot") :: number
		-- Only the NEXT locked pedestal is purchasable (prices are a ladder).
		if slot ~= profile.pedestalsUnlocked + 1 then
			return
		end
		local price = WorldService.pedestalPrice(slot)
		if price == nil or not economy:trySpend(player, price) then
			return
		end
		profile.pedestalsUnlocked = slot
		data:markDirty(player.UserId)
		WorldService.restylePedestals(area, slot)
		-- A Box pet takes the new pedestal immediately - buying a pad must
		-- visibly DO something, or boxed pets read as lost (play report).
		local pets = deps.PetService
		if pets ~= nil then
			pets:promoteFromBox(player)
		end
		local analytics = deps.AnalyticsService
		if analytics ~= nil then
			analytics:track("pedestal_bought", { userId = player.UserId, slot = slot, price = price })
		end
	end

	for _, area in areas do
		WorldService.restylePedestals(area, GameConfig.PEDESTALS_UNLOCKED_AT_START)
		for _, disc in area.stands do
			table.insert(
				connections,
				disc.Touched:Connect(function(hit)
					onStandTouched(disc, hit)
				end)
			)
		end
	end

	-- Owner's saved progress restyles their plot on load.
	local data = deps.DataService
	if data ~= nil then
		data.onProfileLoaded(function(player: Player, profile)
			local area = areaByUser[player.UserId]
			if area ~= nil then
				WorldService.restylePedestals(area, profile.pedestalsUnlocked)
			end
		end)
	end

	table.insert(connections, Players.PlayerAdded:Connect(assignArea))
	table.insert(
		connections,
		Players.PlayerRemoving:Connect(function(player)
			local area = areaByUser[player.UserId]
			if area ~= nil then
				-- The next tenant starts from the default lock state.
				WorldService.restylePedestals(area, GameConfig.PEDESTALS_UNLOCKED_AT_START)
			end
			areaByUser[player.UserId] = nil
		end)
	)
	for _, player in Players:GetPlayers() do
		if areaByUser[player.UserId] == nil then
			assignArea(player)
		end
	end

	print(`[WorldService] grey-box built ({#areas} areas)`)
end

function WorldService:Stop()
	for _, c in connections do
		c:Disconnect()
	end
	connections = {}
end

return WorldService
