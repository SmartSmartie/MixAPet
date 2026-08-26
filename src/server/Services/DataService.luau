--!strict
-- DataService - profile lifecycle. Load-with-lock on join, autosave,
-- final save on leave, BindToClose. The transaction rules live in
-- Systems/ProfileStore; the shape lives in Data/ProfileSchema; this file
-- owns WHEN those run and what happens to the player when they fail.
--
-- FAILURE POLICY (the whole point): a profile that cannot be loaded is a
-- KICK, never a fresh profile. A fresh profile on error was the old
-- project's silent-wipe bug. The player re-joins; their data is intact.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)

local ProfileSchema = require(script.Parent.Parent.Data.ProfileSchema)
local ProfileStore = require(script.Parent.Parent.Systems.ProfileStore)

local STORE_NAME = "PlayerProfiles"
local LOAD_RETRIES = 5 -- x 2 s = a crashed server's lock clears within TTL anyway
local LOAD_RETRY_DELAY = 2

local KICK_LOCKED = "Your data is still locked by another session. Rejoin in a minute - nothing is lost."
local KICK_ERROR = "Your data could not be loaded safely, so nothing was touched. Please rejoin."

local DataService = {}

local deps: { [string]: any } = {}
local connections: { RBXScriptConnection } = {}
local sessionId = ""
local profiles: { [number]: ProfileSchema.Profile } = {}
local dirty: { [number]: boolean } = {}
local loading: { [number]: boolean } = {}
local autosaving = false

-- Fired (via registered callbacks) when a profile finishes loading, so
-- gameplay services can hydrate. Callbacks run in load order, on the load
-- thread.
local loadedCallbacks: { (player: Player, profile: ProfileSchema.Profile) -> () } = {}

local function keyFor(userId: number): string
	return `p_{userId}`
end

-- In-Studio fallback when the real DataStore API is unavailable (API access
-- off, or offline). Same UpdateAsync contract, memory-backed, LOUD about
-- it: nothing "saves" for real in this mode.
local function memoryStore(): ProfileStore.StoreLike
	local data: { [string]: any } = {}
	return {
		UpdateAsync = function(_self, key: string, transform: (any) -> any?)
			local decoded = if data[key] ~= nil then HttpService:JSONDecode(data[key]) else nil
			local result = transform(decoded)
			if result ~= nil then
				-- JSON round-trip mimics real DataStore serialization limits.
				data[key] = HttpService:JSONEncode(result)
			end
			return if result ~= nil then result else decoded
		end,
	} :: any
end

function DataService.onProfileLoaded(callback: (player: Player, profile: ProfileSchema.Profile) -> ())
	table.insert(loadedCallbacks, callback)
end

function DataService:getProfile(userId: number): ProfileSchema.Profile?
	return profiles[userId]
end

function DataService:isLoaded(userId: number): boolean
	return profiles[userId] ~= nil
end

function DataService:markDirty(userId: number)
	if profiles[userId] ~= nil then
		dirty[userId] = true
	end
end

local function saveProfile(userId: number, release: boolean): boolean
	local profile = profiles[userId]
	if profile == nil then
		return false
	end
	-- Clear the flag BEFORE the yield: a markDirty landing mid-save must
	-- survive to the next pass (old bug 5).
	dirty[userId] = nil
	local state, err = ProfileStore.save(keyFor(userId), sessionId, profile, release)
	if state == "saved" then
		return true
	end
	if state == "stolen" then
		-- A newer session owns the profile; ours is stale. Drop it so the
		-- autosaver stops flogging a lock we lost.
		warn(`[DataService] lock for {userId} taken by another session; discarding local copy`)
		profiles[userId] = nil
		dirty[userId] = nil
		return false
	end
	warn(`[DataService] save failed for {userId}: {err}`)
	dirty[userId] = true -- try again next autosave
	return false
end

