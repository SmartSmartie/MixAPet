--!strict
-- AnalyticsService - the FTUE funnel, instrumented server-side.
--
-- Ported from Magic Mailroom with the beats renamed for Mix a Pet:
--   join       the player entered the server
--   claim      spawn area / plot assigned            (WorldService)
--   grab_egg   first egg obtained from a pad         (EggService)
--   hatch      first egg hatched                     (EggService)  [budget 90 s]
--   first_mix  first mix accepted by the Mixer       (MixerService) [budget 180 s]
--   discovery  first HYBRID species recorded as new  (PetService)
--
-- Beats are marked by the OWNING services at their success sites - the same
-- server-authoritative moments that mutate state - so the funnel can never
-- disagree with the game. Marks are first-only and order-blind.
--
-- Completion waits for the SET of terminal beats {first_mix, discovery}, in
-- either order (vault: "Funnel completion must wait for every terminal
-- event" - the last project printed its gate report missing the one metric
-- the gate existed to measure).
--
-- Everything prints to Output for now: the consumer is a developer watching
-- a recorded playtest. Routing to a real backend changes no call sites.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)

local AnalyticsService = {}

-- Reporting order. Marking is order-blind; this is only how the report reads.
local BEAT_ORDER = { "join", "claim", "grab_egg", "hatch", "first_mix", "discovery" }

-- The funnel completes when EVERY beat in this set has landed.
local TERMINAL_BEATS = { "first_mix", "discovery" }

local BUDGET_SECONDS: { [string]: number } = {
	hatch = GameConfig.FUNNEL_HATCH_BUDGET_SECONDS,
	first_mix = GameConfig.FUNNEL_FIRST_MIX_BUDGET_SECONDS,
}

-- A pause longer than this between beats is a stall worth flagging.
local IDLE_AFTER_SECONDS = 5

-- Past this horizon the FTUE is over and idle stops meaning "stuck on the
-- tutorial"; without it every incomplete funnel warns forever.
local FUNNEL_HORIZON_SECONDS = 600

-- No PlotLayout yet (Week 2); gate results are still recorded against a
-- named layout, so the grey-box carries an explicit version string.
local LAYOUT_VERSION = "greybox-v1"

type Funnel = {
	name: string,
	startedAt: number,
	beats: { [string]: number }, -- beat -> seconds since join
	lastBeat: string,
	lastBeatAt: number,
	stalls: { [string]: number },
	-- afterBeat -> next gap length worth warning about; doubles per warn
	-- (5 s, 10 s, 20 s...) so a long stall is a handful of lines, not spam.
	warned: { [string]: number },
	complete: boolean,
}

-- Engaged vs connected time: gaps between inputs shorter than this window
-- count as engaged; longer gaps count as nothing.
local ENGAGED_WINDOW_SECONDS = 60

type Session = {
	joinedAt: number,
	engagedSeconds: number,
	lastInputAt: number?,
}

local funnels: { [number]: Funnel } = {}
local sessions: { [number]: Session } = {}
local connections: { RBXScriptConnection } = {}
local sweeping = false

local clock: () -> number = os.clock

function AnalyticsService.setClock(fn: (() -> number)?)
	clock = fn or os.clock
end

function AnalyticsService.resetClock()
	clock = os.clock
end

-- ============================================================================
-- The funnel
-- ============================================================================

function AnalyticsService:funnelStart(userId: number, name: string?)
	local now = clock()
	funnels[userId] = {
		name = name or tostring(userId),
		startedAt = now,
		beats = { join = 0 },
		lastBeat = "join",
		lastBeatAt = now,
		stalls = {},
		warned = {},
		complete = false,
	}
	print(`[Funnel] {name or userId} joined (layout {LAYOUT_VERSION})`)
end

-- Records one beat, first occurrence only. Returns seconds since join, or
-- nil when already marked (or the player has no funnel).
function AnalyticsService:funnelMark(userId: number, beat: string): number?
	local funnel = funnels[userId]
	if funnel == nil or funnel.beats[beat] ~= nil then
		return nil
	end

	local now = clock()
	local sinceJoin = now - funnel.startedAt
	local sinceLast = now - funnel.lastBeatAt
	funnel.beats[beat] = sinceJoin

	-- Finalise the stall behind us: only now is its true length known.
	if sinceLast > IDLE_AFTER_SECONDS then
		funnel.stalls[funnel.lastBeat] = sinceLast
	end

	local budget = BUDGET_SECONDS[beat]
	local budgetNote = if budget ~= nil then string.format(" (budget %ds)", budget) else ""
	print(
		string.format(
			"[Funnel] %s %s at +%.1fs (+%.1fs after %s)%s",
			funnel.name,
			beat,
			sinceJoin,
			sinceLast,
			funnel.lastBeat,
			budgetNote
		)
	)

	funnel.lastBeat = beat
	funnel.lastBeatAt = now

	local allTerminal = true
	for _, terminal in TERMINAL_BEATS do
		if funnel.beats[terminal] == nil then
			allTerminal = false
			break
		end
	end
	if allTerminal then
		funnel.complete = true
		print(self:funnelReport(userId))
	end
	return sinceJoin
end

