--!strict
-- PetAssembler v0 - grey-box pet bodies from Studio primitives, no meshes
-- (Art pipeline rules: budgets first - body <= 3 parts, accessory 1-2
-- parts, min feature 0.5 studs so it reads on a phone).
--
-- The assembly rule IS the readability bet (ADR): body from parent A,
-- palette from parent B, one signature accessory from each parent. Every
-- body carries the shared attachment set (HeadTop, Face, Back, Tail) with a
-- per-body accessory scale table, so any accessory fits any body and a swap
-- is reparent-only.
--
-- Week 1 ships TWO real bodies (Cat, Shark); the other six use the Blob
-- fallback so all 8 species still assemble. Semantic part names (body,
-- head, tail...) are the colour channel: palettes paint by name rule.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Species = require(Shared.Data.Species)
local Tiers = require(Shared.Data.Tiers)

export type AssembleSpec = {
	petId: string,
	displayName: string,
	tier: string,
	bodySpeciesId: string,
	paletteSpeciesId: string,
	accessoryIds: { string },
	mutations: { string },
}

local PetAssembler = {}

-- Parts painted with the SECONDARY palette colour, by semantic name.
local SECONDARY_PARTS: { [string]: boolean } = { belly = true, face = true, nose = true }

-- Per-body accessory scale (rule 7: shared attachments + scale table).
local ACCESSORY_SCALE: { [string]: number } = {
	Cat = 1.0,
	Shark = 1.3,
	Blob = 1.0,
}