local function loadFor(player: Player)
	local userId = player.UserId
	if loading[userId] or profiles[userId] ~= nil then
		return
	end
	loading[userId] = true

	local state: ProfileStore.LoadResult, profile: ProfileSchema.Profile?, err: string?
	for attempt = 1, LOAD_RETRIES do
		state, profile, err = ProfileStore.load(keyFor(userId), sessionId)
		if state ~= "locked" then
			break
		end
		-- Locked = the previous server's final save is probably in flight.
		if attempt < LOAD_RETRIES and player.Parent ~= nil then
			task.wait(LOAD_RETRY_DELAY)
		end
	end
	loading[userId] = nil

	-- Fast-leave race (old bug 4): the player may be gone by the time the
	-- yield returns. If we claimed the lock, release it; never keep a ghost.
	if player.Parent == nil then
		if state == "loaded" and profile ~= nil then
			profiles[userId] = profile
			saveProfile(userId, true)
			profiles[userId] = nil
		end
		return
	end

	if state == "loaded" and profile ~= nil then
		profiles[userId] = profile
		local analytics = deps.AnalyticsService
		if analytics ~= nil then
			analytics:track("profile_loaded", { userId = userId, hatchCount = profile.hatchCount })
		end
		for _, callback in loadedCallbacks do
			local ok, cbErr = pcall(callback, player, profile)
			if not ok then
				warn(`[DataService] onProfileLoaded callback failed: {cbErr}`)
			end
		end
	elseif state == "locked" then
		player:Kick(KICK_LOCKED)
	else
		warn(`[DataService] load error for {userId}: {err}`)
		player:Kick(KICK_ERROR)
	end
end

function DataService:Init(registryDeps: { [string]: any })
	deps = registryDeps
	sessionId = `{game.JobId ~= "" and game.JobId or "studio"}|{HttpService:GenerateGUID(false)}`

	local ok, realStore = pcall(function()
		local DataStoreService = game:GetService("DataStoreService")
		local s = DataStoreService:GetDataStore(STORE_NAME)
		-- Probe: GetDataStore succeeds even without API access; the first
		-- request is what throws. Probe now so the fallback decision is
		-- made once, at boot, not per-player.
		s:UpdateAsync(`__boot_probe`, function(v)
			return v or { at = os.time() }
		end)
		return s
	end)
	if ok then
		ProfileStore.setStore(realStore :: any)
	else
		warn(
			"[DataService] DataStore API unavailable - MEMORY STORE ACTIVE, nothing persists! ("
				.. tostring(realStore)
				.. ")"
		)
		ProfileStore.setStore(memoryStore())
	end
end

function DataService:Start(_registryDeps: { [string]: any })
	table.insert(
		connections,
		Players.PlayerAdded:Connect(function(player)
			task.spawn(loadFor, player)
		end)
	)
	table.insert(
		connections,
		Players.PlayerRemoving:Connect(function(player)
			local userId = player.UserId
			if profiles[userId] ~= nil then
				saveProfile(userId, true)
				profiles[userId] = nil
				dirty[userId] = nil
			end
		end)
	)
	for _, player in Players:GetPlayers() do
		task.spawn(loadFor, player)
	end

	autosaving = true
	task.spawn(function()
		while autosaving do
			task.wait(GameConfig.AUTO_SAVE_INTERVAL)
			for userId in dirty do
				saveProfile(userId, false)
			end
		end
	end)

	-- BindToClose: the last line of defence. Studio Play stop also runs it.
	game:BindToClose(function()
		if RunService:IsStudio() and next(profiles) == nil then
			return
		end
		local pending = 0
		for userId in profiles do
			pending += 1
			task.spawn(function()
				saveProfile(userId, true)
				pending -= 1
			end)
		end
		local deadline = os.clock() + 25
		while pending > 0 and os.clock() < deadline do
			task.wait(0.1)
		end
	end)

	print(`[DataService] armed (session {string.sub(sessionId, 1, 8)}..., autosave {GameConfig.AUTO_SAVE_INTERVAL}s)`)
end

function DataService:Stop()
	autosaving = false
	for _, c in connections do
		c:Disconnect()
	end
	connections = {}
end

return DataService
