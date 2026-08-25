One ModuleScript per service. Shape:

```lua
local X = {}
function X:Init(deps) end   -- build state, resolve peers from deps; no side effects
function X:Start(deps) end  -- connect remotes (rate limit first), begin loops
return X
```
Register in `../Registry.luau` START_ORDER. Never require another service at module top level.
