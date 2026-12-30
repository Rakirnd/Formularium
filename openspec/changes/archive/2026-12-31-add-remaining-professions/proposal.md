# Proposal

## Why

The user asked for the data of all other professions, before testing Cooking and Fishing in game. The list, search and Source field are shared, so this is almost only data.

## What Changes

- Add nine professions: Alchemy, Blacksmithing, Enchanting, Engineering, Herbalism, Leatherworking, Mining, Skinning and Tailoring. Together 2333 recipes and 2117 sources.
- Import three more kinds of source: chests and other objects, drops of many creatures, and drops of a whole dungeon.
- Decide on several recipes, or all undecided ones, at once.
- Hide 253 of the 254 recipes that look unused in the game files and are not in Danpiel's data either, 2 of them Cooking recipes. Basic Campfire stays: the user knows it from the game.
- Hide the other 42 recipes of the Season of Discovery group too, so that this section is gone from the list.
- Keep only the data of the character's own professions in memory.
- Record a proposal in one step, all of it or nothing.
- Release together with Cooking and Fishing as `0.3.0`.

Not in this change: the "Show on map" button, and drop chances.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `source-import`: more kinds of source, and recording is all or nothing.
- `recipe-sources`: two new source types.
- `recipe-data`: one decision can cover all undecided recipes.
- `unlearned-recipes`: every profession with recipes is supported, and only those of the character stay in memory.

## Impact

- **Data:** nine new files in each of `data/recipes/`, `data/sources/` and `Formularium/Data/`.
- **Addon code:** `Data.lua` drops the data of other professions, `Core.lua` skips it, and `Locale.lua` has new texts.
- **APIs:** `GetProfessions`, `GetProfessionInfo`, `C_SkillInfo.GetNumSkillLines` and `C_TradeSkillUI.GetProfessionInfoBySkillLineID`, all used by Forever's own windows. None returns secret values. The `PLAYER_LOGIN` event is used once. Combat makes no difference.
- **Memory:** about 0.5 MB by estimate while the game logs in. After 10 seconds only the character's professions stay: at most about 0.25 MB, for Leatherworking and Blacksmithing with the secondary ones. Must be measured in game.
- **Memory of the list:** the user measured about 1.7 MB once a window had been used, because Blizzard's buttons kept the rows alive. `UnlearnedList.lua` now cuts them loose, and its rows share their functions.
- **CPU:** one short check after login. Opening Leatherworking looks up about 600 recipes, and the first search reads the materials of each. Must be checked for stutter.
- **Testing in game:** each profession's window, a search in the largest one, and memory at login, open and closed.
