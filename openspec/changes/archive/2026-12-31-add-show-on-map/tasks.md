# Tasks

## 1. Data

- [x] 1.1 Read `System` from the `UiMap` table, and write each profession's zones with their map IDs into its Lua file
- [x] 1.2 Tests: right map for a name that exists twice, and a clear stop for an unknown zone
- [x] 1.3 Record the entrances of the classic dungeons, and write those needed into each Lua file
- [x] 1.4 Entrances of the new dungeons, from ForeverDB
- [x] 1.5 `fill-gaps.py`: missing sources, prices, places and trainers from ForeverDB, with tests and credits
- [x] 1.6 List every hidden recipe in `data/HIDDEN.md`

## 2. Addon

- [x] 2.1 List sources with coordinates first
- [x] 2.2 Pin icon with tooltip for each shown source that has a location, reused between recipes
- [x] 2.3 Click: set the pin and open the map, or show the game's message in combat
- [x] 2.4 Pins for dungeon entrances
- [x] 2.5 Teaching item and its skill on one line
- [x] 2.6 Open the map with `C_Map.OpenWorldMap`, keep no data in the Source field, and reuse the data when the window is reopened within a minute

## 3. Finish

- [x] 3.1 Update `README.md` and `CLAUDE.md`, and set the version to `0.4.0`
- [x] 3.2 In-game test by the user: a vendor, a drop and a quest; a recipe with several places; a recipe without any; in combat; with the map already open; with a pin of the player's own
- [x] 3.3 In-game test by the user: afterwards, use the map normally (zoom, change zones, hover over icons) with script errors on
- [x] 3.4 Measure memory after login and with a window open, and record it in `CLAUDE.md`
- [x] 3.5 Find out what is still counted after closing, with the temporary `/fm memory`, and remove that command again
