# Tasks

## 1. Check first

- [ ] 1.1 In-game check by the user: a command that prints the skill and maximum skill of the open profession
- [x] 1.2 The user confirms, or not, how Artisan is learned in Cooking, First Aid and Fishing

## 2. Data

- [x] 2.1 `fill-gaps.py`: write `data/ranks.tsv`, the trainers of each rank, and the missing trainers of Fishing, Herbalism and Skinning
- [x] 2.2 `generate-lua.sh`: write `ranks` into each data file
- [x] 2.3 `list-incomplete.py`: list ranks whose source is missing or unconfirmed
- [x] 2.4 Tests for all of these

## 3. Addon

- [x] 3.1 Skills group with the missing ranks, first in the Unlearned section
- [x] 3.2 Own click on these rows, with the highlight of the selected one
- [x] 3.3 View of a rank: name, maximum skill, requirements, price, Source and pin
- [x] 3.4 Simpler view for books: icon with the game's tooltip, and Source with pin
- [x] 3.5 Keep the rank open when Blizzard refreshes the list, and hide it when a recipe is selected
- [x] 3.6 Find ranks by name in the search

## 4. Finish

- [x] 4.1 Update `README.md`, `CLAUDE.md` and `NOTICE.md`, and set the version to `0.5.0`
- [ ] 4.2 In-game test by the user: a profession with ranks missing and one without; switching between ranks and recipes; crafting afterwards; learning a rank with the window open; search; pins
  - Confirmed by the user on 2026-12-31: all but the next line
  - Not tested in game: looting with a rank open, learning a rank with the window open, pins of ranks in several places
- [x] 4.3 Measure memory and CPU with the window open and over a minute after closing, and record them in `CLAUDE.md`
