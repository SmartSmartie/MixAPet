--!strict
-- The 8 base species (design doc s6). Client-visible on purpose: names,
-- tiers, palettes and syllables all render in UI. Egg WEIGHTS do not live
-- here - those are server-only (src/server/Data/EggOdds.luau).
--
-- Palette: primary paints the body, secondary the belly/face/accents. A
-- hybrid takes parent B's palette (ADR: deterministic hybrids).
-- Syllables: hybrid display name = prefix(A) .. suffix(B), overridden by
-- the server-side NameOverrides table for pairs that read badly.

export type SpeciesDef = {
	id: string,
	displayName: string,
	tier: string,
	palette: { primary: Color3, secondary: Color3 },
	accessoryId: string, -- the signature accessory a hybrid inherits
	prefix: string,
	suffix: string,
}

local Species: { [string]: SpeciesDef } = {
	Cat = {
		id = "Cat",
		displayName = "Cat",
		tier = "Common",
		palette = { primary = Color3.fromRGB(235, 168, 78), secondary = Color3.fromRGB(250, 236, 210) },
		accessoryId = "CatEars",
		prefix = "Cat",
		suffix = "cat",
	},
	Frog = {
		id = "Frog",
		displayName = "Frog",
		tier = "Common",
		palette = { primary = Color3.fromRGB(96, 190, 92), secondary = Color3.fromRGB(214, 240, 180) },
		accessoryId = "FrogEyes",
		prefix = "Fro",
		suffix = "frog",
	},
	Bee = {
		id = "Bee",
		displayName = "Bee",
		tier = "Uncommon",
		palette = { primary = Color3.fromRGB(245, 200, 66), secondary = Color3.fromRGB(52, 46, 36) },
		accessoryId = "BeeWings",
		prefix = "Bee",
		suffix = "bee",
	},
	Mushroom = {
		id = "Mushroom",
		displayName = "Mushroom",
		tier = "Rare",
		palette = { primary = Color3.fromRGB(214, 84, 74), secondary = Color3.fromRGB(244, 232, 220) },
		accessoryId = "MushroomCap",
		prefix = "Mush",
		suffix = "shroom",
	},
	Robot = {
		id = "Robot",
		displayName = "Robot",
		tier = "Rare",
		palette = { primary = Color3.fromRGB(150, 160, 174), secondary = Color3.fromRGB(80, 200, 240) },
		accessoryId = "RobotAntenna",
		prefix = "Robo",
		suffix = "bot",
	},
	Ghost = {
		id = "Ghost",
		displayName = "Ghost",
		tier = "Epic",
		palette = { primary = Color3.fromRGB(226, 230, 245), secondary = Color3.fromRGB(120, 130, 200) },
		accessoryId = "GhostWisps",
		prefix = "Ghost",
		suffix = "geist",
	},
	Shark = {
		id = "Shark",
		displayName = "Shark",
		tier = "Epic",
		palette = { primary = Color3.fromRGB(92, 128, 162), secondary = Color3.fromRGB(228, 238, 244) },
		accessoryId = "SharkFin",
		prefix = "Shar",
		suffix = "shark",
	},
	Dragon = {
		id = "Dragon",
		displayName = "Dragon",
		tier = "Legendary",
		palette = { primary = Color3.fromRGB(190, 60, 68), secondary = Color3.fromRGB(245, 205, 96) },
		accessoryId = "DragonHorns",
		prefix = "Dra",
		suffix = "gon",
	},
}

return Species
