# Proposal

## Why

What we know about a profession is spread over shared files: one list of 1564 lines for everything incomplete, one for hidden recipes, one test list sorted by version, one changelog, and decisions in `CLAUDE.md`. The user wants to be able to work on one profession at a time, without searching through the other eleven.

## What Changes

- Each profession gets **a folder of its own**, `professions/<profession>/`, with the same four files:

  | File | What it holds | Written by |
  |---|---|---|
  | `INCOMPLETE.md` | What is missing or doubtful | script |
  | `HIDDEN.md` | Recipes hidden from the addon, and why | script |
  | `CHANGELOG.md` | The changes of this profession, by version | script, from the main changelog |
  | `TESTING.md` | What to test in game for this profession | hand |

- `professions/README.md` is the **overview**: one row per profession with its numbers (recipes, without a source, hidden, open tests) and links to its files, data and spec. A script writes it.
- Each profession gets **a spec of its own**, `openspec/specs/profession-<profession>/`, with what is special about it. What all professions share stays in the shared specs and is not copied.
- The main `CHANGELOG.md` stays the text of each release, but is **sorted by profession** within a version. Changes that concern all come first, under "All professions". The entry for 1.1.0 is sorted this way too, without changing what it says.
- The main `TESTING.md` keeps only the tests that concern the whole addon. Tests of one profession move to its folder, with their ticks and results.
- Decisions in `CLAUDE.md` about a single profession move to its spec.
- **BREAKING** (for links only): `data/INCOMPLETE.md` and `data/HIDDEN.md` are replaced by the new files. Every link in the project is updated.
- The outdated requirement "Supported professions", which names only First Aid, Cooking and Fishing, is removed. "Every profession with recipes" already covers it.

Not in this change:

- The data itself. `data/recipes/`, `data/sources/` and `Formularium/Data/` already have one file per profession. Tables that professions share, such as trainers and reviews, stay as they are.
- The addon. Nothing changes in game, so there is no new version.

## Capabilities

### New Capabilities

- `profession-records`: the folder, overview and files that each profession has.
- `profession-first-aid`, `profession-cooking`, `profession-fishing`, `profession-alchemy`, `profession-blacksmithing`, `profession-enchanting`, `profession-engineering`, `profession-herbalism`, `profession-leatherworking`, `profession-mining`, `profession-skinning`, `profession-tailoring`: what is special about each.

### Modified Capabilities

- `recipe-data`: where hidden recipes, and recipes without known trainers, are listed.
- `recipe-sources`: one list of incomplete records for each profession, instead of one for all.
- `unlearned-recipes`: the rule about choosing an item to enchant moves to `profession-enchanting`, and the outdated requirement is removed.

## Impact

- **Scripts:** `tools/list-incomplete.py` becomes `tools/write-professions.py`, and writes the new files. `tools/test.sh` checks that they are up to date.
- **Documents:** `README.md`, `CONTRIBUTING.md`, `RELEASING.md`, `CLAUDE.md`, and the skills that name the old files.
- **Release:** the GitHub workflow and `tools/package.py` read the main changelog by version, and keep working.
- **APIs, secret values, combat, CPU and memory:** none. No file that the game loads is changed.
- **Testing in game:** not needed. The data files of the addon must stay the same, byte for byte.
