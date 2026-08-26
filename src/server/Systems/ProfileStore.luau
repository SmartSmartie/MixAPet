--!strict
-- ProfileStore - the datastore transaction layer, written NEW (the old
-- PlayerDataService is not ported; its seven data-loss bugs are listed in
-- the vault). Everything goes through UpdateAsync so load-claim and save
-- are atomic read-modify-writes; there is no SetAsync anywhere.
--
-- SESSION LOCK: the profile carries `_lock = { sessionId, at }`. Loading
-- claims the lock atomically; a live foreign lock aborts the load ("locked"
-- result - the caller retries briefly, then kicks). A lock older than
-- LOCK_TTL_SECONDS is treated as a crashed server's leftovers and taken
-- over. Saves refuse to write over a foreign lock ("stolen").
--
-- TRI-STATE LOAD: "loaded" | "locked" | "error". There is NO fallback-to-
-- fresh path on error: returning a fresh profile on a flaky GetAsync and
-- then saving it was the old project's overwrite-the-real-save bug.
--
-- SEAMS: store, clock and wait are injectable so the spec drives every
-- branch without DataStoreService or sleeping.

local ProfileSchema = require(script.Parent.Parent.Data.ProfileSchema)

export type StoreLike = {
	UpdateAsync: (self: StoreLike, key: string, transform: (any) -> any?) -> any,
}

local LOCK_TTL_SECONDS = 600 -- autosave refreshes the lock every 300 s
local RETRY_COUNT = 3
local RETRY_DELAY = 2

local ProfileStore = {}

ProfileStore.LOCK_TTL_SECONDS = LOCK_TTL_SECONDS

local store: StoreLike? = nil
local clock: () -> number = os.time
local waitFn: (number) -> () = function(seconds)
	task.wait(seconds)
end

function ProfileStore.setStore(s: StoreLike?)
	store = s
end

-- For the spec's snapshot-and-restore (the suite runs inside the live
-- server; it must put the real store back when it is done).
function ProfileStore.getStore(): StoreLike?
	return store
end

function ProfileStore.setClock(fn: () -> number)
	clock = fn
end

function ProfileStore.setWait(fn: (number) -> ())
	waitFn = fn
end

function ProfileStore.resetSeams()
	clock = os.time
	waitFn = function(seconds)
		task.wait(seconds)
	end
end

-- Pure lock decision, exposed for the spec.
function ProfileStore.lockIsLive(lock: any, sessionId: string, now: number): boolean
	if typeof(lock) ~= "table" or lock.sessionId == nil then
		return false
	end
	if lock.sessionId == sessionId then
		return false -- our own lock never blocks us
	end
	return (now - (tonumber(lock.at) or 0)) < LOCK_TTL_SECONDS
end

local function withRetries(fn: () -> any): (boolean, any)
	local lastErr: any = nil
	for attempt = 1, RETRY_COUNT do
		local ok, result = pcall(fn)
		if ok then
			return true, result
		end
		lastErr = result
		if attempt < RETRY_COUNT then
			waitFn(RETRY_DELAY * attempt) -- linear backoff: 2 s, 4 s
		end
	end
	return false, lastErr
end

export type LoadResult = "loaded" | "locked" | "error"

-- Atomically loads (or creates) the profile AND claims the session lock.
-- Migration + repair run inside the transform so what comes back is always
-- current-shape. Returns (state, profile?, err?).
function ProfileStore.load(key: string, sessionId: string): (LoadResult, ProfileSchema.Profile?, string?)
	if store == nil then
		return "error", nil, "NO_STORE"
	end
	local blocked = false
	local migrationErr: string? = nil

	local ok, result = withRetries(function()
		blocked = false
		migrationErr = nil
		return (store :: StoreLike):UpdateAsync(key, function(saved)
			local now = clock()
			if saved == nil then
				local fresh = ProfileSchema.freshProfile(now) :: any
				fresh._lock = { sessionId = sessionId, at = now }
				return fresh
			end
			if ProfileStore.lockIsLive(saved._lock, sessionId, now) then
				blocked = true
				return nil -- abort the write; someone else owns this profile
			end
			local migrated, err = ProfileSchema.migrate(saved)
			if migrated == nil then
				migrationErr = err
				return nil -- abort; NEVER overwrite a profile we cannot read
			end
			ProfileSchema.repair(migrated, now);
			(migrated :: any)._lock = { sessionId = sessionId, at = now }
			return migrated
		end)
	end)

	if not ok then
		return "error", nil, tostring(result)
	end
	if blocked then
		return "locked", nil, nil
	end
	if migrationErr ~= nil then
		return "error", nil, migrationErr
	end
	if typeof(result) ~= "table" then
		-- An aborted UpdateAsync yields the stored value unchanged (or nil);
		-- treat anything unusable as an error, not as a fresh start.
		return "error", nil, "UNUSABLE_RESULT"
	end
	return "loaded", result :: ProfileSchema.Profile, nil
end

export type SaveResult = "saved" | "stolen" | "error"

-- Atomically writes the profile, verifying WE still own the lock. `release`
-- clears the lock (final save on leave / shutdown); otherwise the lock is
-- refreshed, which is what keeps a long session alive past LOCK_TTL.
function ProfileStore.save(
	key: string,
	sessionId: string,
	profile: ProfileSchema.Profile,
	release: boolean
): (SaveResult, string?)
	if store == nil then
		return "error", "NO_STORE"
	end
	local stolen = false

	local ok, err = withRetries(function()
		stolen = false
		return (store :: StoreLike):UpdateAsync(key, function(saved)
			local now = clock()
			if saved ~= nil and ProfileStore.lockIsLive((saved :: any)._lock, sessionId, now) then
				stolen = true
				return nil -- a newer session owns this profile; do not clobber it
			end
			profile.lastSeen = now
			local out = profile :: any
			out._lock = if release then nil else { sessionId = sessionId, at = now }
			return out
		end)
	end)

	if not ok then
		return "error", tostring(err)
	end
	if stolen then
		return "stolen", nil
	end
	return "saved", nil
end

return ProfileStore