local function newPart(name: string, shape: Enum.PartType, size: Vector3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = shape
	part.Size = size
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	return part
end

local function newWedge(name: string, size: Vector3): WedgePart
	local wedge = Instance.new("WedgePart")
	wedge.Name = name
	wedge.Size = size
	wedge.Anchored = true
	wedge.CanCollide = false
	wedge.CanQuery = false
	wedge.CanTouch = false
	return wedge
end

local function addAttachment(root: BasePart, name: string, offset: Vector3)
	local attachment = Instance.new("Attachment")
	attachment.Name = name
	attachment.Position = offset
	attachment.Parent = root
end

-- ============================================================================
-- Bodies. Each builder returns (model, root) with the root at origin and the
-- body resting on y = 0; attachments express where accessories snap.
-- ============================================================================

local function buildCatBody(): (Model, BasePart)
	local model = Instance.new("Model")
	-- body: rounded block, sits on the ground
	local body = newPart("body", Enum.PartType.Block, Vector3.new(1.8, 1.4, 1.2))
	body.CFrame = CFrame.new(0, 0.7, 0)
	body.Parent = model
	-- head: ball forward-top
	local head = newPart("head", Enum.PartType.Ball, Vector3.new(1.2, 1.2, 1.2))
	head.CFrame = CFrame.new(0, 1.7, -0.8)
	head.Parent = model
	-- tail: thin block angled up-back
	local tail = newPart("tail", Enum.PartType.Block, Vector3.new(0.3, 1.1, 0.3))
	tail.CFrame = CFrame.new(0, 1.2, 1.0) * CFrame.Angles(math.rad(35), 0, 0)
	tail.Parent = model

	addAttachment(head, "HeadTop", Vector3.new(0, 0.6, 0))
	addAttachment(head, "Face", Vector3.new(0, 0, -0.6))
	addAttachment(body, "Back", Vector3.new(0, 0.7, 0.2))
	addAttachment(tail, "Tail", Vector3.new(0, 0.55, 0))
	return model, body
end

local function buildSharkBody(): (Model, BasePart)
	local model = Instance.new("Model")
	-- body: long block
	local body = newPart("body", Enum.PartType.Block, Vector3.new(1.4, 1.2, 3.0))
	body.CFrame = CFrame.new(0, 0.9, 0)
	body.Parent = model
	-- nose: wedge tapering forward
	local nose = newWedge("nose", Vector3.new(1.4, 1.2, 1.0))
	nose.CFrame = CFrame.new(0, 0.9, -2.0) * CFrame.Angles(0, math.rad(180), 0)
	nose.Parent = model
	-- tail: upright wedge fin at the back
	local tail = newWedge("tail", Vector3.new(0.4, 1.4, 1.0))
	tail.CFrame = CFrame.new(0, 1.6, 1.8)
	tail.Parent = model

	addAttachment(body, "HeadTop", Vector3.new(0, 0.6, -1.2))
	addAttachment(nose, "Face", Vector3.new(0, 0, -0.5))
	addAttachment(body, "Back", Vector3.new(0, 0.6, 0.4))
	addAttachment(tail, "Tail", Vector3.new(0, 0.7, 0))
	return model, body
end

-- Fallback until the six remaining bodies land in Week 3.
local function buildBlobBody(): (Model, BasePart)
	local model = Instance.new("Model")
	local body = newPart("body", Enum.PartType.Ball, Vector3.new(1.8, 1.8, 1.8))
	body.CFrame = CFrame.new(0, 0.9, 0)
	body.Parent = model
	local belly = newPart("belly", Enum.PartType.Ball, Vector3.new(1.2, 1.2, 1.2))
	belly.CFrame = CFrame.new(0, 0.75, -0.5)
	belly.Parent = model

	addAttachment(body, "HeadTop", Vector3.new(0, 0.9, 0))
	addAttachment(body, "Face", Vector3.new(0, 0.2, -0.9))
	addAttachment(body, "Back", Vector3.new(0, 0.8, 0.3))
	addAttachment(body, "Tail", Vector3.new(0, 0, 0.9))
	return model, body
end

local BODY_BUILDERS: { [string]: () -> (Model, BasePart) } = {
	Cat = buildCatBody,
	Shark = buildSharkBody,
}

-- ============================================================================
-- Accessories. 1-2 parts each; returned model's pivot sits ON the target
-- attachment. Week 1 ships the two signature accessories for the two real
-- bodies; the rest fall back to a simple crest so every hybrid still shows
-- BOTH parents on the silhouette.
-- ============================================================================

local ACCESSORY_ATTACHMENT: { [string]: string } = {
	CatEars = "HeadTop",
	SharkFin = "Back",
	FrogEyes = "HeadTop",
	BeeWings = "Back",
	MushroomCap = "HeadTop",
	RobotAntenna = "HeadTop",
	GhostWisps = "Back",
	DragonHorns = "HeadTop",
}

local function buildCatEars(): Model
	local model = Instance.new("Model")
	for i, x in { -0.35, 0.35 } do
		local ear = newWedge(`ear_{i}`, Vector3.new(0.35, 0.55, 0.5))
		ear.CFrame = CFrame.new(x, 0.28, 0)
		ear.Parent = model
	end
	return model
end

local function buildSharkFin(): Model
	local model = Instance.new("Model")
	local fin = newWedge("fin", Vector3.new(0.35, 1.0, 1.0))
	fin.CFrame = CFrame.new(0, 0.5, 0)
	fin.Parent = model
	return model
end

local function buildCrest(accessoryId: string): Model
	local model = Instance.new("Model")
	local crest = newPart("crest", Enum.PartType.Ball, Vector3.new(0.6, 0.6, 0.6))
	crest.CFrame = CFrame.new(0, 0.3, 0)
	crest:SetAttribute("AccessoryId", accessoryId)
	crest.Parent = model
	return model
end

local ACCESSORY_BUILDERS: { [string]: () -> Model } = {
	CatEars = buildCatEars,
	SharkFin = buildSharkFin,
}

-- ============================================================================
-- Palette + mutation visuals
-- ============================================================================

local function applyPalette(model: Model, paletteSpeciesId: string, mutations: { string })
	local def = Species[paletteSpeciesId]
	if def == nil then
		error(`[PetAssembler] unknown palette species "{paletteSpeciesId}"`, 2)
	end
	local primary, secondary = def.palette.primary, def.palette.secondary

	-- Golden/Rainbow override parent B's palette (accepted readability
	-- compromise from the ADR; accessories still carry parentage).
	local hasGolden = table.find(mutations, "Golden") ~= nil
	local hasRainbow = table.find(mutations, "Rainbow") ~= nil
	local hasVoid = table.find(mutations, "Void") ~= nil
	local hasFrozen = table.find(mutations, "Frozen") ~= nil

	for _, part in model:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end
		local color = if SECONDARY_PARTS[part.Name] then secondary else primary
		local material = Enum.Material.SmoothPlastic
		if hasVoid then
			color = Color3.fromRGB(22, 12, 30)
			material = Enum.Material.Slate
		elseif hasGolden then
			color = Color3.fromRGB(212, 175, 55)
			material = Enum.Material.Metal
		elseif hasRainbow then
			-- Static stand-in; the hue-cycle is client juice (Week 5).
			color = Color3.fromHSV(0.83, 0.6, 0.95)
		elseif hasFrozen then
			color = color:Lerp(Color3.fromRGB(160, 220, 250), 0.55)
			material = Enum.Material.Ice
		end
		part.Color = color
		part.Material = material
	end
