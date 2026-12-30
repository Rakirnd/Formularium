# Proposal

## Why

Forever's professions window only lists recipes the character knows. Players cannot see what they are missing, or where to get it, without leaving the game. Formularium now has the First Aid data to answer both.

## What Changes

- Add an **Unlearned** section at the bottom of the recipe list, holding every recipe in our data that the character has not learned, grouped by category.
- Clicking one opens it in the game's own recipe view, with materials owned and needed, and no crafting button.
- Add a **Source** field to that view, for the player's faction. Recipes without a recorded source say "Unknown".
- The game's search box also finds unlearned recipes, in every way it supports: name, material and item level.
- Everything added looks like part of the game, and changes as little of the window as possible.
- Works for professions we have data for, which is First Aid for now. Other professions look as they do today.
- Release as version `0.2.0`.

Not in this change:

- The "Show on map" button.
- The Source field on recipes already learned.
- The minimized professions window.

## Capabilities

### New Capabilities

- `unlearned-recipes`: listing, opening and searching recipes the character has not learned, in the professions window.
- `source-field`: showing where an unlearned recipe can be obtained.

### Modified Capabilities

None.

## Impact

- **Code:** new files in `Formularium/` for the list, the Source field and texts. `Core.lua` keeps the slash command. No change to the data files or scripts.
- **Game UI:** adds rows to Blizzard's recipe list, and a text field to its recipe view. Nothing of Blizzard's is replaced.
- **APIs:** `C_TradeSkillUI` read functions, `UnitFactionGroup`, item names. No returned value used here is documented as secret.
- **Combat:** no protected frames are created or changed. Crafting itself stays Blizzard's.
- **CPU and memory:** nothing runs until the professions window opens. Data for one profession is loaded while the window is open, and freed when it closes.
- **Overlap:** the What's Training? addon has its own page in the same window. Both must work side by side.
