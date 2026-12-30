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
   - On a conflict, our recorded source stays unless the user says otherwise.
3. **Mark what the user confirmed** in `.cache/import/<profession>.tsv`: `yes` under `accept`, and the faction. For a long list that the user accepts as a whole, `--accept-hints` does this for every line, and marks an unknown faction as assumed Both. First check for vendors marked Both inside one faction's capital city. Lines without a yes are kept in `data/open/`. Then:
   ```bash
   python tools/import-sources.py <profession> --record
   bash tools/generate-lua.sh <profession>
   python tools/list-incomplete.py
   bash tools/check-coverage.sh <profession>
   bash tools/test.sh
   ```
4. **Give the user the `lead` lines** as things to check in game or look up. Never record a lead from ForeverDB alone. When the user has checked one, use `/add-source` with their evidence.
5. **Finish** with the new coverage per faction, and what is still missing.

Never import drop chances. Keep the credits in `NOTICE.md`, in both places. Commit only if the user asks.
