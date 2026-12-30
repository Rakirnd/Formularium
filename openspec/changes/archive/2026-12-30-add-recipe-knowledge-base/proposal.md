# Proposal

## Why

Forever's client does not list unlearned recipes, so Formularium needs its own record of which recipes exist and where they come from. It must be easy to refresh after each game patch, or it will go out of date.

## What Changes

- Add a recipe catalogue generated from Forever's game files, starting with **First Aid** (32 candidate recipes in build 1.60.1.71619).
- Add a hand-reviewed record of where each recipe comes from, with evidence for every entry.
- Generate the Lua data file, and add a bare addon that loads it. Its only feature is a `/formularium` command that prints the recipe count and build, to prove the data works in game.
- Add three maintenance skills:
  - `update-recipes`: refresh the catalogue for a game build and report what changed.
  - `add-source`: record a source the user supplies, after checking it.
  - `check-coverage`: list recipes whose source is still unknown or incomplete.

Not in this change, each planned as its own later change:

- The professions window features (Unlearned section, recipe view, Source field, search).
- The in-game collector for trainers, vendors and drops, and its `import-collected` skill.
- Other professions.

## Capabilities

### New Capabilities

- `recipe-data`: the catalogue of recipes per profession, how it is built from game files, filtered, refreshed and delivered to the addon.
- `recipe-sources`: where recipes are obtained, the evidence behind each entry, and how gaps are reported.

### Modified Capabilities

None.

## Impact

- New folders: `data/` (reviewed data), `tools/` (scripts), `Formularium/Data/` (generated Lua), and three skills in `.claude/skills/`.
- External service: wago.tools table exports, which its `robots.txt` and `llms.txt` allow for automated use. Wowhead and WoWDB are not accessed.
- No new software to install. The scripts use Git Bash and `gawk`, already present.
- One link from the game's AddOns folder to this project, created only with the user's permission.
