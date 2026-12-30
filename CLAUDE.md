# Formularium

A codex for professions in WoW Forever. The workspace rules in `D:\Dev\CLAUDE.md` also apply.

## MVP

1. In the professions window, an **Unlearned** section lists every recipe the character has not learned, per profession.
2. Clicking one shows it like a regular recipe, including which materials the player has, plus a **Source** field saying where to get it.
3. Search also finds unlearned recipes.

The list, recipe view and search are shared code. Each profession's data is its own feature (its own OpenSpec change).

## Planned for later versions

- **Show on map:** a button next to the Source field that opens the map with a pin on the source.
  - Needs: zone and coordinates (`zone`, `x`, `y`, 0 to 100, already in the source data) and the zone's map ID, which the build script can look up in the `UiMap` table (Arathi Highlands = 1417, Dustwallow Marsh = 1445). Do not type map IDs by hand.
  - APIs, tested in game by the user on 2026-12-30 with a pin in Orgrimmar (map 1454), which opened the map and showed the pin: `C_Map.CanSetUserWaypointOnMap`, `C_Map.SetUserWaypoint` with `UiMapPoint.CreateFromCoordinates(mapID, x / 100, y / 100)`, `OpenWorldMap(mapID)`. A new pin replaces the one the player had set.
  - Without coordinates, only the zone map can be opened.

## Decisions

- **We build our own knowledge base**, and it is the only thing the addon reads. Data from others comes in only from datasets the user approved (so far: Danpiel's Forever Data), only after the user has confirmed each source, and with credit in `NOTICE.md`. Code is never copied from other addons.
- **License: GPL-3.0-or-later**, copyright Yearberry. The project is fully open source and the user has no commercial intent. Include only data whose license can be combined with it. `LICENSE` and `NOTICE.md` exist twice, in the root and in `Formularium/`, and must stay the same (`tools/test.sh` checks this).
- **We build skills for updating it**, so that a game patch means running a skill, not hand editing.
- Forever only.
- **As immersive and unobtrusive as possible.** What we add must look like Blizzard's own interface and change as little of it as possible. Unlearned recipes sit at the bottom of the list and never show a crafting button.
- **Sources are faction-specific.** Every source says Alliance, Horde or Both, and the addon shows only those the player's faction can use.
- Sources come from game files, approved datasets and, later, an in-game collector. Wowhead is only for facts the user looks up.
- First Aid (skill line 129) is the first profession.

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

## Data sources

| Source | Gives | Access |
|---|---|---|
| wago.tools DB2 exports | Recipes, reagents, skill levels, categories, and which item teaches a recipe | Automated use allowed for `/db2/{table}/csv?build=<full version>` and `/api/`. Read `https://wago.tools/llms.txt` first. Pin the exact build, and reuse downloads. |
| The running game | Trainers, vendors, prices, loot, as seen by the player | A development-only collector, read from SavedVariables |
| [Danpiel's Forever Data](https://github.com/Danpiel/foreverdata) | Trainers, vendors, drops and quests, for nine professions | Approved by the user. MIT, partly CC BY 4.0. `tools/import-sources.py`, at a fixed commit |
| [ForeverDB](https://github.com/foreverfraddons/forever-db) | The same and more, partly from Classic server databases | **Only for comparing** (`--cross-check`). GPL-3.0. Its leads need the user's own check |
| Wowhead, WoWDB | Trainers, vendors, drops, quests | **No automated access by Claude**: both sites' `robots.txt` block Anthropic's crawlers. Do not fetch them, and do not get around this with another tool, user agent or script. The user can look things up and supply facts. |

Game files do **not** contain which NPC sells, teaches or drops something. That is server-side.

Useful tables: `SkillLine` (each profession has a child line: First Aid 129 -> 2942, and teaching items use the child), `SkillLineAbility` (recipe, skill thresholds), `SpellName`, `SpellReagents`, `TradeSkillCategory`, `ItemSparse` (names, required skill and reputation), and `ItemEffect` + `ItemXItemEffect` (`TriggerType` 6 = item teaches the spell).

Raw recipe counts include deprecated and unused entries (for example "Deprecated Recipe: ..."), which must be filtered out.

Every source entry must record where it came from and for which build. Show unknown sources as unknown: never guess.

## Tooling

Python 3.15 (standard library only), Git Bash (with `gawk`), PowerShell 5.1 and the .NET 6 SDK are installed. Node.js is not. The existing scripts use Bash and gawk; new ones may use Python where it is clearer. Ask before adding a dependency.

## Measurements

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
