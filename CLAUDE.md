# Formularium

A codex for professions in WoW Forever. The workspace rules in `D:\Dev\CLAUDE.md` also apply.

## MVP

1. In the professions window, an **Unlearned** section lists every recipe the character has not learned, per profession.
2. Clicking one shows it like a regular recipe, including which materials the player has, plus a **Source** field saying where to get it.
3. Search also finds unlearned recipes.

The list, recipe view and search are shared code. Each profession's data is its own feature (its own OpenSpec change).

## One folder per profession

The user wants to be able to work on one profession at a time. Everything about one is linked from `professions/README.md`.

- `professions/<slug>/` holds `INCOMPLETE.md`, `HIDDEN.md` and `CHANGELOG.md`, which `tools/write-professions.py` writes together with the overview, and `TESTING.md`, which is written by hand. Run the script after every change to the data, the main changelog or the tests: `tools/test.sh` fails if a file is out of date.
- **What is special about one profession is in its spec**, `openspec/specs/profession-<slug>/spec.md`, including the user's decisions on single recipes. Read it before working on that profession. Rules for all professions are here and in the other specs. Write each fact in one place only.
- **A change is written once**, in the main `CHANGELOG.md`: `### All professions` first, then `### <Profession>`, and under each profession if it concerns several.
- **Tests of one profession are in its `TESTING.md`**, numbered with its code (such as EN1), and those of the whole addon in the main one. Keep both up to date with the current version (the user's rule). Each kind of source that a profession has needs a test.

## Map pins

- `SourceField.lua` shows a pin next to each source with coordinates. A click sets the game's own map pin and opens the map. APIs, tested in game by the user on 2026-12-30: `C_Map.CanSetUserWaypointOnMap`, `C_Map.SetUserWaypoint`, `UiMapPoint.CreateFromCoordinates` and `OpenWorldMap`. The map is now opened with `C_Map.OpenWorldMap` (tested in game by the user on 2026-12-31, with no errors in the map afterwards): it only sends the `WORLD_MAP_OPEN` event, so that Blizzard's own code opens the map. The global `OpenWorldMap` would run the code of the map, and of every map addon, as ours.
- Addons cannot open the map in combat (`CheckProtectedFunctionsAllowed` in Blizzard's `UIParentPanelManager.lua`), so a click then only shows the game's message.
- Map IDs come from `data/maps.tsv`, which `build-recipes.sh` writes from the `UiMap` table. Only maps of `System` 0 count: others repeat zone names. The generated data holds one ID per zone, not per source, to save memory.
- For a dungeon or raid, the pin shows the entrance; with several, one of them (the user's decision). `data/entrances.tsv` holds them, under the names the sources use. The classic ones were computed on 2026-12-31 from the game tables: `Corpse_0/1` in `Map` (or the landmark in `AreaPOI` where that is closer to the door), turned into map coordinates with `UiMapAssignment`. A dungeon without an entrance there simply gets no pin. The new dungeons come from ForeverDB (Excavation Site: Wetlands from the user), and so do Blackrock Mountain, Gnomeregan and Dire Maul, where the game's point is the portal inside and not the way in.
- **Trainers** (`Places.lua`): the pin goes to the nearest trainer who teaches that recipe, not just any of the profession: 25 trainers teach Minor Mana Potion, 4 teach Lesser Invisibility Potion. The distance is a straight line in world coordinates, worked out only on hover and click. Trainers on another continent come last, capital cities first. The same order is used where the game gives no position.
- A trainer source without a name has `teachers`, the number of its group, in place of `faction`. That keeps the table at four fields: a fifth would double the space for its fields.
- All 416 unnamed trainer sources have known trainers. For 15 of them only Horde trainers are known, so Alliance characters see no pin there. "Both" was not changed on that evidence alone.
- To correct a trainer or who teaches a recipe, edit `data/trainers.tsv` or `data/lessons.tsv` and put "user" in the origin. `fill-gaps.py` then keeps the row and prints `ask` where ForeverDB differs.

## Skill ranks

- `Ranks.lua` lists the missing ranks (Journeyman to Artisan) in a "Skills" group at the top of the Unlearned section. A rank is missing if `maxSkillLevel` of the window's profession info is below what it gives.
- A rank is not a recipe: Blizzard's view would ask for its materials. So the row's click is replaced each time Blizzard sets up the row, Blizzard's view is emptied with `Init(nil)`, and a small view of our own is shown. Blizzard selects a recipe at every refresh of the list, so the rank is opened again right after.
- Sources are in `data/ranks.tsv`, one line per source, and who teaches a rank is in `data/lessons.tsv` under its spell ID.
- For a rank that a book teaches (Expert in Cooking, First Aid and Fishing), only the icon and the source with its pin are shown (the user's decision); the icon has the game's tooltip. The books and quests are in the specs of these three.
- ForeverDB's prices for ranks are 10% lower in some professions: a player's discount for reputation. The normal price is recorded.

## Specializations

- `Specializations.lua`: the character has one if `C_SpellBook.IsSpellKnown` knows its spell. In game, the user has only seen "false" for all ten, on a character without one (2026-12-31). "True" has not been tested.
- Unlearned recipes that need a specialization are in a group of their own, after Skills. Once the character has one, the others and their recipes are hidden in the list, count and search (the user's decision). A Weaponsmith still sees the three Masters until it has one of them.
- The missing ones are listed in the Skills group, as rows like ranks.
- `data/specializations.tsv` says which recipe needs which. `fill-gaps.py` reads it from `RequiredAbility` in `ItemSparse` (of the item that teaches it, else of what it makes), else from the trainers. **In doubt a recipe is not assigned**, because a recipe that can be learned must not be hidden. It prints those as `doubt`.
- `data/specialization-sources.tsv` is edited by hand. The user confirmed the quests, and who teaches the three Masters, on 2026-12-31. The skill that each one needs is not known.

## ForeverDB

- Compared on 2026-12-31 with places we had from elsewhere: 1393 of 1396 are in the same zone, and 1363 also at the same spot.
- Prices are the normal ones (`iprice`). The prices players saw (`vp`) can hold a reputation discount, and 0 there means that the vendor wants something else than money: those stay without a price.
- **Prices in a currency or in items** are in `data/other-prices.tsv`, by recipe and vendor, and are edited by hand. `fill-gaps.py` adds no price in money for those. Merchant's Favor is currency 3402. The user's screenshots of 2027-01-01 cover the seven vendors of Durotar Supply and Logistics in The Barrens. The vendors of the Azeroth Commerce Authority in Redridge Mountains (Alliance) charge the same according to the user, who has not seen them. Aisarra Nightmeadow in Mount Hyjal wants Malleable Essence of Nature (item 274030): 8 for legs, 6 for the rest. Gorhak (Magram) and Molkar (Gelkis) in Desolace want Carved Centaur Totems (item 254432): 15 with Honored, 60 with Exalted. They sell the same 12 recipes, but what one sells at Honored, the other sells at Exalted. Dala Fairmaw in Mount Hyjal wants Deadwood Tribal Beads (item 263439) and reputation with the Barkskin Burrow; ForeverDB's 50 silver for two of her recipes was wrong. The user looked up these three on Wowhead (2027-01-01). Wago's table `ItemExtendedCost` shows which costs exist.
- **A reputation is recorded once and shown once** (the user's decision, 2027-01-02): in `data/reputations.tsv`, never in the `requires` of a source, and in the section "Requires:" below the sources, one line each. Only if vendors want different ones (Gorhak and Molkar), there is one row per vendor. It comes from `MinFactionID` and `MinReputation` of the teaching item in `ItemSparse`, not from ForeverDB, or from the user. `fill-gaps.py` adds what is missing and never changes a recorded one. The generator and `add-source.sh` refuse a reputation in a source. The same file holds the class of a recipe that only one class can learn, such as "Rogue" for Thistle Tea.
- **Keep the source field short** (the user's wish, 2027-01-02): the recipe window has little room below the reagents. A price that is the same at all vendors is shown once, next to the teaching item. The zone of a named source is in the tooltip of its pin, without coordinates (the user's decision). Several vendors with the same price and requirements are shown as one, "Vendor", with a pin to the nearest (`MergeSources`, the user's wish). So are several trainers known by name, such as the teachers of Goblin Engineering. The Argent Dawn recipes have two quartermasters: the one of the character's faction (Hasana or Lightspark), and Miranda Breechlock at Light's Hope Chapel, who serves both.
- **Sources that need an event say so** (the user's wish, 2027-01-01), in the same field `requires`, named as in the game's `HolidayNames` table. `fill-gaps.py` knows them by the title of the vendor or quest giver (`EVENT_TITLES`). By hand, put the event into `requires`. **Recipes of the Lunar Festival are hidden** until it is confirmed in Forever (the user's decision, 2027-01-01): `exclude` in `data/review.tsv` with "Lunar Festival" in the reason. Their sources are kept.
- A recipe that more than 5 creatures drop is recorded as a widespread drop, or as a drop of the dungeon if all are in one.
- ForeverDB has no place for most creatures of The Barrow Deeps. So recipes that only drop in raids can look like widespread drops: the user noticed it on Cloak of Earth and Sky (2027-01-01). Recipes 1306520 to 1306547 are recorded by hand as drops of Hyjal Summit and The Barrow Deeps, checked in the addon Dungeon Journal 4.0.3 by Exehn. The user allows it as a source (2027-01-01), with credit in both `NOTICE.md` files. It states no license: use what it shows in game, and do not copy its files.
- **Widespread drops do not name creatures** (the user's decision on 2027-01-01), also where a dataset names a few: "Dropped by various creatures: mostly level 14 to 20". Levels are in `data/drop-levels.tsv`: the middle half, from the 25th to the 75th percentile of the creatures (the user's decision, so that outliers do not count). Left out: unknown levels, elites of level 1 (placeholders in ForeverDB), and the whole range if fewer than half of the levels are known.
- **The best droppers of a widespread drop are named next to it**: a drop rate of 10% or more (the user's decision), and the item recorded from that creature at least twice (`seen` in ForeverDB). Most high rates there are one drop from a few corpses, such as 1 of 2. Rates without a sample count, unless the creature has the same rate for several items: then it is the rate of a group of items. **Raid bosses are never named** when other creatures drop it too (the user's decision).
- **If at least 90% of them are in one zone, it is a zone drop** (type `zone`), shown as "Zone Drop: The Barrens" and not creature by creature (the user's decision). Its pin opens the map of the zone without setting a point (tested in game by the user on 2027-01-01, also in combat). Checked against all recipes on 2027-01-01: only Savory Deviate Delight, Savory Whimsyfin Delight and Elixir of Giant Growth qualify. ForeverDB lists at most the 40 best creatures of an item.
- **Never overwrite data that comes from the user** (their rule). When another source says otherwise, show them both and let them decide. Such records have "user" in their origin ("Seen in game by the user", "According to the user"), except those of a dataset that the user only approved. The import scripts leave them alone and print the disagreements as `ask` lines.
- Rule of the user for all addons: give credit where credit is due. `NOTICE.md` also names the projects that ForeverDB is built from.

## Open instances

- `data/instances.tsv` lists every dungeon and raid, and whether it is open to players (asked for by the user on 2027-01-01). On that date: 28 dungeons and 3 raids (The Barrow Deeps, Hyjal Summit, Onyxia's Lair). The six other raids of Classic are closed.
- It is kept by hand. Recheck it after every game patch and when Blizzard announces an opening: change `status`, `opened`, `origin` and `checked`. Proof is a Blizzard announcement, the user, or player runs in ForeverDB (`dstat`), not fan sites. A line with "user" in its origin is only changed by the user.
- The addon does not read this file, but `tools/hide-closed.py` does.
- **Recipes that depend on a closed raid are hidden** (the user's decision on 2027-01-01): those that only drop there, and those that need a material found only there, such as Corehound Belt (Core Leather and Fiery Core from Molten Core). After a raid opens, change its status and run `python tools/hide-closed.py --record`, then `python tools/fill-gaps.py --record` (it leaves out hidden recipes, also in `data/specializations.tsv`), `generate-lua.sh` and `write-professions.py`: its recipes come back.
- **A recipe that drops in an open raid stays** (the user's decision), whatever materials it needs. So does one whose line in `data/review.tsv` says "include" with a reason that starts with "Obtainable". The three recipes so far are in the specs of Blacksmithing and Enchanting: ForeverDB lists them only in closed raids, but the user knows better.
- A boss of a closed raid counts as being there, even if ForeverDB also lists it outside: General Rajaxx stands in Silithus too, which kept seven Ahn'Qiraj enchants visible until the user noticed (2027-01-01).
- Rin'wosho the Trader in Stranglethorn Vale only sells his recipes once Zul'Gurub opens (according to the user, 2027-01-01). Lokhtos Darkbargainer in Blackrock Depths waits for Molten Core: the user did not find him in the game (2027-01-01). Such vendors are listed in `VENDORS` in `tools/hide-closed.py`.
- Onyxia Scale Cloak cannot be crafted until Blackwing Lair opens (according to the user, 2027-01-01). Such single recipes are listed in `RECIPES` in `tools/hide-closed.py`.
- In doubt a recipe stays visible. Major Rejuvenation Potion and Force Reactive Disk drop in Molten Core, but also from creatures that are new in Forever.

## Decisions

- **We build our own knowledge base**, and it is the only thing the addon reads. Data from others comes in only from datasets the user approved (so far: Danpiel's Forever Data), only after the user has confirmed each source, and with credit in `NOTICE.md`. Code is never copied from other addons.
- **License: GPL-3.0-or-later**, copyright Yearberry. The project is fully open source and the user has no commercial intent. Include only data whose license can be combined with it. `LICENSE` and `NOTICE.md` exist twice, in the root and in `Formularium/`, and must stay the same (`tools/test.sh` checks this).
- **We build skills for updating it**, so that a game patch means running a skill, not hand editing.
- Forever only.
- **As immersive and unobtrusive as possible.** What we add must look like Blizzard's own interface and change as little of it as possible. Unlearned recipes sit at the bottom of the list and never show a crafting button.
- **Sources are faction-specific.** Every source in `data/sources/` says Alliance, Horde or Both, and the addon shows only those the player's faction can use. To save memory, the generated Lua leaves out "Both", and the IDs of creatures, vendors and quests, which the addon does not use.
- Sources come from game files, approved datasets and, later, an in-game collector. Wowhead is only for facts the user looks up.
- All twelve professions with recipes are supported. `data/professions.tsv` lists them with their skill lines.
- **A recipe that only one faction can learn is hidden from the other** (the user's decision), in the list and in the search. `build-recipes.sh` reads this from `RaceMasks_0` in `SkillLineAbility` and writes `data/factions.tsv`. In build 1.60.1.71619 this only concerns Tailoring (see its spec).
- **Order of sources: trainer, vendor, quest, then others** (the user's decision). Within a type, those that get a pin come first.
- **Hidden recipes are listed in `HIDDEN.md` of their profession** with the reason (the user's rule). The decision itself is `exclude` in `data/review.tsv`. Run `python tools/write-professions.py` after hiding or showing a recipe: it writes the file.
- **Incomplete recipes go into the addon anyway** (the user's decision). What is missing or doubtful is listed in `INCOMPLETE.md` of its profession, to be solved later. Do not hold a change up for it. The file is written by `tools/write-professions.py`: run it after every data change. When a source's faction is unknown, record it as Both, with "faction unknown, assumed Both" in its origin, so that the list names it.

## Versioning

Use [Semantic Versioning](https://semver.org) (`MAJOR.MINOR.PATCH`) with git tags.

- **`1.0.0` is set only when and if the user publishes the addon.** Until then, every version is `0.x.y`.
- While on `0.x.y`: raise MINOR for a new feature or a breaking change (such as a new SavedVariables format), and PATCH for fixes and data updates.
- From `1.0.0`: MAJOR for breaking changes, MINOR for new features, PATCH for fixes and data updates.
- The version lives in `## Version` in `Formularium/Formularium.toc`. The matching git tag is `v` plus that version, for example `v0.1.0`.
- A released version never changes. Fixes get a new version.

## Findings (build 1.60.1.71619, 2026-12-30)

- Blizzard's shared code can show an Unlearned group, but Forever switches it off (`Professions.GetDefaultShowUnlearned` in `Blizzard_ProfessionsTemplates/Camelot/`). Switching it on in game showed nothing (tested by the user), so the list must come from our data. `GetFilteredRecipeIDs` also returns no unlearned recipes after `SetShowUnlearned(true)` (tested on the Alchemy page), so our search must do its own matching.
- `GetAllRecipeIDs` is not used anywhere in Forever's UI code. Do not assume it exists.
- `C_TradeSkillUI.GetRecipeInfo` works in game for unlearned recipes and reports `learned` correctly (tested: 17573 unlearned = false, 11464 known = true).
- **Blizzard's recipe view can be reused for unlearned recipes.** With a profession page open, `ProfessionsFrame.CraftingPage:SelectRecipe(recipeInfo, true)` showed unlearned recipe 17573 on the right (confirmed by the user). Materials show owned/needed counts, and there is no Create button. It only shows while the crafting page is visible: a run with that page hidden printed `false false` and showed nothing, which probably explains the earlier failed attempts. The UI must open the page first.
- Blizzard's own "source" line did not appear for that recipe, so Forever seems to have no source text for it. Our Source field needs our own data.
- The recipe list on the left keeps its old highlight when a recipe is opened this way. Our list must handle the selection.
- The game ignores an item level typed in the search box: `GetFilteredRecipeIDs` still returned every learned recipe for "51" and "52" (tested by the user). Name and material searches do work.
- Rows added by the addon to Blizzard's recipe list do not block crafting, in or out of combat (tested by the user). Add them after `CraftingPage:Init`, not during it.
- Blizzard rebuilds the recipe list on every refresh, which loses our rows, highlight, collapsed headers and scroll position. `UnlearnedList.lua` restores them.

- **Recipes in the "SEASON OF DISCOVERY" group are hidden, all of them** (the user's decision). They stay in `data/recipes/`, with `exclude` in `data/review.tsv`. None had a source. The catalogue build marks new ones as doubtful: hide those too.
- Danpiel's data has no Fishing, Herbalism or Skinning. The game tables have three recipes for each, all in the Camping group. The Fishing and Herbalism windows show a recipe list (confirmed by the user on 2026-12-30). Skinning was not checked.
- 353 recipes look unused in the game files. 254 of them are also missing from Danpiel's data, so they are hidden (the user's decision): `exclude` in `data/review.tsv`. One of them was brought back because the user knows it from the game (see the spec of Cooking). Of the remaining 100, the 42 in the Season of Discovery group are hidden too. The others are in the addon and listed as not confirmed. Treat new doubtful recipes the same way.
- **Only the character's own professions keep their data** (the user's decision). The game reads every data file at login, about 0.5 MB by estimate. `Data.lua` drops the others 10 seconds later (`GetProfessions`, once `C_SkillInfo.GetNumSkillLines` is above 0). A profession learned afterwards needs a `/reload`, and the addon says so when its window opens. Load-on-demand addons would avoid the first read, but need a separate addon folder per profession.

## Data sources

| Source | Gives | Access |
|---|---|---|
| wago.tools DB2 exports | Recipes, reagents, skill levels, categories, and which item teaches a recipe | Automated use allowed for `/db2/{table}/csv?build=<full version>` and `/api/`. Read `https://wago.tools/llms.txt` first. Pin the exact build, and reuse downloads. |
| The running game | Trainers, vendors, prices, loot, as seen by the player | A development-only collector, read from SavedVariables |
| [Danpiel's Forever Data](https://github.com/Danpiel/foreverdata) | Trainers, vendors, drops and quests, for nine professions | Approved by the user. MIT, partly CC BY 4.0. `tools/import-sources.py`, at a fixed commit |
| [ForeverDB](https://github.com/foreverfraddons/forever-db) | The same and more, partly from Classic server databases | For filling gaps (`tools/fill-gaps.py`, approved by the user on 2026-12-31), comparing (`--cross-check`) and the factions of vendors. GPL-3.0. It never replaces a fact we have from elsewhere |
| Wowhead, WoWDB | Trainers, vendors, drops, quests | **No automated access by Claude**: both sites' `robots.txt` block Anthropic's crawlers. Do not fetch them, and do not get around this with another tool, user agent or script. The user can look things up and supply facts. |

Game files do **not** contain which NPC sells, teaches or drops something. That is server-side.

Useful tables: `SkillLine` (each profession has a child line: First Aid 129 -> 2942, and teaching items use the child), `SkillLineAbility` (recipe, skill thresholds), `SpellName`, `SpellReagents`, `TradeSkillCategory`, `ItemSparse` (names, required skill and reputation), and `ItemEffect` + `ItemXItemEffect` (`TriggerType` 6 = item teaches the spell). Bit 16 of `Flags_0` in `ItemSparse` marks an item as deprecated: `catalogue.awk` leaves such teaching items out. The mark can be wrong: Schematic: Goblin Rocket Boots (7192) has it, but the user saw it on the auction house, so it is an exception there. Check for a drop or vendor before trusting the mark.

Raw recipe counts include deprecated and unused entries (for example "Deprecated Recipe: ..."), which must be filtered out.

Every source entry must record where it came from and for which build. Show unknown sources as unknown: never guess.

## Tooling

Python 3.15 (standard library only), Git Bash (with `gawk`), PowerShell 5.1 and the .NET 6 SDK are installed. Node.js is not. The existing scripts use Bash and gawk; new ones may use Python where it is clearer. Ask before adding a dependency.

## Measurements

Always read memory after a forced clean-up, or the number counts garbage too:
`/run collectgarbage() UpdateAddOnMemoryUsage() print(GetAddOnMemoryUsage("Formularium"))`

**Do not use `C_AddOnProfiler.GetAddOnMetric` for CPU.** It gives 0 for this addon even as its longest moment, although the profiler is on (158 ms for the whole game). The likely reason is that our code runs in hooks on Blizzard's functions. So "CPU was 0 ms" in the older measurements below proves nothing. Time our functions with `GetTimePreciseSec` instead, in lines that are removed before a commit.

### 1.5.0, before release

Readings by the user on 2027-01-02 with Blacksmithing (399 recipes), on a character of level 14. Memory after a forced clean-up, and after the unused IDs and "Both" were left out of the data:

| After logging in | After using the window | After 10 openings | After 10 more, and a longer wait |
|---|---|---|---|
| 381 KB | 3068 KB | 3070 KB | **1152 KB** |

- No growth per opening. The third reading was probably taken before the data was freed.

Time of our functions, including the redraw of Blizzard's list that they cause:

| What | Time |
|---|---|
| First opening (of which building the data: 0.8 ms) | 13.5 ms |
| Every later refresh or opening | 3 to 7 ms |
| First search: the names of all materials are looked up | 17.2 ms |
| Every later letter of a search | 4 to 7 ms |
| Showing a recipe | 0.1 to 0.3 ms |
| Hovering over a pin, with the nearest trainer or vendor | 0.2 to 0.4 ms |
| Closing the window | 1 to 4 ms |

- Only the first opening and the first search take about one frame (16.7 ms at 60 frames per second), each once. Splitting them over several frames would make the code more complex for little gain.

### 0.6.0, before release

Readings by the user on 2026-12-31 with Leatherworking (509 rows of ours, 144 of Blizzard's), after a forced clean-up. CPU was 0 ms at every reading. A temporary command counted our tables, held in weak tables.

| When | Memory | Our rows still in memory |
|---|---|---|
| 20 seconds after a reload | 579 to 582 KB | 0 |
| 75 seconds after closing, nothing clicked | 645 KB | 0 |
| 75 seconds after closing, a recipe or a specialization clicked | 712 and 1384 KB | 0 and 1 |
| 75 seconds after closing, normal use with a search | **5565 KB** | **990** |
| **With the fix**: first reading of the last check, 18:23 | 3110 KB | not counted |
| **With the fix**: second reading, after closing | **803 KB** | not counted |

- **A search left the whole list from before it in memory**, until the list was drawn again with results. Its rows were already cut loose from each other, and no table reachable from `_G` held them (174,090 looked at). What holds them is unknown, probably a function in the game's list code. Whether released versions do the same was not tested.
- The fix treats the effect: `FreeSection` now empties each row. Measured right after hiding the page: the 509 rows can still be there, but **0 of them hold anything**. The empty ones cost about 250 to 300 KB (3355 and 3347 KB with them, 3039 to 3114 KB without), until the list is drawn again. These numbers include the data, which is kept for 60 seconds.

### 0.5.0

Readings by the user on 2026-12-31, in this order, with the command above (forced clean-up):

| After a reload | Window open, on a rank | 90 seconds after closing | 10 openings | 90 seconds later | About 15 more openings | 90 seconds later |
|---|---|---|---|---|---|---|
| 291 KB | 1425 KB | 385 KB | 1795 KB | **714 KB** | 1795 KB | **714 KB** |

- **No growth per opening:** both pairs of readings after repeated openings are the same (1794.56 and 1795.06 KB, then 714.19 KB twice).
- CPU (recent average) was 0 ms at all four readings of an earlier run the same day. The memory of that run was read without a clean-up, so it is not recorded.

### 0.4.0, before the memory fix

Readings by the user on 2026-12-31, without a forced clean-up, so not comparable with the others: 771 KB after login, then 2129 to 2863 KB, then 15,726 KB after opening and closing the window many times. From reading the code: every opening built the data and the list of unlearned recipes again (`UnlearnedList.lua` now keeps them for 60 seconds after closing), and `SourceField.lua` kept the data of the last profession after closing. The pin also opened the map with our code. All three were changed.

### 0.4.0, after the memory fix

Readings by the user on 2026-12-31, each after a forced clean-up:

| After a reload | Opened and closed once | 10 times more | 10 more | After a minute closed | After a map pin |
|---|---|---|---|---|---|
| 783 KB | 1551 KB | 1551 KB | 1551 KB | 1551 KB | 1565 KB |

- No growth per opening, and opening the map no longer counts as ours.
- The 783 KB were most likely read before the data of other professions was dropped, 10 seconds after login. A later reading, more than 15 seconds after a reload, gave **221 KB**, and `/fm` listed only the character's five professions (Alchemy, Herbalism, Cooking, First Aid, Fishing). In 0.3.0 it was 171 to 176 KB, with fewer sources.
- In a later run the number fell from 2388 to 1857 KB once a minute had passed.
- **Nothing of ours stays after closing.** A temporary command counted what still existed, held in a weak table (Alchemy, 68 unlearned recipes):

| When | Counted as ours | Our data, lists, recipes, rows |
|---|---|---|
| Soon after the reload, before the window was used | 778 KB | 0, 0, 0, 0 |
| Opened and closed once | 770 KB | 1, 1, 68, 0 |
| Opened and closed again | 805 KB | 1, 1, 68, 0 |
| 90 seconds later | **317 KB** | **0, 0, 0, 0** |

- Blizzard's own list was about 397 KB and still counted as Blizzard's in that run. The runs that stayed at 1551 to 1857 KB opened the window more often, or more professions. 0.3.0 showed the same (1783 KB with nothing of ours left), because the game then counts Blizzard's list as ours. That was not measured again here.

### 0.3.0

Readings by the user on 2026-12-31, all twelve professions in the data. The second row comes from a run with a temporary command that also counted what still existed and whose code had created Blizzard's list.

| Run | After login | Window open | Closed once | 5 more openings | 5 more |
|---|---|---|---|---|---|
| 1 | 171 KB | 731 KB | 209 KB | 991 KB | |
| 2 | 176 KB | | 310 KB | 1783 KB | 1772 KB |

- **Nothing of ours stays after closing:** 0 data tables, 0 recipe lists, and one emptied header row, at every reading of run 2.
- **The high numbers are mostly Blizzard's own list of learned recipes** (150 rows in run 2), which it keeps while its window is closed. The game counts it as ours after reopening, because our rows influenced the code that builds it (`issecurevariable` named Formularium as its owner). After the first closing it still counted as Blizzard's.
- So do not judge this addon by `GetAddOnMemoryUsage` after reopening. Check that the number stops growing, and count our own tables with a weak table if in doubt.

### 0.3.0, before the memory fix

Four readings by the user on 2026-12-30, all twelve professions in the data: 169.8 KB after login, then 1658, 1696 and 1676 KB once a profession window had been used. The first shows that dropping other professions works. The others led to two changes in `UnlearnedList.lua`:

- Rows were not freed on closing. Blizzard's reused buttons remember the last row they showed (`SetScript("OnClick")` in its recipe list), and rows link to each other. `FreeSection` now cuts those links.
- Each row of Blizzard's tree holds a copy of about 35 functions, about 2.5 KB. Our rows share them (`CreateRow`).

### 0.2.1

More sources in the data, no change in code. Four readings by the user on 2026-12-30, in a raid: 357.5, 417.4, 389.4 and 400.8 KB, about the same as 0.2.0.

### 0.2.0

Taken in game by the user on 2026-12-30, build 1.60.1.71619, First Aid only. Memory is always read after a forced `collectgarbage()`: without it, the number also counts garbage that has not been cleaned up yet.

| When | Memory | Shows |
|---|---|---|
| After a reload | 49 to 50 KB | |
| Every unlearned recipe clicked 4 times, then 7 times | 373, then 375 KB | Changing recipes keeps nothing |
| 20 simulated "recipe learned" events, 4 times over | 239.14 KB each time | Rebuilding the section keeps nothing |
| Window opened and closed 5, then 15, then 25 times | 369.2, 369.3, then 381.6 KB | No growth per opening: about 320 KB is set up once and stays. The last 12 KB is unexplained, but far below the 330 KB that a leak of 33 KB per opening would give |

- CPU (recent average) was 0 ms at every reading.
- One reading of 925 KB, after really learning a recipe, was taken before a fix to `RemoveRows` and not repeated since.
- The game can count memory that Blizzard's code uses while handling our rows as ours, so the number does not return to its level after login.

### 0.1.0

Taken in game by the user on 2026-12-30, build 1.60.1.71619, First Aid data only. Compare new features against these.

| When | Memory | CPU (recent average) |
|---|---|---|
| After login | 7.1 KB | 0 ms |
| About 10 s after `/formularium` | 25.1 KB | 0 ms |
| After a forced `collectgarbage()` | 7.7 KB | not measured |

So the data built on demand is freed again when nothing keeps it.
