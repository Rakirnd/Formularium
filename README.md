# Formularium

A codex for professions in World of Warcraft: Forever. It shows the recipes your character has not learned, and where to get them, inside the game's own professions window.

**Status:** early development. First Aid only. 25 of its 30 recipes have a source, most of them not yet checked in game.

## What it does

- **Unlearned section** at the bottom of the recipe list. Click a recipe to see its materials and how many you have.
- **Search** in the game's own search box also finds unlearned recipes, by name, material or item level (`52`, `30-40`, `~35`).
- **Source field** below the materials: the item that teaches the recipe, and where your faction can get it.
- `/formularium` (or `/fm`) prints a summary of the data.

## How the data works

| Files | What they hold | Changed by |
|---|---|---|
| `data/professions.tsv` | Supported professions | hand |
| `data/recipes/` | Recipes from the game files | `build-recipes.sh` only |
| `data/review.tsv` | Whether doubtful recipes are included, and why | `review-recipe.sh` |
| `data/sources/` | Where recipes are obtained, and how we know | `add-source.sh`, `import-sources.py` after confirmation, or hand for corrections |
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

Needs Python 3 as well, to propose sources from [Danpiel's Forever Data](https://github.com/Danpiel/foreverdata):

```bash
python tools/import-sources.py first-aid --cross-check
```

With Claude Code, use the skills instead: `/update-recipes`, `/add-source`, `/import-sources` and `/check-coverage`.

## License

Copyright (C) 2026 Yearberry. Free software under the [GNU General Public License](LICENSE), version 3 or later. Data from others is credited in [NOTICE.md](NOTICE.md).

World of Warcraft and its content belong to Blizzard Entertainment. This project is not affiliated with Blizzard.
