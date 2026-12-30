# Tasks

## 1. Check Fishing first

- [x] 1.1 In-game check by the user: does the Fishing window open and show a recipe list? Yes
- [x] 1.2 If not, take Fishing out of this change and record why in `CLAUDE.md` (not needed)

## 2. Tools

- [x] 2.1 Mark "SEASON OF DISCOVERY" recipes as doubtful, with a test
- [x] 2.2 Import script: summary by faction, `--accept-hints`, and the cross-check without the main dataset, with tests

## 3. Cooking

- [x] 3.1 Add the profession, build the catalogue, and include the 11 doubtful recipes, listed as not confirmed
- [x] 3.2 Record all 186 sources, accepted as a whole by the user, with an unknown faction recorded as Both
- [x] 3.3 Generate the Lua data and add it to the `.toc`

## 4. Fishing

- [x] 4.1 Add the profession, build the catalogue, and generate the data
- [x] 4.2 List its missing sources as incomplete

## 5. Finish

- [x] 5.1 Update `README.md` and `CLAUDE.md`, and set the version to `0.3.0`
- [x] 5.2 In-game test by the user: both windows, search, Source field, switching professions, `/fm`, and that First Aid still works
- [x] 5.3 Measure memory after login, with a window open and after closing it, and record it in `CLAUDE.md` (CPU was not measured)
- [ ] 5.4 Give the user the leads for Cooking recipes without a source (later: `python tools/import-sources.py cooking --cross-check`)
- [x] 5.5 Write `data/INCOMPLETE.md` with a script, and check in the tests that it is up to date
