# Proposal

## Why

Formularium only works for First Aid. The list, search and Source field are shared by all professions, so adding one now mostly means adding its data. Cooking has many recipes that are easy to miss, sold by vendors all over the world. Fishing has only three, so it fits in the same change.

## What Changes

- Add **Cooking**: 133 recipes in the game files, of which 11 look doubtful and need the user's decision. Danpiel's data has 186 sources, covering 101 recipes.
- Add **Fishing**: 3 recipes, all in the Camping group: Fish Bowl, Fishing Rack and Fishing Hut. Danpiel's data has no Fishing, so their sources come from the user.
- Mark recipes in the game's "SEASON OF DISCOVERY" group as doubtful, so they are never added without a decision. Cooking has 7. Dense Runecloth Bandage, which the user excluded, is the same kind of leftover.
- Make reviewing a long import practical: one table grouped by faction, confirmed as a whole or with exceptions.
- Put recipes with incomplete or doubtful data into the addon anyway, and list what is missing in `data/INCOMPLETE.md`, to be solved later (the user's decision while applying).
- Let the cross-check run for a profession the main dataset does not have.
- Release as version `0.3.0`.

Not in this change:

- What fish can be caught where. That is a different feature from recipes.
- Other professions, and the "Show on map" button.
- Drop chances.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `recipe-sources`: a list of everything incomplete is kept with the data.
- `recipe-data`: leftovers from Season of Discovery count as doubtful.
- `source-import`: suggested factions can be confirmed together, and the cross-check works without the main dataset.
- `unlearned-recipes`: Cooking and Fishing are supported, each with its own data.

## Impact

- **Rule changed for once:** `CLAUDE.md` says each profession is its own change. The user asked for these two together. Their data stays in separate files, and each can be left out if its test fails.
- **Data:** new files in `data/recipes/`, `data/sources/` and `Formularium/Data/`, and two lines in `data/professions.tsv`.
- **Tools:** small changes to the recipe build and the import script, with tests.
- **Addon code, APIs, secret values, combat:** no change planned. Whether Fishing's window has a recipe list at all is not known yet, and is the first task.
- **CPU:** nothing new runs. Opening Cooking looks up about 4 times as many recipes as First Aid.
- **Memory:** about 4 to 6 times as much data as First Aid, loaded only while the Cooking window is open, and freed when it closes. The compiled files add a little memory after login. Both are measured in game against 0.2.1.
- **Testing in game:** both windows, search with a long list, switching between professions, and memory.
