---
name: update-recipes
description: Refresh Formularium's recipe catalogue from the game files and report what changed. Use after a WoW Forever patch, or when the user asks to update, refresh or rebuild the recipe data.
---

# Update recipes

Run everything from the repository root in Git Bash.

1. **Find the build.** Use the one the user names. Otherwise read the installed one, and tell the user which you use:
   ```bash
   tr -d '\r' < "/d/Games/World of Warcraft/.build.info" | grep '|wowf$' | grep -oE '[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+' | tail -1
   ```
2. **Download, then rebuild.** Stop at the first error: a failed step changes nothing.
   ```bash
   bash tools/fetch-db2.sh <build>
   bash tools/build-recipes.sh <build>
   ```
   If the build is not available yet, say so and stop. Do not use another build in its place.
3. **Read the report** and summarise it for the user:
   - `added`, `removed`, `changed`: what the patch did.
   - `review`: looks unused. If the reason is the Season of Discovery group, exclude it: the user decided that for all of them. For the others: Ask the user whether to include or exclude it, giving the reason shown. Never decide for them. Record the answer:
     ```bash
     bash tools/review-recipe.sh <profession> <recipe id> <include|exclude> "<reason>"
     ```
     Several IDs can be given at once, separated by commas. `undecided` means all that are left. Start the reason with "Exists" if the user knows the recipe from the game: it is then no longer listed as not confirmed.
   - `orphan`: a recorded source whose recipe is gone. Report it. Do not delete it unless the user says so.
4. **Generate the addon data and test:**
   ```bash
   bash tools/generate-lua.sh
   python tools/write-professions.py
   bash tools/test.sh
   ```
5. **Finish** with the build, the counts, anything undecided, and the next step: `/reload` in game, then `/formularium`.

A missing column means the game's tables changed. Find the new column name in the downloaded CSV header and check a known recipe before editing `tools/tables.tsv` and `tools/lib/catalogue.awk`.

Never edit `data/recipes/` or `Formularium/Data/` by hand. Commit only if the user asks.
