# Design

## Context

See proposal.md for motivation. Constraints that shape the approach:

- Game files (DB2 tables) describe recipes fully but do not say which NPC teaches, sells or drops anything.
- Python and Node.js are not installed. Git Bash with `gawk` is, and a trial over all needed tables took about one second.
- wago.tools allows table exports for a pinned build and asks clients to reuse downloads.
- The addon folder must contain only what the game needs.

## Goals / Non-Goals

**Goals:** one command per job, plain-text data that reads well in a git diff, and a pipeline that needs only configuration to take on another profession.

**Non-Goals:** the format for collected in-game data, and any UI.

## Decisions

### 1. Four layers, each with one owner

| Layer | Location | Written by |
|---|---|---|
| Raw tables | `.cache/db2/<build>/` (ignored by git) | download script |
| Catalogue | `data/recipes/<profession>.tsv` | build script only |
| Judgement | `data/sources/<profession>.tsv`, `data/review.tsv` | `add-source` and review decisions |
| Addon data | `Formularium/Data/<Profession>.lua` | generator only |

Machine-made facts and human-made knowledge never share a file, so an update cannot overwrite a source. *Alternative:* one combined file per profession. Rejected because every update would become a merge.

### 2. Tab-separated files
They need no parser beyond `gawk`, sort stably, and show one changed line per changed recipe. *Alternative:* JSON. Rejected because no JSON tool is installed.

### 3. Bash and gawk scripts in `tools/`
- `fetch-db2.sh <build>`: download the tables and check their headers.
- `build-recipes.sh <build> [profession]`: catalogue plus change report.
- `add-source.sh`: check and append one source.
- `generate-lua.sh`: catalogue and sources to Lua.
- `check-coverage.sh [profession]`: coverage report.
- `review-recipe.sh`: record an include or exclude decision.

Tables are read by column name, never position, because columns move between builds. CSV fields may be quoted and contain commas. *Alternative:* a .NET tool. Rejected as heavier than needed.

### 4. How a recipe is recognised
A row in `SkillLineAbility` for the profession's skill line whose spell has reagents in `SpellReagents`. This gives 32 First Aid candidates and drops the rank spells.

`SkillLine` supplies child lines: teaching items point at First Aid's child line 2942, not 129, so both count.

Joins: names from `SpellName`; crafted item from `SpellEffect` (effects 24 and 288); category from `TradeSkillCategory`; teaching items from `ItemEffect` (`TriggerType` 6) through `ItemXItemEffect`; item names and skill requirements from `ItemSparse`.

Skill thresholds are stored as the raw low and high values. `MinSkillLineRank` is 1 for every First Aid recipe, so it is not the skill needed to learn. That comes from the teaching item, or from the source.

### 5. Review rules
A recipe is flagged when its name or teaching item's name is empty or contains "Deprecated", "Test", "OLD" or "PROTOTYPE", or when it has no crafted item outside Enchanting. `data/review.tsv` stores the decision (`include` or `exclude`), reason and date.

### 6. Safe writes
Scripts write to a temporary file, check it, then replace the target. A failed step leaves earlier output in place.

### 7. Lua data shape
Each file registers a function that builds its data. The function runs the first time that profession is needed, so other professions cost almost nothing (see Performance in the workspace `CLAUDE.md`). No globals are created:

```lua
local _, ns = ...
ns.DataLoaders = ns.DataLoaders or {}
ns.DataLoaders[129] = function()
    return { build = "1.60.1.71619", recipes = { [10840] = { ... } } }
end
```

The file is also the readable view of the knowledge base: names, reagents and source status are written as comments, which the game discards on load. *Alternative:* XML, as the user suggested. Rejected because addons can only load XML that describes UI, not data.

*Alternative:* one load-on-demand addon per profession. Lighter still, but it adds a folder per profession. Reconsider if measurements show the data matters.

Recipes and items are IDs only. NPC and zone names are stored in English, with IDs where known so that they can be localized later.

### 8. Skills are thin
Each skill in `.claude/skills/` says when to use it, which script to run, how to read the report, and what to ask the user. Logic stays in scripts so results do not depend on the model. `add-source` never fetches Wowhead or WoWDB: the user supplies the fact and says where they saw it.

## Risks / Trade-offs

- [wago.tools is down or changes] → Builds stay cached, and header checks fail loudly.
- [Unused recipes slip through the review rules] → The user reviews the full First Aid list once. Later updates report every addition.
- [Sources go stale after a patch] → Each records its build, so old entries can be found.
- [Many sources start as unknown] → Accepted. The collector change fills them in, and the addon will show "unknown" honestly.
- [Blizzard's recipe view only shows while the crafting page is visible] → Does not affect this change. The UI change must open that page first.
