# Tasks

## 1. Check first

- [ ] 1.1 In-game check by the user, on a character with a specialization: a command that prints which of the ten spells are known
  - Done on a character without one (2026-12-31): the names are right, and all are false
- [x] 1.2 The user confirms the quests in `design.md`, and says where the three Masters are learned
- [x] 1.3 The user decides on Goblin Rocket Boots and Goblin Mining Helmet, or leaves them as they are

## 2. Data

- [x] 2.1 `fill-gaps.py`: write `data/specializations.tsv` from `ItemSparse` and the trainers' `need`, keep the user's rows, and print doubtful cases
- [x] 2.2 `data/specialization-sources.tsv` with the confirmed sources
- [x] 2.3 `generate-lua.sh`: write `specializations` into the data files, and stop on a recipe that is not in the catalogue
- [x] 2.4 `list-incomplete.py`: list specializations without a source
- [x] 2.5 Tests for all of these

## 3. Addon

- [x] 3.1 Work out which specializations are open to the character, and leave out the recipes of the others
- [x] 3.2 Groups between Skills and the categories, titled by the game
- [x] 3.3 Rows for the open specializations in the Skills group, with the view, source and pin of a rank
- [x] 3.4 Make the known specializations part of the list's key

## 4. Finish

- [x] 4.1 Update `README.md`, `CLAUDE.md`, `NOTICE.md` and the skills that name the data files, and set the version to `0.6.0`
- [ ] 4.2 In-game test by the user: with and without a specialization, the rows in Skills with their pins, count, collapsing, search, learning a recipe, and a profession without specializations
  - Without a specialization (2026-12-31): the user says that the groups, the rows in Skills and the pins look right, without errors. Not tested: a character with a specialization, so hiding the others (see 1.1)
- [x] 4.3 Measure memory and CPU with the window open and 90 seconds after closing, and record them in `CLAUDE.md`
