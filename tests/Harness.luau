--!strict
-- Harness - a tiny zero-dependency test runner.
--
-- Lives under tests/ (never under src/): anything in src/shared replicates to
-- every client. dev.project.json maps tests/ -> ServerScriptService.Tests;
-- default.project.json does not, so a `rojo build default.project.json`
-- never ships the suite.
--
-- HOW TO RUN: serve dev.project.json, set the attribute RunTests = true on
-- ServerScriptService in Studio, press Play, read Output. The gate exists
-- because an auto-running suite once inflated a real profile (see the vault:
-- "An auto-running test suite mutates live player state").
--
-- Carried from Magic Mailroom unchanged apart from this header.

local Harness = {}

type Failure = { suite: string, test: string, message: string }

local state = {
	suite = "",
	passed = 0,
	failed = 0,
	failures = {} :: { Failure },
}

function Harness.reset()
	state.suite = ""
	state.passed = 0
	state.failed = 0
	state.failures = {}
end

function Harness.describe(name: string, fn: () -> ())
	local previous = state.suite
	state.suite = name
	print(`\n-- {name}`)
	fn()
	state.suite = previous
end

function Harness.it(name: string, fn: () -> ())
	-- `fn` is declared as returning nothing, so pcall's result arity is 1 under
	-- strict typing. Cast so the (ok, err) destructure is well-typed; at runtime
	-- pcall yields (false, error) on failure regardless.
	local ok, err = pcall(fn :: any)
	if ok then
		state.passed += 1
		print(`   PASS  {name}`)
	else
		state.failed += 1
		local message = tostring(err)
		table.insert(state.failures, { suite = state.suite, test = name, message = message })
		print(`   FAIL  {name}`)
		print(`         {message}`)
	end
end

-- Assertion primitives. All raise, so `it` catches them.

function Harness.check(condition: boolean, message: string?)
	if not condition then
		error(message or "expected condition to be true", 2)
	end
end

function Harness.equal(actual: any, expected: any, message: string?)
	if actual ~= expected then
		local prefix = if message then `{message}: ` else ""
		error(`{prefix}expected {tostring(expected)}, got {tostring(actual)}`, 2)
	end
end

function Harness.notEqual(actual: any, unexpected: any, message: string?)
	if actual == unexpected then
		local prefix = if message then `{message}: ` else ""
		error(`{prefix}expected value to differ from {tostring(unexpected)}, but both were equal`, 2)
	end
end

function Harness.isNil(value: any, message: string?)
	if value ~= nil then
		error(`{message or "expected nil"}, got {tostring(value)}`, 2)
	end
end

function Harness.notNil(value: any, message: string?)
	if value == nil then
		error(message or "expected a value, got nil", 2)
	end
end

function Harness.raises(fn: () -> (), message: string?)
	local ok = pcall(fn)
	if ok then
		error(message or "expected the call to raise an error, but it succeeded", 2)
	end
end

-- Prints the aggregate summary. Returns true if everything passed.
function Harness.summary(): boolean
	print("\n" .. string.rep("=", 56))
	if state.failed == 0 then
		print(`ALL GREEN - {state.passed} passed, 0 failed`)
	else
		print(`{state.passed} passed, {state.failed} FAILED`)
		for _, f in state.failures do
			print(`  [{f.suite}] {f.test}`)
			print(`    {f.message}`)
		end
	end
	print(string.rep("=", 56))
	return state.failed == 0
end

function Harness.counts(): (number, number)
	return state.passed, state.failed
end

return Harness
