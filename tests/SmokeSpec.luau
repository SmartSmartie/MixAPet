--!strict
-- Proves the Rojo mapping and the registry boot. If this is red, nothing
-- else is worth running.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

return function(H)
	H.describe("Rojo mapping", function()
		H.it("Shared is under ReplicatedStorage with Config and Network", function()
			local shared = ReplicatedStorage:FindFirstChild("Shared")
			H.notNil(shared, "ReplicatedStorage.Shared")
			H.notNil((shared :: Instance):FindFirstChild("Config"), "Shared.Config")
			H.notNil((shared :: Instance):FindFirstChild("Network"), "Shared.Network")
		end)
		H.it("Game script is under ServerScriptService with Registry and Services", function()
			local game_ = ServerScriptService:FindFirstChild("Game")
			H.notNil(game_, "ServerScriptService.Game")
			H.notNil((game_ :: Instance):FindFirstChild("Registry"), "Game.Registry")
			H.notNil((game_ :: Instance):FindFirstChild("Services"), "Game.Services")
		end)
	end)

	H.describe("Registry boot", function()
		local Registry = require((ServerScriptService:WaitForChild("Game") :: Instance):WaitForChild("Registry"))
		H.it("started and resolves BootService", function()
			H.check(Registry.isStarted(), "Registry.isStarted()")
			local boot = Registry.get("BootService") :: any
			H.notNil(boot, "Registry.get('BootService')")
			H.check(boot.isReady(), "BootService.isReady()")
		end)
		H.it("passed the deps table into Init", function()
			local boot = Registry.expect("BootService") :: any
			H.equal(boot.dependencyCount(), #Registry.START_ORDER)
		end)
		H.it("expect() raises for an unknown service", function()
			H.raises(function()
				Registry.expect("NoSuchService")
			end)
		end)
	end)

	H.describe("Remotes", function()
		H.it("catalog remotes exist under ReplicatedStorage.Remotes", function()
			local RemoteDefinitions =
				require((ReplicatedStorage:WaitForChild("Shared") :: Instance).Network.RemoteDefinitions)
			local folder = ReplicatedStorage:FindFirstChild(RemoteDefinitions.FOLDER_NAME)
			H.notNil(folder, "Remotes folder")
			for _, def in RemoteDefinitions.getDefinitions() do
				H.notNil((folder :: Instance):FindFirstChild(def.name), def.name)
			end
		end)
	end)

	H.describe("RarityUtil", function()
		local RarityUtil = require((ReplicatedStorage:WaitForChild("Shared") :: Instance).Utilities.RarityUtil)
		H.it("oddsPercent sums to 100", function()
			local odds = RarityUtil.oddsPercent({
				{ id = "a", weight = 60 },
				{ id = "b", weight = 25 },
				{ id = "c", weight = 15 },
			})
			local sum = 0
			for _, v in odds do
				sum += v
			end
			H.check(math.abs(sum - 100) < 1e-9, `sum was {sum}`)
		end)
		H.it("pickFromArray with a pinned RNG is reproducible", function()
			local entries = { { id = "common", weight = 90 }, { id = "rare", weight = 10 } }
			local a = RarityUtil.pickFromArray(entries, Random.new(42))
			local b = RarityUtil.pickFromArray(entries, Random.new(42))
			H.equal(a, b)
		end)
		H.it("never returns nil for a non-empty table", function()
			for i = 1, 200 do
				H.notNil(
					RarityUtil.pickFromArray({ { id = "x", weight = 1 }, { id = "y", weight = 0 } }, Random.new(i))
				)
			end
		end)
	end)
end
