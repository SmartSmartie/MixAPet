--!strict
-- Placeholder first service so the registry has something to boot and the
-- smoke spec has something to assert. Replace with real services as they land;
-- keep the Init/Start shape.

local BootService = {}

local deps: { [string]: any } = {}
local ready = false

function BootService:Init(services: { [string]: any })
	deps = services
end

function BootService:Start(_services: { [string]: any })
	ready = true
end

function BootService.isReady(): boolean
	return ready
end

function BootService.dependencyCount(): number
	local n = 0
	for _ in deps do
		n += 1
	end
	return n
end

return BootService
