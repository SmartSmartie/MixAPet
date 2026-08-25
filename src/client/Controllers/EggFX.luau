--!strict
-- EggFX - client-side egg presentation: countdown billboard + the hatch
-- shake. Server owns WHEN an egg hatches (HatchAt attribute, server time);
-- the client only animates toward that moment, so a hacked client changes
-- nothing but its own view. Eggs are found by the "Egg" CollectionService
-- tag, never by name.

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local TAG = "Egg"
local SHAKE_WINDOW = 3 -- seconds before hatch when the wobble starts

local EggFX = {}

local tracked: { [BasePart]: { base: CFrame, label: TextLabel } } = {}

local function watch(egg: Instance)
	if not egg:IsA("BasePart") then
		return
	end
	local gui = Instance.new("BillboardGui")
	gui.Name = "EggTimer"
	gui.Size = UDim2.fromScale(4, 1)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 2.4, 0)
	gui.AlwaysOnTop = true
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.2
	label.Parent = gui
	gui.Parent = egg
	tracked[egg] = { base = egg.CFrame, label = label }
end

local function unwatch(egg: Instance)
	if egg:IsA("BasePart") then
		tracked[egg] = nil
	end
end

function EggFX.start()
	for _, egg in CollectionService:GetTagged(TAG) do
		watch(egg)
	end
	CollectionService:GetInstanceAddedSignal(TAG):Connect(watch)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(unwatch)

	RunService.Heartbeat:Connect(function()
		local now = workspace:GetServerTimeNow()
		for egg, state in tracked do
			if egg.Parent == nil then
				tracked[egg] = nil
				continue
			end
			local hatchAt = egg:GetAttribute("HatchAt")
			if typeof(hatchAt) ~= "number" then
				continue
			end
			local remaining = hatchAt - now
			state.label.Text = if remaining > 0 then string.format("%d s", math.ceil(remaining)) else "..."
			if remaining <= SHAKE_WINDOW then
				-- Escalating wobble: the last seconds should feel alive.
				local intensity = math.clamp((SHAKE_WINDOW - remaining) / SHAKE_WINDOW, 0, 1) * 0.25
				egg.CFrame = state.base
					* CFrame.Angles(
						(math.random() - 0.5) * intensity,
						(math.random() - 0.5) * intensity,
						(math.random() - 0.5) * intensity
					)
			end
		end
	end)
end

return EggFX
