--!strict
-- Flat table of tuning constants. Every number that a designer might turn
-- lives here with its reason. Systems read these; they never hardcode them.
-- Values come from Knowledge/Mix a Pet - Design Document v2 (vault) - keep
-- them in sync when the design changes.

local GameConfig = {
	-- Servers
	PLOT_COUNT = 8, -- 8 players per server; MaxPlayers must be <= this
	PLOT_SPACING = 60, -- studs between plot origins

	-- Plot
	PEDESTAL_PADS = 8, -- pads visible on every plot
	PEDESTALS_UNLOCKED_AT_START = 2,
	PEDESTAL_PRICES = { 50, 250, 1000, 5000, 25000, 100000 }, -- pads 3..8
	PET_BOX_SLOTS = 20,

	-- Offline / idle (Creator Rewards pays for engaged time, never AFK bodies)
	MAX_OFFLINE_HOURS = 8,
	OFFLINE_RATE_FRACTION = 0.5,
	IDLE_DECAY_AFTER_SECONDS = 900,
	IDLE_DECAY_WINDOW_SECONDS = 900,
	IDLE_KICK_SECONDS = 3 * 3600,
	IDLE_KICK_WARNING_SECONDS = 120, -- SessionNotice "IdleWarning" leads the kick by this much

	-- FTUE funnel budgets (Build Plan v1: first hatch < 90 s, first mix < 180 s)
	FUNNEL_HATCH_BUDGET_SECONDS = 90,
	FUNNEL_FIRST_MIX_BUDGET_SECONDS = 180,

	-- Mixer timers by parent tier (seconds)
	MIX_SECONDS_BY_TIER = {
		Common = 15,
		Uncommon = 60,
		Rare = 600,
		Epic = 1800,
		Legendary = 7200,
		Mythic = 28800,
	},

	-- Theft guardrails (ADR-2026-08-25 - Egg-only theft with kill switch)
	THEFT_ENABLED = true, -- the kill switch; flip to false, no deploy needed
	NEWBIE_SHIELD_SECONDS = 120,
	THEFT_LOCKOUT_LAST_SECONDS = 10, -- an egg cannot be taken this close to hatching
	MAX_STEALS_PER_VICTIM_PER_HOUR = 3,
	PLOT_SHIELD_SECONDS = 60,

	-- Save
	SAVE_VERSION = 1,
	AUTO_SAVE_INTERVAL = 300,
}

return GameConfig