-- Live stall detection: flags "stalled after grab_egg" WHILE the tester is
-- stalled, not in the post-mortem. Called every second by the sweep loop.
function AnalyticsService:sweepIdle()
	local now = clock()
	for _, funnel in funnels do
		if not funnel.complete and now - funnel.startedAt <= FUNNEL_HORIZON_SECONDS then
			local gap = now - funnel.lastBeatAt
			if gap >= IDLE_AFTER_SECONDS then
				funnel.stalls[funnel.lastBeat] = gap
				local nextAt = funnel.warned[funnel.lastBeat] or IDLE_AFTER_SECONDS
				if gap >= nextAt then
					while nextAt <= gap do
						nextAt *= 2
					end
					funnel.warned[funnel.lastBeat] = nextAt
					warn(string.format("[Funnel] %s idle %.0fs after '%s'", funnel.name, gap, funnel.lastBeat))
				end
			end
		end
	end
end

-- The whole run as one printable block.
function AnalyticsService:funnelReport(userId: number): string
	local funnel = funnels[userId]
	if funnel == nil then
		return "[Funnel] no funnel for " .. tostring(userId)
	end

	local lines = { string.format("[Funnel] ===== %s on layout %s =====", funnel.name, LAYOUT_VERSION) }
	for _, beat in BEAT_ORDER do
		local at = funnel.beats[beat]
		if at ~= nil then
			local budget = BUDGET_SECONDS[beat]
			local note = if budget ~= nil
				then string.format("  [budget %ds: %s]", budget, if at <= budget then "PASS" else "OVER")
				else ""
			table.insert(lines, string.format("[Funnel]   %-12s +%.1fs%s", beat, at, note))
		else
			table.insert(lines, string.format("[Funnel]   %-12s (never)", beat))
		end
	end
	for _, beat in BEAT_ORDER do
		local stall = funnel.stalls[beat]
		if stall ~= nil then
			table.insert(lines, string.format("[Funnel]   STALL: %.1fs idle after '%s'", stall, beat))
		end
	end
	return table.concat(lines, "\n")
end

-- Read access for the specs. Copies, so a spec cannot edit the record it is
-- asserting on.
function AnalyticsService:getFunnel(
	userId: number
): { beats: { [string]: number }, stalls: { [string]: number }, complete: boolean }?
	local funnel = funnels[userId]
	if funnel == nil then
		return nil
	end
	return { beats = table.clone(funnel.beats), stalls = table.clone(funnel.stalls), complete = funnel.complete }
end

-- ============================================================================
-- Engaged time
-- ============================================================================

function AnalyticsService:sessionStart(userId: number)
	local now = clock()
	sessions[userId] = {
		joinedAt = now,
		engagedSeconds = 0,
		lastInputAt = now,
	}
end

function AnalyticsService:noteInput(userId: number)
	local session = sessions[userId]
	if session == nil then
		return
	end
	local now = clock()
	local last = session.lastInputAt
	if last ~= nil then
		local gap = now - last
		if gap > 0 and gap <= ENGAGED_WINDOW_SECONDS then
			session.engagedSeconds += gap
		end
	end
	session.lastInputAt = now
end

function AnalyticsService:getSession(userId: number): { connectedSeconds: number, engagedSeconds: number }?
	local session = sessions[userId]
	if session == nil then
		return nil
	end
	return {
		connectedSeconds = clock() - session.joinedAt,
		engagedSeconds = session.engagedSeconds,
	}
end

function AnalyticsService:sessionEnd(userId: number)
	local session = sessions[userId]
	if session == nil then
		return
	end
	self:track("session_time", {
		userId = userId,
		connectedSeconds = math.floor(clock() - session.joinedAt),
		engagedSeconds = math.floor(session.engagedSeconds),
	})
	sessions[userId] = nil
end

function AnalyticsService:funnelEnd(userId: number)
	local funnel = funnels[userId]
	if funnel == nil then
		return
	end
	if not funnel.complete then
		-- The player left mid-funnel: that IS the result. Print what exists.
		print(self:funnelReport(userId))
	end
	funnels[userId] = nil
end

-- ============================================================================
-- Generic tracking (print-only until a real backend lands)
-- ============================================================================

function AnalyticsService:track(eventName: string, data: { [string]: any })
	-- Print, not warn: observations must not bury real warns in orange.
	local parts = {}
	for k, v in data do
		table.insert(parts, `{k}={tostring(v)}`)
	end
	print(`[Analytics] {eventName} {table.concat(parts, " ")}`)
end

-- ============================================================================
-- Lifecycle
-- ============================================================================

function AnalyticsService:Init(_deps: { [string]: any }) end

function AnalyticsService:Start(_deps: { [string]: any })
	table.insert(
		connections,
		Players.PlayerAdded:Connect(function(player)
			self:funnelStart(player.UserId, player.Name)
			self:sessionStart(player.UserId)
		end)
	)
	table.insert(
		connections,
		Players.PlayerRemoving:Connect(function(player)
			self:funnelEnd(player.UserId)
			self:sessionEnd(player.UserId)
		end)
	)
	-- A player already present when this service starts still gets a funnel;
	-- their join time is simply now, which is honest.
	for _, player in Players:GetPlayers() do
		if funnels[player.UserId] == nil then
			self:funnelStart(player.UserId, player.Name)
		end
		if sessions[player.UserId] == nil then
			self:sessionStart(player.UserId)
		end
	end

	sweeping = true
	task.spawn(function()
		while sweeping do
			task.wait(1)
			self:sweepIdle()
		end
	end)

	print("[AnalyticsService] FTUE funnel armed")
end

function AnalyticsService:Stop()
	sweeping = false
	for _, c in connections do
		c:Disconnect()
	end
	connections = {}
end

-- For the specs, and for nothing else.
function AnalyticsService:_reset()
	funnels = {}
	sessions = {}
end

return AnalyticsService
