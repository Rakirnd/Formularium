# Design

## Context

Checked in Blizzard's UI source for build 1.60.1.71619:

- `ProfessionsFrame.CraftingPage:Init(professionInfo)` rebuilds the recipe list each time it changes: on opening, searching, filtering, and after crafting or learning. It hands a fresh tree of rows to `RecipeList.ScrollBox`.
- Rows are plain tables. A row with `categoryInfo` is a header, and one with `recipeInfo` is a recipe. Clicking a recipe row already selects it, highlights it and opens it on the right.
- Names of unlearned recipes are already drawn in grey, and `recipeInfo.learned` is reliable (tested in game).
- If the open recipe is missing from the new list, `Init` keeps it on screen, without a highlight.
- `Blizzard_Professions` loads on demand, so it does not exist at login.

Tested in game by the user: the recipe view shows an unlearned recipe with material counts and no Create button.

## Goals / Non-Goals

**Goals:** look native, add little code, and cost nothing while the window is closed.

**Non-Goals:** replacing Blizzard's list or window, and anything listed as "not in this change" in the proposal.

## Decisions

### 1. Add rows to Blizzard's list
After each `Init`, add one "Unlearned" header to the list's row tree, with categories and recipes beneath it. Clicking, highlighting, scrolling and the recipe view then work without code of ours.

*Alternatives:* switching on the game's own Unlearned group, which showed nothing in game. Or a separate list of our own, as What's Training? does. That is more code and looks less native, but it is the **fallback** if decision 1 breaks crafting (see Risks).

### 2. Attach with `hooksecurefunc`, when the window first loads
`EventUtil.ContinueOnAddOnLoaded("Blizzard_Professions", ...)` installs hooks on `CraftingPage:Init` (list), `SchematicForm:Init` (Source field) and the page's `OnHide` (free the data). No Blizzard function is replaced. There are no timers and no `OnUpdate`.

The list hook runs after Blizzard has drawn its own, shorter list, so three things are lost on every refresh and must be brought back: the highlight of an open unlearned recipe, collapsed headers, and the scroll position. The user saw the last one in the first in-game test: the list jumped back up. Two more hooks supply the position: the list's `OnDataProviderReassigned` callback, which fires while the old position is still there, and `RecipeList:ProfessionChanged`, which Blizzard calls only when the list should start at the top.

*Alternative:* add the rows in `OnDataProviderReassigned`, before the list is drawn. Nothing would need restoring, but the rest of `Init` would then run on rows from an addon. After a recipe link is clicked, Blizzard opens the window right after `Init`, and the game can block that in combat.

`Init` can also return early and keep the old rows, so the hook must not add the section twice.

### 3. One top-level row
The header is the only row added at the top level. Blizzard sorts that level by `group`, then by `categoryInfo.uiOrder` and name, so the header needs all three, with a `group` higher than any of Blizzard's. Its `categoryID` must be unique, because the window remembers collapsed headers by that ID. The addon remembers the collapsed state of its own header, for the session.

Inside, categories come from `recipeInfo.categoryID` and `C_TradeSkillUI.GetCategoryInfo`, so their names are in the player's language. Categories and recipes are sorted the same way as Blizzard's: recipes by `maxTrivialLevel` and item level, highest first, then by name. The title uses the game's own text, `PROFESSIONS_CATEGORY_UNLEARNED`.

Each row added to a list on screen redraws the whole list, so the section is built in a separate tree and attached in one step.

The rows are built once and reused. The first measurement (user, 2026-12-30) showed 51.7 KB after login, then 4649 KB after clicking through recipes, and 501 KB after a forced garbage collection. Rebuilding the section on every refresh created much of that waste. Now it is built again only when the search text or skill level changes, a recipe is learned, or the window is reopened. Each refresh attaches the same rows, with one redraw instead of two. After that change (same user, forced collection each time): 48.7 KB after a reload, 223 KB after clicking every unlearned recipe once, 373 KB after three more rounds, 375 KB after another three, and 360 KB after closing. Changing recipes therefore keeps nothing. Closing the window freed little, because Blizzard keeps its list while hidden, with our rows in it. So our rows are now removed when the window closes. Memory that Blizzard's own code uses while handling our rows can also be counted as ours.

### 4. Matching the profession
Use `professionInfo.parentProfessionID`, then `professionID`, to find our data. The window reports First Aid's child line (2942), while our data uses 129.

