# Tasks

## 1. Script

- [x] 1.1 Rename `tools/list-incomplete.py` to `tools/write-professions.py`, and let it write `INCOMPLETE.md` and `HIDDEN.md` per profession. Verify: the entries of all new files together are the same as those of the two old files
- [x] 1.2 Write `CHANGELOG.md` per profession from the main one, and stop at an unknown heading. Verify with tests for a profession's entry, one under two professions, a version without headings, and a wrong heading
- [x] 1.3 Write the overview `professions/README.md` with numbers and links. Verify: a test compares the numbers with the fixtures, and every link leads to a file
- [x] 1.4 `--check` covers all written files. Verify: the test suite fails after a change to any of them

## 2. Changelog and tests

- [x] 2.1 Sort the 1.1.0 entry of `CHANGELOG.md` by profession. Verify: every line of the old entry is still there, and the release workflow's command still finds the whole entry
- [x] 2.2 Move the tests of one profession from `TESTING.md` to `professions/<slug>/TESTING.md`. Verify: the number of tests, ticked and open, is the same before and after
- [x] 2.3 Write tests for the professions that had none, with real recipes for each kind of source. Verify: every recipe named is in the addon's data, with the source that the test expects

## 3. Documents

- [x] 3.1 Remove `data/INCOMPLETE.md` and `data/HIDDEN.md`, and update every link and command in `README.md`, `CONTRIBUTING.md`, `RELEASING.md`, `CLAUDE.md` and the skills. Verify: a search finds the old names only in archived changes
- [x] 3.2 Move the decisions on single professions from `CLAUDE.md` to the specs, and describe the new structure there, with the rule to keep a profession's files up to date. Verify: each decision listed in `design.md` is in exactly one of the two places

## 4. Finish

- [x] 4.1 Run `tools/test.sh` and `openspec validate --specs`, and verify that `Formularium/` is unchanged
- [x] 4.2 The user looks through one profession's folder and spec, and says whether they help

## Workflow follow-up

- Archive the change, which puts the new specs in `openspec/specs/`.
