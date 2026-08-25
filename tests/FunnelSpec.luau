--!strict
-- AnalyticsService funnel + SessionService thresholds, on injected clocks.
-- Synthetic user ids only; no live player is ever touched (AGENTS.md).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local SYNTH_USER = 990402

return function(H)
	local Game = ServerScriptService:WaitForChild("Game") :: Instance
	local Services = Game:WaitForChild("Services") :: Instance
	local AnalyticsService = require(Services:WaitForChild("AnalyticsService"))
	local SessionService = require(Services:WaitForChild("SessionService"))
	local GameConfig = require((ReplicatedStorage:WaitForChild("Shared") :: Instance).Config.GameConfig)

	H.describe("AnalyticsService funnel", function()
		local now = 100
		AnalyticsService.setClock(function()
			return now
		end)
		AnalyticsService:funnelStart(SYNTH_USER, "spec")

		H.it("marks a beat with its time since join", function()
			now = 110
			local at = AnalyticsService:funnelMark(SYNTH_USER, "claim")
			H.equal(at, 10)
		end)

		H.it("marks are first-only", function()
			now = 120
			H.isNil(AnalyticsService:funnelMark(SYNTH_USER, "claim"), "second mark must be nil")
			local funnel = AnalyticsService:getFunnel(SYNTH_USER)
			H.equal((funnel :: any).beats.claim, 10, "original time survives")
		end)

		H.it("records a stall when a gap exceeds the threshold", function()
			-- claim landed at t=110; the duplicate mark at t=120 must NOT
			-- have moved lastBeatAt, so the stall reads 30 s, not 20.
			now = 140
			AnalyticsService:funnelMark(SYNTH_USER, "grab_egg")
			local funnel = AnalyticsService:getFunnel(SYNTH_USER)
			H.equal((funnel :: any).stalls.claim, 30)
		end)

		H.it("does not complete on first_mix alone", function()
			now = 150
			AnalyticsService:funnelMark(SYNTH_USER, "hatch")
			now = 160
			AnalyticsService:funnelMark(SYNTH_USER, "first_mix")
			H.check(not (AnalyticsService:getFunnel(SYNTH_USER) :: any).complete, "must wait for discovery")
		end)

		H.it("completes only when every terminal beat has landed", function()
			now = 170
			AnalyticsService:funnelMark(SYNTH_USER, "discovery")
			H.check((AnalyticsService:getFunnel(SYNTH_USER) :: any).complete, "complete after the full set")
		end)

		H.it("beat times land within the design budgets on this run", function()
			local funnel = AnalyticsService:getFunnel(SYNTH_USER) :: any
			H.check(funnel.beats.hatch <= GameConfig.FUNNEL_HATCH_BUDGET_SECONDS, "hatch within 90s")
			H.check(funnel.beats.first_mix <= GameConfig.FUNNEL_FIRST_MIX_BUDGET_SECONDS, "first_mix within 180s")
		end)

		-- Remove ONLY the synthetic funnel. _reset() would wipe live players'
		-- funnels too - the suite runs inside the real server (vault: "An
		-- auto-running test suite mutates live player state").
		AnalyticsService:funnelEnd(SYNTH_USER)
		AnalyticsService.resetClock()
	end)

	H.describe("SessionService.statusFor", function()
		H.it("fresh input reads as active", function()
			H.equal(SessionService.statusFor(0), "active")
		end)
		H.it("decays after the idle threshold", function()
			H.equal(SessionService.statusFor(GameConfig.IDLE_DECAY_AFTER_SECONDS + 1), "decaying")
		end)
		H.it("warns inside the pre-kick window", function()
			H.equal(
				SessionService.statusFor(GameConfig.IDLE_KICK_SECONDS - GameConfig.IDLE_KICK_WARNING_SECONDS),
				"warn"
			)
		end)
		H.it("kicks at the kick threshold", function()
			H.equal(SessionService.statusFor(GameConfig.IDLE_KICK_SECONDS), "kick")
		end)
	end)
end
