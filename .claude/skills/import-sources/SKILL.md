---
name: import-sources
description: Propose recipe sources for Formularium from Danpiel's Forever Data, compare them with ForeverDB, and record the ones the user confirms. Use when the user asks to import, fill in or refresh recipe sources for a profession, or after a patch.
---

# Import recipe sources

Run everything from the repository root in Git Bash. The profession must already have a catalogue (`/update-recipes`).

1. **Propose.** This saves nothing in `data/`:
   ```bash
   python tools/import-sources.py <profession> --cross-check
   ```
   - "The dataset is for build ...": the catalogue and the dataset do not match. To use a newer dataset, find its newest commit for our build, tell the user, and change `DATASET_COMMIT` in the script.
   - A missing field means the format changed. Fix the script and its tests, do not work around it.
2. **Show the user the list**: `new`, `conflict` and `disagree` lines, with the faction hints. Do not ask about missing factions: unknown means Both.
   - Hints come from ForeverDB or the quest data. They are not answers: the user decides.
   - `ask` lines are disagreements with data that came from the user. Never overwrite it: show the user both sides and let them decide. The same goes for `fill-gaps.py` below.
   - On a conflict, our recorded source stays unless the user says otherwise.
3. **Mark what the user confirmed** in `.cache/import/<profession>.tsv`: `yes` under `accept`, and the faction. For a long list that the user accepts as a whole, `--accept-hints` does this for every line, and marks an unknown faction as assumed Both. First check for vendors marked Both inside one faction's capital city. Lines without a yes are kept in `data/open/`. Then:
   ```bash
   python tools/import-sources.py <profession> --record
   bash tools/generate-lua.sh <profession>
   python tools/write-professions.py
   bash tools/check-coverage.sh <profession>
   bash tools/test.sh
   ```
4. **Fill the remaining gaps** from ForeverDB, for all professions at once. The user approved this on 2026-12-31. It never replaces a fact, and marks everything as not checked in game:
   ```bash
   python tools/fill-gaps.py            # shows what it would add
   python tools/fill-gaps.py --record   # then generate-lua.sh, write-professions.py and test.sh
   ```
   Look at the `compared` and `differs` lines first: many differences mean that the format changed. When the user corrects a record, use `/add-source` with their evidence.
5. **Finish** with the new coverage per faction, and what is still missing.

Never import drop chances. Keep the credits in `NOTICE.md`, in both places. Commit only if the user asks.
