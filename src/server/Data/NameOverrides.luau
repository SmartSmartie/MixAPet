--!strict
-- Portmanteau override list, keyed "SpeciesA|SpeciesB" (ordered - Cat+Shark
-- and Shark+Cat are different species by design; same-species pairs never
-- reach the namer because they re-roll mutations instead of making a
-- species). SERVER-ONLY: hybrid names are discovery content; the client
-- learns them from reveals and toasts.
--
-- The default rule (HybridRecipe) is prefix(A) .. suffix(B); every entry
-- here replaces a result that read badly. Grow this list as ugly names
-- surface in playtests - one line per fix.

local NameOverrides: { [string]: string } = {
	-- The thumbnail hybrid; the design doc names it explicitly.
	["Cat|Shark"] = "Shargon",
	-- "Catfrog" is flat next to the design doc's own Frog|Cat = "Frocat".
	["Cat|Frog"] = "Catfro",
	-- Double-sh / double-consonant stutters from composition:
	["Mushroom|Shark"] = "Mushark",
	["Ghost|Shark"] = "Ghoshark",
	["Ghost|Mushroom"] = "Ghoshroom",
}

return NameOverrides
