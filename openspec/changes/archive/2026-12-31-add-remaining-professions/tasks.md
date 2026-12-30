# Tasks

## 1. Tools

- [x] 1.1 Import objects, drops of many creatures and drops of a dungeon, with tests
- [x] 1.2 Record a proposal in one step, and compare the result with the existing Cooking data
- [x] 1.3 Decide on all undecided recipes at once, with tests

## 2. Data

- [x] 2.1 Build the nine catalogues and include the doubtful recipes
- [x] 2.2 Record the sources, generate the Lua data, and add it to the `.toc`
- [x] 2.3 Update `data/INCOMPLETE.md`, `README.md`, `CLAUDE.md`, `NOTICE.md` and the skills

## 3. Follow-up decisions by the user

- [x] 3.1 Hide the recipes that are probably not in the game (253, without Basic Campfire)
- [x] 3.3 Hide every recipe of the Season of Discovery group
- [x] 3.2 Keep only the data of the character's professions

- [x] 3.4 Free the rows when the window closes, and make each row smaller, after a reading of about 1.7 MB

- [x] 3.5 Find out why memory was 991 KB after reopening the window five times: Blizzard's own list, counted as ours

## 4. In-game test by the user

- [x] 4.1 Every profession the user's characters know: list, Source field and search
- [x] 4.2 No stutter when opening and searching the largest profession available
- [x] 4.3 Measure memory 20 seconds after login, with a window open and after closing it, and record them in `CLAUDE.md`
- [ ] 4.4 After learning a new profession, if possible: the message appears, and the list after `/reload` (not tested yet)
