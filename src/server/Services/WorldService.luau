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

local AREA_RADIUS = 70 -- ring radius from world centre
local STAND_SLOTS = 8

export type Area = {
	index: number,
	origin: CFrame,
	eggPad: BasePart,
	mixerPod: BasePart,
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

	flatPart("Floor", Vector3.new(40, 1, 40), origin * CFrame.new(0, -0.5, 0), Color3.fromRGB(120, 120, 124), folder)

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

	-- Stand discs, two rows of four behind the pads.
	for slot = 1, STAND_SLOTS do
		local row = math.ceil(slot / 4)
		local col = (slot - 1) % 4
		local disc = Instance.new("Part")
		disc.Shape = Enum.PartType.Cylinder
		disc.Name = `Stand{slot}`
		disc.Size = Vector3.new(0.2, 4, 4)
		disc.CFrame = origin * CFrame.new(-9 + col * 6, 0.1, 4 + row * 7) * CFrame.Angles(0, 0, math.rad(90))
		disc.Anchored = true
		disc.Color = Color3.fromRGB(90, 90, 96)
		disc:SetAttribute("AreaIndex", index)
		disc:SetAttribute("StandSlot", slot)
		disc.Parent = folder
	end

	-- Signs a stranger can read from spawn: the only "instructions" allowed.
	for _, pad in { eggPad :: BasePart, mixerPod :: BasePart } do
		local gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromScale(8, 2)
		gui.StudsOffsetWorldSpace = Vector3.new(0, 4, 0)
		gui.MaxDistance = 60
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.FredokaOne
		label.TextScaled = true
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextStrokeTransparency = 0.1
		label.Text = if pad:GetAttribute("PadKind") == "FreeEgg" then "FREE EGG" else "MIXER"
		label.Parent = gui
		gui.Parent = pad
	end

	return {
		index = index,
		origin = origin,
		eggPad = eggPad,
		mixerPod = mixerPod,
		eggSpot = origin * CFrame.new(-10, 1.5, -3),
		mixerEggSpot = origin * CFrame.new(10, 1.5, -3),
	}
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

function WorldService:Start(_registryDeps: { [string]: any })
	local root = Instance.new("Folder")
	root.Name = "Greybox"
	root.Parent = workspace

	flatPart("Hub", Vector3.new(30, 1, 30), CFrame.new(0, -0.5, 0), Color3.fromRGB(140, 140, 146), root)
	for i = 1, GameConfig.PLOT_COUNT do
		table.insert(areas, buildArea(i, root))
	end

	table.insert(connections, Players.PlayerAdded:Connect(assignArea))
	table.insert(
		connections,
		Players.PlayerRemoving:Connect(function(player)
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
