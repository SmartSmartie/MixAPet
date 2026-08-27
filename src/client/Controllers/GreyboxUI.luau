--!strict
-- GreyboxUI - the Week 1 client surface: toast stack, hatch reveal card and
-- the two-slot Mixer picker. Deliberately ugly-but-readable; the real UI
-- pass (one card component + one modal frame) is Week 4. Everything renders
-- from server pushes; the only thing the client ever sends is MixRequest
-- with two ids.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RemoteDefinitions = require(Shared.Network.RemoteDefinitions)
local Tiers = require(Shared.Data.Tiers)

type PetEntry = {
	id: string,
	displayName: string,
	tier: string,
	mutations: { string },
	generation: number,
	inBox: boolean?,
}

local GreyboxUI = {}

local pets: { PetEntry } = {} -- last PetSync state; the picker renders this
local selected: { [string]: boolean } = {}
local screen: ScreenGui
local toastColumn: Frame
local pickerFrame: Frame?
local revealFrame: Frame?

local function makeText(parent: Instance, size: UDim2, pos: UDim2, text: string, color: Color3?): TextLabel
	local label = Instance.new("TextLabel")
	label.Size = size
	label.Position = pos
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = color or Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.2
	label.Text = text
	label.Parent = parent
	return label
end

-- ============================================================================
-- Toasts
-- ============================================================================

function GreyboxUI.toast(text: string)
	local item = Instance.new("TextLabel")
	item.Size = UDim2.new(1, 0, 0, 34)
	item.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
	item.BackgroundTransparency = 0.25
	item.Font = Enum.Font.FredokaOne
	item.TextScaled = true
	item.TextColor3 = Color3.fromRGB(255, 224, 120)
	item.Text = text
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = item
	item.Parent = toastColumn
	task.delay(4, function()
		item:Destroy()
	end)
end

-- ============================================================================
-- Reveal card (shake/crack/burst live on the egg; the card is the payoff)
-- ============================================================================

local function showReveal(payload: {
	displayName: string,
	tier: string,
	mutations: { string },
	isNewSpecies: boolean,
	inBox: boolean?,
})
	if revealFrame ~= nil then
		revealFrame:Destroy()
		revealFrame = nil
	end
	local card = Instance.new("Frame")
	card.Size = UDim2.fromOffset(300, 170)
	card.AnchorPoint = Vector2.new(0.5, 0)
	card.Position = UDim2.fromScale(0.5, 0.3)
	-- The picker draws OVER the card (higher ZIndex): a reveal landing while
	-- the picker is open must not bury the thing the player is touching.
	card.ZIndex = 5
	card.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 14)
	corner.Parent = card
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Color = Tiers.COLOR[payload.tier] or Color3.new(1, 1, 1)
	stroke.Parent = card

	makeText(card, UDim2.fromScale(1, 0.4), UDim2.fromScale(0, 0.08), payload.displayName)
	makeText(
		card,
		UDim2.fromScale(1, 0.22),
		UDim2.fromScale(0, 0.5),
		payload.tier,
		Tiers.COLOR[payload.tier] or Color3.new(1, 1, 1)
	)
	local mutationText = if #payload.mutations > 0 then table.concat(payload.mutations, " · ") else ""
	if payload.isNewSpecies then
		mutationText = "★ NEW SPECIES " .. mutationText
	end
	if payload.inBox then
		-- Without this line a boxed hatch reads as the pet vanishing.
		mutationText = mutationText .. (if mutationText ~= "" then "  " else "") .. "→ Pet Box (buy a pad!)"
	end
	if mutationText ~= "" then
		local color = if payload.inBox then Color3.fromRGB(255, 200, 120) else Color3.fromRGB(180, 240, 180)
		makeText(card, UDim2.fromScale(1, 0.2), UDim2.fromScale(0, 0.74), mutationText, color)
	end

	card.Parent = screen
	revealFrame = card
	task.delay(3.5, function()
		if revealFrame == card then
			card:Destroy()
			revealFrame = nil
		end
	end)
end

-- ============================================================================
-- Mixer picker: tap two pets, MIX lights up, one more tap fires the remote.
-- ============================================================================