### 5. Search
The game's search box passes the text to the game itself (`SetRecipeItemNameFilter`, `SetRecipeItemLevelFilter`), which returns the matching IDs through `GetFilteredRecipeIDs`. That list never holds unlearned recipes: tested by the user on 2026-12-30 on the Alchemy page, `SetShowUnlearned(true)` still gave 0 of them, although the character lacks at least Greater Arcane Elixir.

So the addon applies the same rules itself, to the text in Blizzard's own search box:

- **Name and material:** compare the text with the recipe name and the names of its materials (`GetRecipeSchematic`), as plain text, ignoring case (accented and Cyrillic letters included). Names are kept from the first search until the window closes. The game may not have downloaded a material name yet: the missing ones are requested once, and the section is searched again when they arrive.
- **Item level:** read the range in the same format as Blizzard's `OnRecipeListSearchTextChanged` ("35", "30-40", "~35" meaning 2 either way), and compare it with `recipeInfo.itemLevel`. Tested by the user on 2026-12-30: on this build the game itself ignores the level. With "51" or "52" in the box, `GetFilteredRecipeIDs` returned every learned recipe. The addon leaves Blizzard's part of the list alone and filters only its own section, so a number lists just the unlearned recipes of that level.

While there is text in the search box, Blizzard sends the list to the top on every refresh, not only when the text changes. The user noticed this on 2026-12-30, so the addon keeps the position while the text stays the same.

Search results always start expanded, so that no match is hidden. Collapsing a header during a search is not remembered. If the section has rows, the "no results" text is hidden.

### 6. Filters
The section is hidden when `GetOnlyShowMakeableRecipes`, `GetOnlyShowSkillUpRecipes` or `AreAnyInventorySlotsFiltered` is true, and when `Professions.InLocalCraftingMode()` is false.

### 7. Source field
One text block, created the first time it is needed and then reused, below the materials in the recipe view, with the same font and place as the "Reagents:" label. It shows the teaching item and up to three sources, with a tooltip for the full list when there are more. Prices use `GetMoneyString`. The game may deliver the name of the teaching item late: the text is then filled in through `Item:ContinueOnItemLoad`, unless another recipe has been opened meanwhile.

It is hidden for learned recipes, in the minimized window, and in other places that use the same recipe view.

### 8. Looking native
Use Blizzard's own list row templates, by way of its list, and its font objects (such as `GameFontNormal`, `GameFontHighlight`) and texts already translated by the game where they exist. Blizzard already hides the Create buttons when `recipeInfo.learned` is false (`ValidateControls`), so nothing needs hiding by us. The section starts expanded: it sits below everything else, so it takes no space from the player's own recipes.

### 9. Files
`Locale.lua` (texts), `Data.lua` (loading, freeing, faction check), `Search.lua` (matching), `UnlearnedList.lua`, `SourceField.lua`, and `Core.lua` (slash command). The faction check moves from `Core.lua` to `Data.lua`.

## Secrecy, combat and performance

- **Secrecy:** the documentation for the trade skill functions marks no return value as secret. Some used here (`GetCategoryInfo`, `GetOnlyShow...`) are undocumented, but Blizzard's own window uses them.
- **Combat:** only ordinary frames and list rows are involved. Test with the window open in combat.
- **CPU:** work happens only when Blizzard rebuilds its list. First Aid means 30 recipe lookups per rebuild. Measure it. If a later, larger profession makes it noticeable, cache the lookups while the window is open.
- **Memory:** one profession's data (about 18 KB for First Aid, measured) while the window is open, freed on close. The Source field's frame stays.

## Risks / Trade-offs

- [**Tested 2026-12-30: crafting works in and out of combat.** Rows added by an addon can "taint" Blizzard's code, so that the game blocks an action such as crafting] → No restriction is documented for `CraftRecipe`, but that is not proof. The **first task** is a small in-game test of crafting after opening an unlearned recipe. If it fails, switch to our own list (decision 1) and update this design before going on.
- [A patch changes the recipe list] → The hooks check that the frames and functions they need exist, and otherwise do nothing, leaving Blizzard's window as it was.
- [What's Training? shares the window] → Not tested. The user decided on 2026-12-30 that it does not matter.
- [Most First Aid recipes will say "Unknown" at first] → Accepted by the user. Sources can be added at any time.
