---
name: check-coverage
description: Report which Formularium recipes still lack a source. Use when the user asks what is missing, how complete the recipe data is, or which sources to look up next.
---

# Check coverage

1. Run from the repository root in Git Bash. Leave out the profession to check all:
   ```bash
   bash tools/check-coverage.sh [profession]
   ```
2. Give the user the counts per faction exactly as printed, then the recipes that need work:
   - **known**: at least one source is recorded.
   - **partial**: we know which item teaches it, but not where to get that item.
   - **unknown**: neither. This does **not** mean a trainer teaches it. Do not guess.
   - **Alliance only**, **Horde only**: the other faction has no recorded source. Some recipes may really be limited to one faction.
   - **undecided**: needs an include or exclude decision (see the `update-recipes` skill).
3. Suggest what to look up next, partial ones first, since the item name makes them easy to find. Record answers with the `add-source` skill.

This changes nothing.
