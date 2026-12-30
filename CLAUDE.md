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

- **We build our own knowledge base.** Do not copy data from other addons, even where the license allows it.
- **We build skills for updating it**, so that a game patch means running a skill, not hand editing.
- Forever only.
- **Sources are faction-specific.** Every source says Alliance, Horde or Both, and the addon shows only those the player's faction can use.
- Sources come from game files plus an in-game collector. Wowhead is only for facts the user looks up.
- First Aid (skill line 129) is the first profession.

## Versioning

Use [Semantic Versioning](https://semver.org) (`MAJOR.MINOR.PATCH`) with git tags.

- **`1.0.0` is set only when and if the user publishes the addon.** Until then, every version is `0.x.y`.
- While on `0.x.y`: raise MINOR for a new feature or a breaking change (such as a new SavedVariables format), and PATCH for fixes and data updates.
- From `1.0.0`: MAJOR for breaking changes, MINOR for new features, PATCH for fixes and data updates.
- The version lives in `## Version` in `Formularium/Formularium.toc`. The matching git tag is `v` plus that version, for example `v0.1.0`.
- A released version never changes. Fixes get a new version.

## Findings (build 1.60.1.71619, 2026-12-30)

- Blizzard's shared code can show an Unlearned group, but Forever switches it off (`Professions.GetDefaultShowUnlearned` in `Blizzard_ProfessionsTemplates/Camelot/`). Switching it on in game showed nothing (tested by the user), so the list must come from our data.
- `GetAllRecipeIDs` is not used anywhere in Forever's UI code. Do not assume it exists.
- `C_TradeSkillUI.GetRecipeInfo` works in game for unlearned recipes and reports `learned` correctly (tested: 17573 unlearned = false, 11464 known = true).
- **Blizzard's recipe view can be reused for unlearned recipes.** With a profession page open, `ProfessionsFrame.CraftingPage:SelectRecipe(recipeInfo, true)` showed unlearned recipe 17573 on the right (confirmed by the user). Materials show owned/needed counts, and there is no Create button. It only shows while the crafting page is visible: a run with that page hidden printed `false false` and showed nothing, which probably explains the earlier failed attempts. The UI must open the page first.
- Blizzard's own "source" line did not appear for that recipe, so Forever seems to have no source text for it. Our Source field needs our own data.
- The recipe list on the left keeps its old highlight when a recipe is opened this way. Our list must handle the selection.

## Data sources

| Source | Gives | Access |
|---|---|---|
| wago.tools DB2 exports | Recipes, reagents, skill levels, categories, and which item teaches a recipe | Automated use allowed for `/db2/{table}/csv?build=<full version>` and `/api/`. Read `https://wago.tools/llms.txt` first. Pin the exact build, and reuse downloads. |
| The running game | Trainers, vendors, prices, loot, as seen by the player | A development-only collector, read from SavedVariables |
| Wowhead, WoWDB | Trainers, vendors, drops, quests | **No automated access by Claude**: both sites' `robots.txt` block Anthropic's crawlers. Do not fetch them, and do not get around this with another tool, user agent or script. The user can look things up and supply facts. |

Game files do **not** contain which NPC sells, teaches or drops something. That is server-side.

Useful tables: `SkillLine` (each profession has a child line: First Aid 129 -> 2942, and teaching items use the child), `SkillLineAbility` (recipe, skill thresholds), `SpellName`, `SpellReagents`, `TradeSkillCategory`, `ItemSparse` (names, required skill and reputation), and `ItemEffect` + `ItemXItemEffect` (`TriggerType` 6 = item teaches the spell).

Raw recipe counts include deprecated and unused entries (for example "Deprecated Recipe: ..."), which must be filtered out.

Every source entry must record where it came from and for which build. Show unknown sources as unknown: never guess.

## Tooling

Python and Node.js are not installed. Git Bash (with `gawk`), PowerShell 5.1 and the .NET 6 SDK are. Ask before adding a dependency.

## Measurements

Taken in game by the user on 2026-12-30, build 1.60.1.71619, First Aid data only. Compare new features against these.

| When | Memory | CPU (recent average) |
|---|---|---|
| After login | 7.1 KB | 0 ms |
| About 10 s after `/formularium` | 25.1 KB | 0 ms |
| After a forced `collectgarbage()` | 7.7 KB | not measured |

So the data built on demand is freed again when nothing keeps it.
