# Formularium

A codex for professions in World of Warcraft: Forever. It will show the recipes your character has not learned, and where to get them.

**Status:** early development. The addon holds First Aid data and one command, `/formularium` (or `/fm`), which prints a summary of it.

## How the data works

| Files | What they hold | Changed by |
|---|---|---|
| `data/professions.tsv` | Supported professions | hand |
| `data/recipes/` | Recipes from the game files | `build-recipes.sh` only |
| `data/review.tsv` | Whether doubtful recipes are included, and why | `review-recipe.sh` |
| `data/sources/` | Where recipes are obtained, and how we know | `add-source.sh`, or hand for corrections |
| `Formularium/Data/` | **The readable overview**, and the data the addon loads | `generate-lua.sh` only |

Game tables come from [wago.tools](https://wago.tools). They describe recipes but not who teaches, sells or drops them, so sources are recorded separately, each with its origin, game build and date. An unknown source stays unknown.

## Updating after a patch

Needs Git Bash (with `gawk` and `curl`). Run from this folder with the new build number:

```bash
bash tools/fetch-db2.sh 1.60.1.71619
bash tools/build-recipes.sh 1.60.1.71619
bash tools/generate-lua.sh
bash tools/check-coverage.sh
bash tools/test.sh
```

With Claude Code, use the skills instead: `/update-recipes`, `/add-source` and `/check-coverage`.
