--!strict
-- RateLimiter - per-user token bucket for every player-fired remote (and for
-- Touched-pad entry points, which are remotes in spirit).
--
-- Ported as-is from Magic Mailroom (vault: "Reusable code from Magic
-- Mailroom"). A token bucket, not a min-interval: a player who taps four
-- times fast is playing, not attacking - the bucket absorbs a burst up to
-- `capacity` and then enforces the sustained `refillPerSecond` rate.
--
-- KEYED BY (remoteName, userId): per-remote so a flood on one endpoint cannot
-- starve another; per-user so one player cannot throttle everyone else.
--
-- PURITY: the only impure thing is the clock, injectable via setClock, so the
-- specs advance time deterministically instead of sleeping.

export type Bucket = {
	tokens: number,
	capacity: number,
	refillPerSecond: number,
	updatedAt: number,
}

export type LimitConfig = {
	capacity: number,
	refillPerSecond: number,
}

local RateLimiter = {}

-- Used when a remote is gated before anyone configured it. Deliberately
-- conservative but not punishing: 5 queued actions, 4 per second sustained.
local DEFAULT_CONFIG: LimitConfig = {
	capacity = 5,
	refillPerSecond = 4,
}

RateLimiter.DEFAULT_CONFIG = DEFAULT_CONFIG
RateLimiter.REJECTED = "RATE_LIMITED"

local configs: { [string]: LimitConfig } = {}

-- key -> Bucket, where key is `remoteName .. "|" .. userId`. Flat rather than
-- nested so releasing a player is a single scan.
local buckets: { [string]: Bucket } = {}

local clock: () -> number = os.clock

-- Test seam. Production never calls this.
function RateLimiter.setClock(fn: () -> number)
	clock = fn
end

function RateLimiter.resetClock()
	clock = os.clock
end

-- Registers the budget for a remote. Call once at boot from the service that
-- owns the remote, so the numbers live next to the handler they protect.
-- NOTE the snapshot semantics: a bucket created before configure() keeps the
-- defaults for the session (vault note under "Also relevant").
function RateLimiter.configure(remoteName: string, config: LimitConfig)
	if config.capacity <= 0 then
		error(`RateLimiter.configure: capacity for "{remoteName}" must be > 0`, 2)
	end
	if config.refillPerSecond <= 0 then
		error(`RateLimiter.configure: refillPerSecond for "{remoteName}" must be > 0`, 2)
	end
	configs[remoteName] = { capacity = config.capacity, refillPerSecond = config.refillPerSecond }
end

function RateLimiter.getConfig(remoteName: string): LimitConfig
	return configs[remoteName] or DEFAULT_CONFIG
end

local function keyFor(remoteName: string, userId: number): string
	return `{remoteName}|{userId}`
end

-- Lazily creates the bucket FULL, so a player's first action is never
-- rejected; a cold-empty bucket reads as a broken game, not a limit.
local function bucketFor(remoteName: string, userId: number): Bucket
	local key = keyFor(remoteName, userId)
	local bucket = buckets[key]
	if bucket == nil then
		local config = RateLimiter.getConfig(remoteName)
		bucket = {
			tokens = config.capacity,
			capacity = config.capacity,
			refillPerSecond = config.refillPerSecond,
			updatedAt = clock(),
		}
		buckets[key] = bucket
	end
	return bucket
end

-- Consumes one token. Returns (true, nil) if the caller may proceed, or
-- (false, "RATE_LIMITED") if it must be dropped.
--
-- CALL THIS FIRST, before any lookup or validation: a rejected request must
-- cost the server as close to nothing as possible.
function RateLimiter.allow(remoteName: string, userId: number): (boolean, string?)
	local bucket = bucketFor(remoteName, userId)
	local now = clock()

	local elapsed = now - bucket.updatedAt
	if elapsed > 0 then
		bucket.tokens = math.min(bucket.capacity, bucket.tokens + elapsed * bucket.refillPerSecond)
		bucket.updatedAt = now
	end

	if bucket.tokens < 1 then
		return false, RateLimiter.REJECTED
	end

	bucket.tokens -= 1
	return true, nil
end

-- Observability: how many whole actions this user may take right now.
function RateLimiter.available(remoteName: string, userId: number): number
	local bucket = bucketFor(remoteName, userId)
	local now = clock()
	local elapsed = now - bucket.updatedAt
	if elapsed > 0 then
		bucket.tokens = math.min(bucket.capacity, bucket.tokens + elapsed * bucket.refillPerSecond)
		bucket.updatedAt = now
	end
	return math.floor(bucket.tokens)
end

-- Drops every bucket belonging to a user. MUST be called on PlayerRemoving:
-- without it, `buckets` grows per (remote, player) for the server's life.
function RateLimiter.release(userId: number)
	local suffix = `|{userId}`
	for key in buckets do
		if string.sub(key, -#suffix) == suffix then
			buckets[key] = nil
		end
	end
end

-- Full reset. For specs, and for nothing else.
function RateLimiter.reset()
	buckets = {}
	configs = {}
end

function RateLimiter.bucketCount(): number
	local n = 0
	for _ in buckets do
		n += 1
	end
	return n
end

return RateLimiter