end

-- ============================================================================
-- Assembly
-- ============================================================================

function PetAssembler.assemble(spec: AssembleSpec): Model
	local builder = BODY_BUILDERS[spec.bodySpeciesId]
	local model: Model, root: BasePart
	local bodyKind: string
	if builder ~= nil then
		model, root = builder()
		bodyKind = spec.bodySpeciesId
	else
		model, root = buildBlobBody()
		bodyKind = "Blob"
	end
	model.Name = spec.displayName

	-- Accessories: one from each parent, snapped to the shared attachments.
	for _, accessoryId in spec.accessoryIds do
		local accessoryBuilder = ACCESSORY_BUILDERS[accessoryId]
		local accessory = if accessoryBuilder ~= nil then accessoryBuilder() else buildCrest(accessoryId)
		accessory.Name = accessoryId
		local attachmentName = ACCESSORY_ATTACHMENT[accessoryId] or "Back"
		local attachment = model:FindFirstChild(attachmentName, true) :: Attachment?
		local scale = ACCESSORY_SCALE[bodyKind] or 1
		accessory:ScaleTo(scale)
		if attachment ~= nil then
			accessory:PivotTo(attachment.WorldCFrame)
		else
			accessory:PivotTo(model:GetPivot())
		end
		accessory.Parent = model
	end

	-- Tier size + Giant stack, capped x2.5 (design doc s6).
	local scale = Tiers.SIZE_SCALE[spec.tier] or 1
	if table.find(spec.mutations, "Giant") ~= nil then
		scale *= 1.6
	end
	model:ScaleTo(math.min(scale, 2.5))

	applyPalette(model, spec.paletteSpeciesId, spec.mutations)

	-- Shiny: the one particle effect worth having in a grey-box.
	if table.find(spec.mutations, "Shiny") ~= nil then
		local sparkle = Instance.new("ParticleEmitter")
		sparkle.Name = "shiny"
		sparkle.Rate = 6
		sparkle.Lifetime = NumberRange.new(0.6, 1.1)
		sparkle.Speed = NumberRange.new(0.5, 1)
		sparkle.Size = NumberSequence.new(0.15)
		sparkle.LightEmission = 1
		sparkle.Parent = root
	end

	-- Identity for idempotent re-render and audits (ids only over the wire).
	model:SetAttribute("PetId", spec.petId)
	model:SetAttribute("Tier", spec.tier)
	model:SetAttribute("MutationCount", #spec.mutations)
	model.PrimaryPart = root

	-- Nameplate: name + tier colour - the tier channel a grey-box can show.
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "Nameplate"
	billboard.Size = UDim2.fromScale(6, 1.2)
	billboard.StudsOffsetWorldSpace = Vector3.new(0, 3, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 80
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Tiers.COLOR[spec.tier] or Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.2
	local mutationPrefix = if #spec.mutations > 0 then table.concat(spec.mutations, " ") .. " " else ""
	label.Text = mutationPrefix .. spec.displayName
	label.Parent = billboard
	billboard.Parent = root

	return model
end

return PetAssembler
