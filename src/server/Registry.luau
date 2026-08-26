--!strict
-- Service registry. The ONLY place that knows the server's dependency graph
-- and boot order. Adding a service = create the module under Services/ + add
-- one entry to START_ORDER. Services never require each other at module
-- top-level; dependencies arrive at Init/Start via the deps table.
--
-- Carried from Magic Mailroom (ADR-004) with the START_ORDER rewritten.
-- runtimeServices is module-level ON PURPOSE: Registry.get reads it, and the
-- old defect was `start` populating a different table so get() returned nil
-- for every service, forever, with no error.

local Services = script.Parent.Services

-- Dependencies must appear before dependents. Grow this list as systems land:
--   PlayerData -> Economy -> Plot -> Egg -> Mixer -> Theft -> Analytics -> Session
local START_ORDER = {
	"BootService",
	"AnalyticsService", -- others mark funnel beats; must exist first
	"SessionService",
	"DataService", -- profiles load before anything reads them
	"WorldService", -- builds the grey-box areas PetService places pets in
	"PetService",
	"EconomyService",
	"EggService",
	"MixerService",
}

local Registry = {}

Registry.START_ORDER = START_ORDER

local runtimeServices: { [string]: any } = {}
local started = false

function Registry.start()
	if started then
		warn("[Registry] start() called twice; ignoring the second call")
		return
	end

	-- Phase 0: load. runtimeServices is populated BEFORE Init so a service's
	-- Init may resolve a peer.
	for _, name in START_ORDER do
		local module = Services:FindFirstChild(name)
		if module == nil then
			error(`[Registry] service module "{name}" not found under {Services:GetFullName()}`, 0)
		end
		runtimeServices[name] = require(module :: ModuleScript) :: any
	end

	-- Phase 1: Init - build state, resolve dependencies. No side effects.
	for _, name in START_ORDER do
		local service = runtimeServices[name]
		if service.Init then
			service:Init(runtimeServices)
		end
	end

	-- Phase 2: Start - connect remotes, begin loops.
	for _, name in START_ORDER do
		local service = runtimeServices[name]
		if service.Start then
			service:Start(runtimeServices)
		end
	end

	started = true
	print(`[Registry] booted {#START_ORDER} services`)
end

function Registry.get(name: string): any?
	return runtimeServices[name]
end

-- Like get, but fails loudly at the call site that cannot proceed without it.
function Registry.expect(name: string): any
	local service = runtimeServices[name]
	if service == nil then
		error(`[Registry] service "{name}" is not registered (did Registry.start() run?)`, 2)
	end
	return service
end

function Registry.isStarted(): boolean
	return started
end

-- Copy, so callers cannot unregister a service.
function Registry.getAll(): { [string]: any }
	return table.clone(runtimeServices)
end

return Registry
