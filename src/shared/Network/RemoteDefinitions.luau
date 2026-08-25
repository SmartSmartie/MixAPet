--!strict
-- THE single source of truth for every remote in the game.
--
-- The server creates all remotes from this catalog at bootstrap; both sides
-- look them up by name via getRemote(). Gameplay code never creates remotes
-- ad hoc. Extending the network API = one entry here + the validation in the
-- owning Service (rate limit first, ids only over the wire, (ok, err) returns).
--
-- Pattern carried from Magic Mailroom (ADR-006); the catalog is new.

export type RemoteKind = "Event" | "Function"
export type RemoteDirection = "ClientToServer" | "ServerToClient"

export type RemoteDef = {
	name: string,
	kind: RemoteKind,
	direction: RemoteDirection,
	payload: string, -- human-readable contract; documentation, not runtime-checked
}

export type RemoteCatalog = { [string]: RemoteDef }

local FOLDER_NAME = "Remotes"

local REMOTE_DEFINITIONS: RemoteCatalog = {
	-- Client input heartbeat. EMPTY payload by contract; drives idle decay,
	-- the idle disconnect and the engaged-time ledger. Faking it buys the
	-- right to stay connected at the honest rate, never a coin.
	ActivityPing = {
		name = "ActivityPing",
		kind = "Event",
		direction = "ClientToServer",
		payload = "() - throttled input heartbeat; no arguments",
	},
	-- Session-level notices pushed at the OWNER (IdleWarning today).
	SessionNotice = {
		name = "SessionNotice",
		kind = "Event",
		direction = "ServerToClient",
		payload = '(event: "IdleWarning", payload: { secondsUntilKick: number })',
	},
	-- The Mixer's single client entry point. Ids only; same error for forged
	-- and foreign ids so ids cannot be enumerated.
	MixRequest = {
		name = "MixRequest",
		kind = "Function",
		direction = "ClientToServer",
		payload = "(petIdA: string, petIdB: string) -> (ok: boolean, err: string?)",
	},
	-- Whole-state pet list to the OWNER after every change (idempotent
	-- re-render on the client).
	PetSync = {
		name = "PetSync",
		kind = "Event",
		direction = "ServerToClient",
		payload = "(pets: { { id, displayName, tier, mutations, generation } })",
	},
	-- Hatch reveal card payload to the OWNER.
	HatchReveal = {
		name = "HatchReveal",
		kind = "Event",
		direction = "ServerToClient",
		payload = "({ displayName, tier, mutations: {string}, isNewSpecies: boolean })",
	},
	-- Server tells the owner to open the two-slot picker (MixerPod touch).
	OpenMixer = {
		name = "OpenMixer",
		kind = "Event",
		direction = "ServerToClient",
		payload = "() - client renders picker from its last PetSync state",
	},
	-- Server-wide toasts (discoveries, notices).
	Toast = {
		name = "Toast",
		kind = "Event",
		direction = "ServerToClient",
		payload = "(text: string)",
	},
}

local REMOTES: { [string]: RemoteEvent | RemoteFunction } = {}

local RemoteDefinitions = {}

RemoteDefinitions.FOLDER_NAME = FOLDER_NAME

-- Server bootstrap: create all remotes once under the given parent.
function RemoteDefinitions.createRemotes(parent: Instance): { [string]: RemoteEvent | RemoteFunction }
	for key, def in REMOTE_DEFINITIONS do
		local remote: RemoteEvent | RemoteFunction = if def.kind == "Event"
			then Instance.new("RemoteEvent")
			else Instance.new("RemoteFunction")
		remote.Name = def.name
		remote.Parent = parent
		REMOTES[key] = remote
	end
	return REMOTES
end

-- Both sides. Server: populated by createRemotes(). Client: waits for the
-- replicated folder (WaitForChild, not FindFirstChild - the old FindFirstChild
-- fallback produced a zeroed HUD on slow joins).
function RemoteDefinitions.getRemote(key: string): RemoteEvent | RemoteFunction
	local cached = REMOTES[key]
	if cached then
		return cached
	end
	local def = REMOTE_DEFINITIONS[key]
	if def == nil then
		error(`[RemoteDefinitions] unknown remote "{key}"`, 2)
	end
	local folder = game:GetService("ReplicatedStorage"):WaitForChild(FOLDER_NAME, 10)
	if folder == nil then
		error(`[RemoteDefinitions] remotes folder "{FOLDER_NAME}" did not replicate`, 2)
	end
	local instance = folder:WaitForChild(def.name, 10)
	if instance == nil or not (instance:IsA("RemoteEvent") or instance:IsA("RemoteFunction")) then
		error(`[RemoteDefinitions] remote "{def.name}" missing or wrong class`, 2)
	end
	local remote = instance :: RemoteEvent | RemoteFunction
	REMOTES[key] = remote
	return remote
end

-- Read-only catalog access (audits, tests).
function RemoteDefinitions.getDefinitions(): RemoteCatalog
	return REMOTE_DEFINITIONS
end

return RemoteDefinitions
