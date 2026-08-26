--!strict
-- ProfileSchema - THE single authority for the player profile shape.
--
-- The old project kept two authorities (SchemaMigration.freshProfile vs
-- PlayerDataService.newProfile) and they drifted; this file is the only
-- place the shape is written down (vault: "Reusable code from Magic
-- Mailroom", bug 7). Forward-only migrations: never edit a shipped
-- migration, add a new one. Additive `repair*` functions, never a
-- save-version bump that discards old saves.

local ProfileSchema = {}

ProfileSchema.CURRENT_VERSION = 1

export type PersistedPet = {
	id: string,
	speciesId: string,
	displayName: string,
	tier: string,
	bodySpeciesId: string,
	paletteSpeciesId: string,
	accessoryIds: { string },
	mutations: { string },
	generation: number,
	standSlot: number?, -- nil = Pet Box (earns nothing)
}

export type Profile = {
	schemaVersion: number,
	createdAt: number,
	lastSeen: number,
	coins: number,
	hatchCount: number, -- drives the starter sequence; persists so a rejoin never re-runs it
	pedestalsUnlocked: number,
	pets: { PersistedPet },
	-- speciesId -> { firstAt: unix }. The Index. NEVER reset (the knowledge
	-- layer lesson from Magic Mailroom ADR-010 carries over to Rebirth).
	discovered: { [string]: { firstAt: number } },
	-- Reserved for the monetization week - a few bytes now saves a
	-- migration later. Do not remove because they look unused.
	ownedPasses: { [string]: boolean },
	totalRobuxSpent: number,
}

function ProfileSchema.freshProfile(now: number): Profile
	return {
		schemaVersion = ProfileSchema.CURRENT_VERSION,
		createdAt = now,
		lastSeen = now,
		coins = 0,
		hatchCount = 0,
		pedestalsUnlocked = 2,
		pets = {},
		discovered = {},
		ownedPasses = {},
		totalRobuxSpent = 0,
	}
end

-- fromVersion -> fn(profile). Runs oldest to newest; each hop bumps
-- schemaVersion by exactly one. None shipped yet.
local MIGRATIONS: { [number]: (any) -> () } = {}

-- Forward-only migrate. Returns (profile, nil) on success or (nil, err):
--   "FUTURE_VERSION" - saved by a NEWER server build. The caller must kick,
--   never overwrite: writing a fresh profile here is the old project's
--   every-player-wiped bug (vault bug 2).
--   "MIGRATION_MISSING" - a version gap with no registered migration.
function ProfileSchema.migrate(profile: any): (Profile?, string?)
	local version = tonumber(profile.schemaVersion) or 0
	if version > ProfileSchema.CURRENT_VERSION then
		return nil, "FUTURE_VERSION"
	end
	while version < ProfileSchema.CURRENT_VERSION do
		local step = MIGRATIONS[version]
		if step == nil then
			return nil, "MIGRATION_MISSING"
		end
		step(profile)
		version += 1
		profile.schemaVersion = version
	end
	return profile :: Profile, nil
end

-- Additive repair: fills anything missing with the fresh-profile value and
-- coerces obviously-corrupt scalars. Never deletes player data. Runs on
-- every load, so a field added mid-version heals existing saves without a
-- migration (the `repair*` idiom).
function ProfileSchema.repair(profile: Profile, now: number): Profile
	local fresh = ProfileSchema.freshProfile(now)
	for key, value in fresh :: any do
		if (profile :: any)[key] == nil then
			(profile :: any)[key] = value
		end
	end
	if typeof(profile.coins) ~= "number" or profile.coins ~= profile.coins or profile.coins < 0 then
		profile.coins = 0
	end
	profile.coins = math.floor(profile.coins)
	profile.hatchCount = math.max(math.floor(tonumber(profile.hatchCount) or 0), 0)
	profile.pedestalsUnlocked = math.clamp(math.floor(tonumber(profile.pedestalsUnlocked) or 2), 2, 8)
	if typeof(profile.pets) ~= "table" then
		profile.pets = {}
	end
	if typeof(profile.discovered) ~= "table" then
		profile.discovered = {}
	end
	return profile
end

-- Test seam: register a migration from a spec (and from nothing else).
function ProfileSchema._registerMigration(fromVersion: number, fn: (any) -> ())
	MIGRATIONS[fromVersion] = fn
end

function ProfileSchema._clearMigration(fromVersion: number)
	MIGRATIONS[fromVersion] = nil
end

return ProfileSchema
