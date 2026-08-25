--!strict
-- RateLimiter: bucket semantics under an injected clock. No sleeping.

local ServerScriptService = game:GetService("ServerScriptService")

local SYNTH_USER = 990401 -- synthetic id; never a live player (AGENTS.md)

return function(H)
	local Game = ServerScriptService:WaitForChild("Game") :: Instance
	local RateLimiter = require((Game:WaitForChild("Systems") :: Instance):WaitForChild("RateLimiter"))

	H.describe("RateLimiter", function()
		local now = 0
		RateLimiter.reset()
		RateLimiter.setClock(function()
			return now
		end)
		RateLimiter.configure("SpecRemote", { capacity = 2, refillPerSecond = 1 })

		H.it("first action is never rejected (bucket starts full)", function()
			local ok = RateLimiter.allow("SpecRemote", SYNTH_USER)
			H.check(ok, "first allow")
		end)

		H.it("absorbs a burst up to capacity, then rejects", function()
			local ok2 = RateLimiter.allow("SpecRemote", SYNTH_USER)
			H.check(ok2, "second allow within capacity")
			local ok3, err = RateLimiter.allow("SpecRemote", SYNTH_USER)
			H.check(not ok3, "third allow must be rejected")
			H.equal(err, RateLimiter.REJECTED)
		end)

		H.it("refills at the sustained rate", function()
			now += 1 -- one second -> one token
			H.check(RateLimiter.allow("SpecRemote", SYNTH_USER), "allow after refill")
			H.check(not RateLimiter.allow("SpecRemote", SYNTH_USER), "bucket drained again")
		end)

		H.it("never refills past capacity", function()
			now += 999
			H.equal(RateLimiter.available("SpecRemote", SYNTH_USER), 2)
		end)

		H.it("release drops every bucket for the user", function()
			H.check(RateLimiter.bucketCount() > 0, "bucket exists before release")
			RateLimiter.release(SYNTH_USER)
			H.equal(RateLimiter.bucketCount(), 0)
		end)

		H.it("an unconfigured remote uses the defaults", function()
			local config = RateLimiter.getConfig("NeverConfigured")
			H.equal(config.capacity, RateLimiter.DEFAULT_CONFIG.capacity)
		end)

		H.it("configure rejects a non-positive budget", function()
			H.raises(function()
				RateLimiter.configure("Bad", { capacity = 0, refillPerSecond = 1 })
			end)
		end)

		RateLimiter.reset()
		RateLimiter.resetClock()
	end)
end
