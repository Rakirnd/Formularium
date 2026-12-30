# Design

## Context

Checked on 2026-12-31, build 1.60.1.71619.

| Source type | With coordinates | Zone only | Neither |
|---|---|---|---|
| Vendor | 1271 | 1 | 6 |
| Drop | 128 | 338 | 18 |
| Quest | 98 | 0 | 9 |
| Trainer | 0 | 0 | 420 |
| Object, widespread, automatic | 0 | 1 | 47 |

- The sources with coordinates use 50 zone names. "Kalimdor" and "Zephras Isle" each match two maps. In both cases the dataset means the one with `System` 0, and with that rule every name matches exactly one map.
- No recipe has more than three sources with coordinates for one faction, which is as many as the field shows.
- `ShowUIPanel` returns without doing anything when an insecure caller uses it in combat. Blizzard's professions window and an open map can be shown together (`allowOtherPanels`), but this has not been seen in game.

## Goals / Non-Goals

**Goals:** one click from a source to its place on the map; looks like Blizzard's own; no cost while unused.

**Non-Goals:** navigation, trainers.

## Decisions

### One icon per source
A recipe can have up to three places, so a single button would need a menu. Each source line gets its own icon, with Blizzard's untracked map pin (`waypoint-mappin-minimap-untracked`), at the left of the line. Its tooltip says "Show on map". Text of sources without a location starts at the same place, so the lines stay aligned.
*Alternative:* making the whole line clickable. Lighter, but nobody would discover it.

### Map IDs per zone, not per source
Each data file gets one table from zone name to map ID. A ninth or tenth field on every source would double the size of many source tables, because Lua grows them in steps of two.
The build script picks the `UiMap` row with `System` 0 and stops if a zone with coordinates has no match, or more than one.

### Showing the pin
On a click: stop with the game's message if in combat; otherwise set the pin and open the map. Whether the zone accepts pins is asked with `CanSetUserWaypointOnMap` when the line is drawn, and without it there is no icon. This may concern the six sources placed on the continent map "Kalimdor".
The pin is not tracked on screen, the same as when a player places one. A click on it in the map starts that, as usual.

### Dungeon entrances
`data/entrances.tsv` holds one place per dungeon, computed from the game's own tables, or from ForeverDB for the new dungeons and where the game's point lies inside a mountain or city. Each data file gets only the entrances its sources need. The tooltip says "Show the entrance on the map", because the creature itself is inside.

### Order
Sources with coordinates first, then dungeons with a known entrance, otherwise the order of the data.

## Risks / Trade-offs

- **Blizzard's map code influenced by the addon** → tested with script errors on. If it causes errors, the click only sets the pin and tells the player to open the map.
- **A creature has many places, and we have one** → the pin shows one spot where it was seen. The text does not promise more.
- **Wrong coordinates in the dataset** → fixed one at a time with `/add-source`.

## Open Questions

- Does the icon look right in Forever, and does the map open beside the professions window or on top of it?
