# Tasks

## 1. Prove the approach

- [x] 1.1 With the user, run the search test from design decision 5; verify and record whether the game can return unlearned recipes, and choose the search method (result: it cannot, so the addon matches by itself)
- [x] 1.2 Add a minimal version that only inserts the Unlearned header and recipes for First Aid; verify every API and field used exists in the reference source for camelot
- [x] 1.3 In-game test by the user: open an unlearned recipe, then a learned one, and craft it, in and out of combat; verify there is no error or blocked action. If there is, stop and revise the design (result: crafting worked in and out of combat, no errors; tested 2026-12-30)

## 2. Unlearned section

- [x] 2.1 Split out `Locale.lua` and `Data.lua` (load, free, faction check) and update the TOC; verify `/fm` prints the same line as before
- [x] 2.2 Complete the section: count in the title, categories, sorting, no section when nothing is missing or there is no data; verify against the spec scenarios in game
- [x] 2.3 Keep the open recipe highlighted, and the section's collapsed state, when the list refreshes; verify by crafting with an unlearned recipe selected and with the section collapsed
- [x] 2.4 Hide the section for active filters and linked professions; verify with each filter and one linked profession

## 3. Search

- [x] 3.1 Include unlearned recipes in search by name, material and item level, and handle the "no results" text; verify each kind with text matching only learned, only unlearned, both, and nothing

## 4. Source field

- [x] 4.1 Add the field with source lines, teaching item, faction check and "Unknown"; verify Mageweave Bandage, a recipe with only a teaching item, and one with nothing recorded
- [x] 4.2 Add the limit of three lines and the tooltip; verify with temporary test data that is removed afterwards
- [x] 4.3 Hide the field for learned recipes and in the minimized window; verify by switching between recipes

## 5. Finish

- [x] 5.1 In-game test by the user: no crafting button on unlearned recipes, looks native with nothing of Blizzard's moved, fresh login, `/reload`, in combat, learning a recipe with the window open, and other professions unchanged. Not tested with What's Training?: the user does not need it
- [x] 5.2 Measure memory and CPU after login, with the window open, and after closing it; record them in `CLAUDE.md` next to the 0.1.0 numbers
- [x] 5.3 Set version `0.2.0`, update `README.md`, and run `tools/test.sh`; verify the TOC lists only existing files
