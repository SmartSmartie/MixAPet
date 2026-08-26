--!strict
-- The data layer: schema migrations/repair and the ProfileStore lock
-- transactions, driven by a fake store + pinned clock. The suite runs
-- inside the live server, so the real store is snapshotted and restored.

local ServerScriptService = game:GetService("ServerScriptService")

-- Minimal DataStore stand-in: same UpdateAsync contract, error injection.
local function fakeStore()
	local data: { [string]: any } = {}
	local failNext = { n = 0 }
	return {
		_data = data,
		_failNext = failNext,
		UpdateAsync = function(_self, key: string, transform: (any) -> any?)
			if failNext.n > 0 then
				failNext.n -= 1
				error("fake datastore outage", 0)
			end
			local result = transform(data[key])
			if result ~= nil then
				data[key] = result
			end
			return if result ~= nil then result else data[key]
		end,
	}
end

return function(H)
	local Game = ServerScriptService:WaitForChild("Game") :: Instance
	local ProfileSchema = require((Game:WaitForChild("Data") :: Instance):WaitForChild("ProfileSchema"))
	local ProfileStore = require((Game:WaitForChild("Systems") :: Instance):WaitForChild("ProfileStore"))

	H.describe("ProfileSchema", function()
		H.it("fresh profiles carry the current version", function()
			H.equal(ProfileSchema.freshProfile(1000).schemaVersion, ProfileSchema.CURRENT_VERSION)
		end)

		H.it("a FUTURE version is refused, never overwritten", function()
			local profile, err = ProfileSchema.migrate({ schemaVersion = ProfileSchema.CURRENT_VERSION + 1 })
			H.isNil(profile, "no profile back")
			H.equal(err, "FUTURE_VERSION")
		end)

		H.it("a version gap with no migration is refused", function()
			local profile, err = ProfileSchema.migrate({ schemaVersion = 0 })
			H.isNil(profile, "no profile back")
			H.equal(err, "MIGRATION_MISSING")
		end)

		H.it("a registered migration runs and bumps the version", function()
			ProfileSchema._registerMigration(0, function(p)
				p.migratedMarker = true
			end)
			local profile = ProfileSchema.migrate({ schemaVersion = 0 })
			ProfileSchema._clearMigration(0)
			H.notNil(profile, "migrated profile")
			H.equal((profile :: any).schemaVersion, ProfileSchema.CURRENT_VERSION)
			H.check((profile :: any).migratedMarker == true, "migration body ran")
		end)

		H.it("repair fills missing fields additively and heals corrupt scalars", function()
			local sparse = { schemaVersion = 1, coins = -50, pedestalsUnlocked = 99 } :: any
			local repaired = ProfileSchema.repair(sparse, 2000)
			H.equal(repaired.coins, 0, "negative coins healed")
			H.equal(repaired.pedestalsUnlocked, 8, "pedestals clamped to 8")
			H.notNil(repaired.pets, "pets table filled")
			H.notNil(repaired.discovered, "discovered table filled")
			H.equal(repaired.hatchCount, 0, "hatchCount filled")
		end)
	end)

	H.describe("ProfileStore session lock", function()
		local realStore = ProfileStore.getStore()
		local store = fakeStore()
		local now = 10000
		ProfileStore.setStore(store :: any)
		ProfileStore.setClock(function()
			return now
		end)
		ProfileStore.setWait(function() end) -- retries must not sleep in a spec

		H.it("first load creates a fresh locked profile", function()
			local state, profile = ProfileStore.load("spec_key", "sessionA")
			H.equal(state, "loaded")
			H.equal((profile :: any).coins, 0)
			H.notNil(store._data.spec_key._lock, "lock claimed")
		end)

		H.it("a second session is refused while the lock is live", function()
			local state, profile = ProfileStore.load("spec_key", "sessionB")
			H.equal(state, "locked")
			H.isNil(profile, "no profile leaks with the lock")
		end)

		H.it("our own lock never blocks a reload", function()
			local state = ProfileStore.load("spec_key", "sessionA")
			H.equal(state, "loaded")
		end)

		H.it("an expired lock is taken over", function()
			now += ProfileStore.LOCK_TTL_SECONDS + 1
			local state = ProfileStore.load("spec_key", "sessionB")
			H.equal(state, "loaded")
			H.equal(store._data.spec_key._lock.sessionId, "sessionB")
		end)

		H.it("saving over a foreign live lock reports stolen and writes nothing", function()
			local profile = ProfileSchema.freshProfile(now)
			profile.coins = 999
			local state = ProfileStore.save("spec_key", "sessionA", profile, false)
			H.equal(state, "stolen")
			H.check(store._data.spec_key.coins ~= 999, "foreign save must not land")
		end)

		H.it("save-with-release clears the lock for the next session", function()
			local owned = store._data.spec_key
			local state = ProfileStore.save("spec_key", "sessionB", owned, true)
			H.equal(state, "saved")
			H.isNil(store._data.spec_key._lock, "lock released")
			local reloadState = ProfileStore.load("spec_key", "sessionC")
			H.equal(reloadState, "loaded")
		end)

		H.it("a store outage is an error, never a fresh profile", function()
			store._failNext.n = 99 -- outlast every retry
			local state, profile, err = ProfileStore.load("spec_key_2", "sessionA")
			store._failNext.n = 0
			H.equal(state, "error")
			H.isNil(profile, "no invented profile on outage")
			H.notNil(err, "error is reported")
			H.isNil(store._data.spec_key_2, "nothing written during the outage")
		end)

		-- Restore the live server's store and seams (the suite runs inside
		-- the real game; leaving a fake store attached would eat real saves).
		ProfileStore.setStore(realStore)
		ProfileStore.resetSeams()
	end)
end
