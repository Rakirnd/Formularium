# Tasks

## 1. Check first

- [ ] 1.1 In-game test by the user: a short command that prints the player's position in the world, in a city and outside

## 2. Data

- [x] 2.1 `fill-gaps.py`: write `data/lessons.tsv`, and keep trainers that come from the user, with `ask` lines
- [x] 2.2 `generate-lua.sh`: write `trainers`, `teachers` and the zones they need, and stop on an unknown trainer or zone
- [x] 2.3 `list-incomplete.py`: list trainer sources without known teachers, or with teachers for one faction only
- [x] 2.4 Tests for all of these
- [x] 2.5 Let `/add-source` correct a trainer and who teaches a recipe

## 3. Addon

- [x] 3.1 Accept sources without `faction`, and list trainers with a place among the sources with a location
- [x] 3.2 Find the nearest suitable trainer on hover and click
- [x] 3.3 Use the entrance for trainers inside dungeons
- [x] 3.4 Tooltip with up to five trainers and "N more"

## 4. Finish

- [x] 4.1 Update `README.md`, `CLAUDE.md` and `NOTICE.md`, and set the version to `0.5.0`
- [ ] 4.2 In-game test by the user: nearest trainer in a city, in the wild, on the other continent and inside a dungeon; a recipe with few trainers; a recipe without known teachers; in combat
  - Confirmed by the user on 2026-12-31: in combat
  - Not tested one by one in game: the rest. The user's impression was that the pins work decently
- [x] 4.3 Measure memory and CPU after login, with the window open, and over a minute after closing, and record them in `CLAUDE.md`