local function closePicker()
	if pickerFrame ~= nil then
		pickerFrame:Destroy()
		pickerFrame = nil
	end
	selected = {}
end

local function openPicker()
	closePicker()
	local frame = Instance.new("Frame")
	-- Scale height with the viewport (a fixed 380 px clipped the MIX button
	-- clean off an iPhone's 361 px landscape viewport - device-sim finding);
	-- the constraint keeps it card-sized on desktop.
	frame.Size = UDim2.new(0, 320, 0.92, 0)
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.ZIndex = 10
	local sizeConstraint = Instance.new("UISizeConstraint")
	sizeConstraint.MaxSize = Vector2.new(320, 380)
	sizeConstraint.MinSize = Vector2.new(280, 240)
	sizeConstraint.Parent = frame
	frame.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 14)
	corner.Parent = frame

	makeText(frame, UDim2.new(1, 0, 0, 40), UDim2.fromOffset(0, 4), "PICK TWO PETS")

	local close = Instance.new("TextButton")
	close.Size = UDim2.fromOffset(36, 36)
	close.Position = UDim2.new(1, -30, 0, -10)
	close.BackgroundColor3 = Color3.fromRGB(220, 70, 70)
	close.Font = Enum.Font.FredokaOne
	close.TextScaled = true
	close.TextColor3 = Color3.new(1, 1, 1)
	close.Text = "X"
	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(1, 0)
	closeCorner.Parent = close
	close.Activated:Connect(closePicker)
	close.Parent = frame

	local list = Instance.new("ScrollingFrame")
	list.Size = UDim2.new(1, -20, 1, -130)
	list.Position = UDim2.fromOffset(10, 48)
	list.BackgroundTransparency = 1
	list.CanvasSize = UDim2.fromOffset(0, 0)
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollBarThickness = 6
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.Parent = list
	list.Parent = frame

	local mixButton = Instance.new("TextButton")

	local function refreshMixButton()
		local count = 0
		for _ in selected do
			count += 1
		end
		mixButton.BackgroundColor3 = if count == 2 then Color3.fromRGB(88, 200, 108) else Color3.fromRGB(90, 90, 96)
		mixButton.Text = if count == 2 then "MIX!" else `PICK {2 - count} MORE`
	end

	for _, pet in pets do
		local row = Instance.new("TextButton")
		row.Size = UDim2.new(1, -8, 0, 60) -- touch target >= 60 px
		row.BackgroundColor3 = Color3.fromRGB(46, 46, 54)
		row.Font = Enum.Font.FredokaOne
		row.TextScaled = true
		row.TextColor3 = Tiers.COLOR[pet.tier] or Color3.new(1, 1, 1)
		local mutationSuffix = if #pet.mutations > 0 then " (" .. table.concat(pet.mutations, " ") .. ")" else ""
		local boxSuffix = if pet.inBox then " [Box]" else ""
		row.Text = pet.displayName .. mutationSuffix .. boxSuffix
		local rowCorner = Instance.new("UICorner")
		rowCorner.CornerRadius = UDim.new(0, 8)
		rowCorner.Parent = row
		local rowStroke = Instance.new("UIStroke")
		rowStroke.Thickness = 2
		rowStroke.Color = Color3.fromRGB(20, 20, 24)
		rowStroke.Parent = row
		row.Activated:Connect(function()
			if selected[pet.id] then
				selected[pet.id] = nil
				rowStroke.Color = Color3.fromRGB(20, 20, 24)
			else
				local count = 0
				for _ in selected do
					count += 1
				end
				if count >= 2 then
					return
				end
				selected[pet.id] = true
				rowStroke.Color = Color3.fromRGB(88, 200, 108)
			end
			refreshMixButton()
		end)
		row.Parent = list
	end

	mixButton.Size = UDim2.new(1, -20, 0, 64)
	mixButton.Position = UDim2.new(0, 10, 1, -74)
	mixButton.Font = Enum.Font.FredokaOne
	mixButton.TextScaled = true
	mixButton.TextColor3 = Color3.new(1, 1, 1)
	local mixCorner = Instance.new("UICorner")
	mixCorner.CornerRadius = UDim.new(0, 10)
	mixCorner.Parent = mixButton
	refreshMixButton()
	mixButton.Activated:Connect(function()
		local ids = {}
		for id in selected do
			table.insert(ids, id)
		end
		if #ids ~= 2 then
			return
		end
		closePicker()
		local remote = RemoteDefinitions.getRemote("MixRequest") :: RemoteFunction
		local ok, err = remote:InvokeServer(ids[1], ids[2])
		if not ok then
			GreyboxUI.toast(`Mix failed: {err}`)
		end
	end)
	mixButton.Parent = frame

	frame.Parent = screen
	pickerFrame = frame
