--!strict
-- SessionService - idle watcher + input ledger feed.
--
-- Ported from Magic Mailroom minus `rateMultiplierFor` (income arrives with
-- the plot loop in Week 2; the decay curve will live with OfflineProduction
-- when that ports). What remains:
--   - ActivityPing handler (rate limited, empty payload by contract),
--   - statusFor(idleSeconds): pure decision the spec pins without a player,
--   - warn via SessionNotice, kick at IDLE_KICK_SECONDS (3 h),
--   - forwards input to AnalyticsService:noteInput for engaged time.
-- The signal is advisory (a modified client can fake it) and that is an
-- ACCEPTED bound: a spoofer wins the right to stay connected, never a coin.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local RemoteDefinitions = require(Shared.Network.RemoteDefinitions)

local RateLimiter = require(script.Parent.Parent.Systems.RateLimiter)

local REMOTE_NAME = "ActivityPing"

-- The client pings at most every 30 s; capacity 3 absorbs reconnect bursts.
local PING_LIMITS = { capacity = 3, refillPerSecond = 1 / 20 }

-- Coarse on purpose: every threshold is minutes long; a one-second sweep
-- would be 60x the work for zero precision anyone can feel.
local WATCH_INTERVAL = 15

local SessionService = {}

local deps: { [string]: any } = {}
local connections: { RBXScriptConnection } = {}
local watching = false

-- userId -> seconds (on the injected clock) of last known input. Joining
-- seeds it: pressing Play IS input, and a nil entry must never read as
-- "idle for three hours" on the first sweep.
local lastInputAt: { [number]: number } = {}
-- userId -> true once the pre-kick warning went out for the CURRENT idle
-- stretch. Cleared by input, so waking and idling again warns again.
local warned: { [number]: boolean } = {}

-- Injectable clock: a spec proving three-hour arithmetic cannot wait three
-- hours. Specs that set it MUST call resetClock.
local clock: () -> number = os.clock

function SessionService.setClock(fn: () -> number)
	clock = fn
end

function SessionService.resetClock()
	clock = os.clock
end

-- Pure decision: what does this much idleness mean?
function SessionService.statusFor(idleSeconds: number): string
	if idleSeconds >= GameConfig.IDLE_KICK_SECONDS then
		return "kick"
	elseif idleSeconds >= GameConfig.IDLE_KICK_SECONDS - GameConfig.IDLE_KICK_WARNING_SECONDS then
		return "warn"
	elseif idleSeconds > GameConfig.IDLE_DECAY_AFTER_SECONDS then
		return "decaying"
	end
	return "active"
end

-- Records one input. Called by the ActivityPing handler and by anything
-- server-side that witnesses a real player action.
function SessionService:noteInput(userId: number)
	lastInputAt[userId] = clock()
	warned[userId] = nil
	local analytics = deps.AnalyticsService
	if analytics ~= nil and analytics.noteInput ~= nil then
		analytics:noteInput(userId)
	end
end

-- A user this service has never seen reads as active: the failure mode of
-- guessing "idle" is kicking someone who just arrived.
function SessionService:idleSecondsFor(userId: number): number
	local last = lastInputAt[userId]
	if last == nil then
		return 0
	end
	return math.max(clock() - last, 0)
end

-- One watcher pass. Split from the loop so a spec can drive it.
function SessionService:sweep()
	for _, player in Players:GetPlayers() do
		local userId = player.UserId
		local idle = self:idleSecondsFor(userId)
		local status = SessionService.statusFor(idle)
		if status == "kick" then
			player:Kick(
				"Idle for "
					.. math.floor(GameConfig.IDLE_KICK_SECONDS / 3600)
					.. " hours. Your Mixer keeps running offline - rejoin any time."
			)
		elseif status == "warn" and warned[userId] == nil then
			warned[userId] = true
			local remote = RemoteDefinitions.getRemote("SessionNotice")
			if remote ~= nil and remote:IsA("RemoteEvent") then
				remote:FireClient(player, "IdleWarning", {
					secondsUntilKick = math.max(GameConfig.IDLE_KICK_SECONDS - idle, 0),
				})
			end
		end
	end
end

function SessionService:Init(registryDeps: { [string]: any })
	deps = registryDeps
end

function SessionService:Start(_registryDeps: { [string]: any })
	RateLimiter.configure(REMOTE_NAME, PING_LIMITS)

	local remote = RemoteDefinitions.getRemote(REMOTE_NAME)
	if remote ~= nil and remote:IsA("RemoteEvent") then
		table.insert(
			connections,
			remote.OnServerEvent:Connect(function(player: Player)
				-- Rate limit first. Payload is EMPTY by contract; args ignored.
				local allowed = RateLimiter.allow(REMOTE_NAME, player.UserId)
				if allowed then
					SessionService:noteInput(player.UserId)
				end
			end)
		)
	else
		warn(`[SessionService] remote "{REMOTE_NAME}" is missing; idle tracking is input-blind`)
	end

	table.insert(
		connections,
		Players.PlayerAdded:Connect(function(player)
			SessionService:noteInput(player.UserId)
		end)
	)
	table.insert(
		connections,
		Players.PlayerRemoving:Connect(function(player)
			lastInputAt[player.UserId] = nil
			warned[player.UserId] = nil
			RateLimiter.release(player.UserId)
		end)
	)
	-- Players already present when this service starts read as active-now,
	-- which is honest: the watcher could not see them any earlier.
	for _, player in Players:GetPlayers() do
		SessionService:noteInput(player.UserId)
	end

	watching = true
	task.spawn(function()
		while watching do
			task.wait(WATCH_INTERVAL)
			local ok, err = pcall(function()
				SessionService:sweep()
			end)
			if not ok then
				warn(`[SessionService] sweep failed: {err}`)
			end
		end
	end)

	print(
		`[SessionService] idle watcher armed (decay {GameConfig.IDLE_DECAY_AFTER_SECONDS}s, kick {GameConfig.IDLE_KICK_SECONDS}s)`
	)
end

function SessionService:Stop()
	watching = false
	for _, c in connections do
		c:Disconnect()
	end
	connections = {}
end

-- For the specs, and for nothing else.
function SessionService:_reset()
	lastInputAt = {}
	warned = {}
	SessionService.resetClock()
end

return SessionService
