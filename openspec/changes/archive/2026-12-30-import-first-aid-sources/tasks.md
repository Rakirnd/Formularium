# Tasks

## 1. License and rules

- [x] 1.1 Confirm the license and the copyright name with the user
- [x] 1.2 Add `LICENSE` and `NOTICE.md`, in the repository root and in `Formularium/`, and name the license in `README.md` and the `.toc`
- [x] 1.3 Reword the "do not copy data from other addons" decision in `CLAUDE.md`, and add both datasets to its data source table

## 2. Import script

- [x] 2.1 Write `tools/import-sources.py`: fixed version, build and field checks, comparison, proposal list
- [x] 2.2 Look up zone names in the game's `UiMap` table
- [x] 2.3 Add the ForeverDB cross-check: faction hints, disagreements, leads
- [x] 2.4 Extend `tools/test.sh` with small test files: new, already recorded, excluded, wrong build, missing field, no faction, and matching license copies

## 3. First Aid sources

- [x] 3.1 Run the import and give the user the list to confirm, with factions
- [x] 3.2 Record the confirmed sources, generate the Lua data, and check coverage
- [x] 3.3 Give the user the leads for the 8 recipes that still have no source

## 4. Finish

- [x] 4.1 Add the `/import-sources` skill, and update `README.md`
- [x] 4.2 Set the version to `0.2.1`
- [x] 4.3 In-game test by the user: a vendor recipe with three sources and a recipe without a source look right, and memory (357 to 417 KB) is about the same as in 0.2.0. Not seen in game: trainer, drop and quest sources, and prices