end

-- ============================================================================
-- Wiring
-- ============================================================================

function GreyboxUI.start()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	screen = Instance.new("ScreenGui")
	screen.Name = "GreyboxUI"
	screen.ResetOnSpawn = false
	-- Explicit, not default: under Global z-indexing the popup frames
	-- (ZIndex 5/10) sort ABOVE their own child labels (ZIndex 1) - the
	-- "black box with no text" bug. Sibling mode keeps children above
	-- their parent regardless of ZIndex.
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Parent = playerGui

	toastColumn = Instance.new("Frame")
	toastColumn.Size = UDim2.new(0, 420, 0.4, 0)
	toastColumn.Position = UDim2.new(0.5, -210, 0, 8)
	toastColumn.BackgroundTransparency = 1
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 4)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Parent = toastColumn
	toastColumn.Parent = screen

	-- Coins HUD: reads the replicated "Coins" player attribute - the server
	-- writes it, nothing to request.
	local coinsLabel = Instance.new("TextLabel")
	coinsLabel.Size = UDim2.fromOffset(160, 40)
	coinsLabel.Position = UDim2.fromOffset(12, 12)
	coinsLabel.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
	coinsLabel.BackgroundTransparency = 0.2
	coinsLabel.Font = Enum.Font.FredokaOne
	coinsLabel.TextScaled = true
	coinsLabel.TextColor3 = Color3.fromRGB(255, 224, 120)
	coinsLabel.TextStrokeTransparency = 0.2
	local coinsCorner = Instance.new("UICorner")
	coinsCorner.CornerRadius = UDim.new(0, 10)
	coinsCorner.Parent = coinsLabel
	local player = Players.LocalPlayer
	local function refreshCoins()
		coinsLabel.Text = `$ {tostring(player:GetAttribute("Coins") or 0)}`
	end
	refreshCoins()
	player:GetAttributeChangedSignal("Coins"):Connect(refreshCoins)
	coinsLabel.Parent = screen

	-- Pet Box counter: only visible while something is boxed.
	local boxLabel = Instance.new("TextLabel")
	boxLabel.Size = UDim2.fromOffset(160, 30)
	boxLabel.Position = UDim2.fromOffset(12, 56)
	boxLabel.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
	boxLabel.BackgroundTransparency = 0.2
	boxLabel.Font = Enum.Font.FredokaOne
	boxLabel.TextScaled = true
	boxLabel.TextColor3 = Color3.fromRGB(255, 200, 120)
	boxLabel.TextStrokeTransparency = 0.2
	boxLabel.Visible = false
	local boxCorner = Instance.new("UICorner")
	boxCorner.CornerRadius = UDim.new(0, 10)
	boxCorner.Parent = boxLabel
	boxLabel.Parent = screen;

	(RemoteDefinitions.getRemote("PetSync") :: RemoteEvent).OnClientEvent:Connect(function(payload: { PetEntry })
		pets = payload
		local boxed = 0
		for _, pet in pets do
			if pet.inBox then
				boxed += 1
			end
		end
		boxLabel.Text = `Box: {boxed}`
		boxLabel.Visible = boxed > 0
	end);
	(RemoteDefinitions.getRemote("HatchReveal") :: RemoteEvent).OnClientEvent:Connect(showReveal);
	(RemoteDefinitions.getRemote("Toast") :: RemoteEvent).OnClientEvent:Connect(GreyboxUI.toast);
	(RemoteDefinitions.getRemote("OpenMixer") :: RemoteEvent).OnClientEvent:Connect(function()
		if pickerFrame == nil then
			openPicker()
		end
	end)
end

return GreyboxUI
