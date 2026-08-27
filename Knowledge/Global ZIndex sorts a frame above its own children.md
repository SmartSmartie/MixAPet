---
date: 2026-08-25
type: synthesis
tags:
  - synthesis
  - roblox
  - gotcha
  - ui
status: active
related-projects: ["[[Mix a Pet]]"]
confidence: high
ai-first: true
---

# Global ZIndex sorts a frame above its own children

## For future agent

Roblox gotcha found 2026-08-25 in [[Mix a Pet]]. Under `ZIndexBehavior.Global`, every GuiObject in a ScreenGui sorts by ZIndex REGARDLESS OF HIERARCHY - so giving a popup frame `ZIndex = 10` while its child TextLabels stay at the default 1 renders the frame ON TOP of its own text: a "black box with no text", which is exactly how the bug was reported from play. Under `Sibling` mode, children always render above their parent and ZIndex only orders siblings.

- Rule: any code that assigns container ZIndex for layering (reveal card vs picker) must PIN `screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling` explicitly instead of trusting the default.
- The bug appears only when BOTH conditions meet (container ZIndex set + Global behavior), which is why the same UI rendered fine for a week before the layering change landed.
- Where fixed: `src/client/Controllers/GreyboxUI.luau`, commit `6d9b872`.
