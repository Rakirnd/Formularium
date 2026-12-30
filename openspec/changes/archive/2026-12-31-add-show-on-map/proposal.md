# Proposal

## Why

The Source field names a zone and coordinates, but the player has to find the spot by hand. The data to show it on the map is already there: 896 of the 1569 recipes with a source have at least one with coordinates.

## What Changes

- A small map pin icon next to each source that has coordinates. Clicking it opens the map of that zone and puts the game's own map pin on the spot.
- Sources with coordinates are listed first, so that none of them is hidden behind "2 more". Today that happens for 11 combinations of recipe and faction.
- For a drop in a dungeon or raid, the pin shows the entrance. If there are several, it shows one of them. (Added on the user's request during the work.)
- The map ID of each zone comes from the game's `UiMap` table, through the build script. Nothing is typed by hand.
- Gaps in the data are filled from ForeverDB, on the user's request: sources of recipes that had none, prices, places and entrances. All of it is marked as not checked in game, and credited in `NOTICE.md`.
- The item that teaches a recipe and the skill it needs share one line: "Recipe: Transmute Elemental Fire (300)". (On the user's request.)
- Every hidden recipe is listed in `data/HIDDEN.md`, with the reason. (On the user's request.)
- Release as version `0.4.0`.

Not in this change:

- **Trainers.** 420 trainer sources have no location in our data. Danpiel's data has one for every trainer, but a recipe can have 9 to 22 of them, so this needs its own design. It would be a good next change.
- An arrow on screen, or a route.

## Capabilities

### New Capabilities

- `map-pin`: showing a source on the world map.

### Modified Capabilities

- `source-import`: filling gaps from ForeverDB.
- `unlearned-recipes`: the data is kept for a minute after closing.
- `source-field`: sources with a location come first and have an icon.
- `recipe-data`: the data files hold the map IDs of the zones they use.

## Impact

- **APIs:** `C_Map.CanSetUserWaypointOnMap`, `C_Map.SetUserWaypoint`, `UiMapPoint.CreateFromCoordinates` and `C_Map.OpenWorldMap`. The first three were tested in game on 2026-12-30 with a pin in Orgrimmar.
- **Secret values:** none involved. The map functions do not accept secret values from addons, and we only pass our own numbers.
- **Combat:** the game does not let addons open a closed window in combat (`CheckProtectedFunctionsAllowed` in `UIParentPanelManager.lua`). In combat, a click only shows the game's "not in combat" message.
- **The player's own pin:** the game has only one. Ours replaces it, as a new pin always does.
- **CPU:** nothing runs until a click. No new events.
- **Memory:** one small table of at most 50 zones per profession, loaded with its data, and up to three reused icons.
- **Risk:** opening the map from an addon can make the game treat the map's code as influenced by us, which can cause errors later in Blizzard's map. The test list looks for this.
- **Testing in game:** pins for vendors, drops and quests, in combat, with the map already open, and using the map normally afterwards.
