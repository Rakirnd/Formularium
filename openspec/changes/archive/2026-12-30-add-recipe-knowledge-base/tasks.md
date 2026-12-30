# Tasks

## 1. Project setup

- [x] 1.1 Add `.gitignore` (`.cache/`) and the `data/`, `tools/` and `Formularium/Data/` folders; verify `git status` does not list `.cache/`
- [x] 1.2 Add a small test runner `tools/test.sh` with fixture tables in `tools/fixtures/`; verify it runs and reports a pass and a deliberate failure correctly

## 2. Recipe catalogue

- [x] 2.1 Write `fetch-db2.sh` with a pinned build, download reuse and header checks; verify that 1.60.1.71619 downloads, a second run downloads nothing, and a made-up build fails without leaving files
- [x] 2.2 Write `build-recipes.sh`; verify fixture tests cover quoted fields, reordered columns, rank spells and a missing column
- [x] 2.3 Add the review rules and `data/review.tsv`; verify Crystal Infused Bandage (30021) is flagged and a stored decision is respected
- [x] 2.4 Add the change report and safe writes; verify fixture tests for added, removed, changed, no change, and a failure that leaves files untouched
- [x] 2.5 Build First Aid for 1.60.1.71619; verify 32 candidates, and that Mageweave Bandage and Heavy Linen Bandage match the spec scenarios
- [x] 2.6 Go through the First Aid list with the user and record decisions; verify no recipe is left undecided

## 3. Recipe sources

- [x] 3.1 Define `data/sources/first-aid.tsv` and write `add-source.sh`; verify tests accept a valid entry and reject a missing origin, unknown recipe, bad type, bad coordinates and a duplicate
- [x] 3.2 Write `check-coverage.sh`; verify tests for known, partial and unknown, and that First Aid starts with none known
- [x] 3.3 Report sources whose recipe has disappeared; verify with a fixture that the source file is unchanged

## 4. Addon data

- [x] 4.1 Write `generate-lua.sh`; verify the output is identical on a second run, escapes quotes, and holds every accepted First Aid recipe, inside a loader function that builds the data only when called
- [x] 4.2 Add a minimal `Formularium.toc` and `Core.lua` that load the data and print the recipe count and build on `/formularium`; verify the TOC lists existing files only
- [x] 4.3 With the user's permission, link the addon into the game folder; verify the user sees the correct count in game with no Lua errors, and record memory after login and after `/formularium`, plus idle CPU

## 5. Skills

- [x] 5.1 Write the `update-recipes` skill; verify by following it for the current build and getting "no changes"
- [x] 5.2 Write the `add-source` skill; verify by recording one real source supplied by the user
- [x] 5.3 Write the `check-coverage` skill; verify its report matches the script output
- [x] 5.4 Document the data files and the update routine in `README.md`; verify every command in it runs as written

## 6. Integration check

- [x] 6.1 Delete `.cache/`, run the whole routine from download to Lua, and verify the data files are unchanged in git and all tests pass
