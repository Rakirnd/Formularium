# Design

## Context

Found on 2026-12-30 by running the existing tools on a scratch copy, build 1.60.1.71619:

| | Cooking | Fishing |
|---|---|---|
| Skill line (parent, child) | 185, 2939 | 356, 2943 |
| Recipes in the game files | 133 | 3 |
| Doubtful | 11 | 0 |
| In Danpiel's data | 130 recipes, 101 with a source | Not included |
| Proposed sources | 129 vendors, 29 quests, 16 drops, 9 trainer, 3 automatic | None |
| Leads from ForeverDB | 20 of the 32 recipes without a source, 2 of them doubtful | All 3 |

**Doubtful Cooking recipes**
- Season of Discovery group: Darkclaw Bisque, Smoked Redgill, Prowler Steak, Filet o' Flank, Sunrise Omelette, Specklefin Feast, Grand Lobster Banquet. No dataset gives a confirmed source for them.
- Basic Campfire: makes no item.
- Herb Baked Egg, Cleansing Stew, Critter Cookie: the item that teaches them looks unused.

If all 11 are excluded except Herb Baked Egg, which has a source, Cooking has 123 recipes, 22 of them without a source.

**Fishing leads, unconfirmed**
- Fish Bowl: taught by trainer 3332.
- Fishing Rack: its blueprint drops from Gelihast.
- Fishing Hut: its blueprint drops from Jammal'an the Prophet.

## Goals / Non-Goals

**Goals:** both professions work like First Aid; no wrong or unusable recipe is shown; the review stays short enough to do properly.

**Non-Goals:** complete sources from the start. Unknown ones say so.

## Decisions

### Fishing window first
Blizzard's code treats Fishing as a gathering profession. We do not know whether its window has a recipe list, or whether it opens when the character knows no Fishing recipe. The user checks this before any Fishing work. If there is no list, Fishing is left out of this change and the reason is written down.

### Season of Discovery is a reason for doubt
The catalogue build marks a recipe as doubtful when its category name is "SEASON OF DISCOVERY". It stays the user's decision: nothing is excluded automatically.
*Alternative:* leaving them out silently, which would hide recipes if Blizzard ever uses that group.

### Reviewing 174 factions
Of the 186 sources, 174 have no faction in Danpiel's data. For 153 of them there is a hint, from ForeverDB for vendors and from the quest itself for quests. The other 21 are mostly drops.
- The script prints one summary per faction, with vendors grouped by name, so each vendor is judged once and not per recipe.
- The user confirms the summary and names exceptions. `--accept-hints` then fills in the hinted factions. Lines without a hint become Both, marked as assumed.
- Entries keep the origin "approved by the user, not checked in game".

### Incomplete data is included and listed
The user decided not to wait for uncertain data. The 11 doubtful recipes are included, each with a recorded reason. The user also decided that an unknown faction becomes Both. The 21 Cooking sources this affects are marked as assumed. `tools/list-incomplete.py` writes `data/INCOMPLETE.md` from the data files, and a test fails when the file is out of date.

The user accepted the import as a whole instead of confirming a summary. These sources are marked "accepted in bulk, not reviewed one by one or checked in game". Three holiday vendors hinted as Both stand inside a capital city and got that city's faction.

### Cross-check without the main dataset
For a profession Danpiel does not have, the script says so and, with `--cross-check`, still lists ForeverDB's leads. It proposes nothing.

### Data files
One Lua file per profession, as now. Only the open profession's data is built. `/fm` builds each in turn and keeps none.

## Risks / Trade-offs

- **Most sources are not checked in game** → origin says so, and wrong ones are corrected one at a time.
- **Confirming many factions at once hides mistakes** → grouping by vendor makes the list short, and vendors the hints disagree on are shown apart.
- **Memory grows with Cooking** → measured before release. If it is much more than expected, sources are stored more compactly.
- **Fishing may not work in the window** → checked first, and removable on its own.

## Open Questions

- Does the Fishing window show a recipe list? Yes, confirmed by the user.
- Which of the 11 doubtful Cooking recipes exist in the game? They are included and listed until someone knows.
