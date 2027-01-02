<img src="curseforge/logo.png" alt="A flask on an open book" width="140" align="right">

# Formularium

A codex for professions in World of Warcraft: Forever. It shows the recipes your character has not learned, and where to get them, inside the game's own professions window.

**Status:** see [CHANGELOG.md](CHANGELOG.md). All professions with recipes: Alchemy, Blacksmithing, Cooking, Enchanting, Engineering, First Aid, Fishing, Herbalism, Leatherworking, Mining, Skinning and Tailoring. Many sources are missing or not yet checked in game: see [the overview of professions](professions/README.md).

## What it does

- **Unlearned section** at the bottom of the recipe list. Click a recipe to see its materials and how many you have.
- **Skills** at the top of that section: the ranks you still lack, such as Expert Engineering, what they need and who teaches them.
- **Search** in the game's own search box also finds unlearned recipes, by name, material or item level (`52`, `30-40`, `~35`).
- **Source field** below the materials: the item that teaches the recipe, and where your faction can get it.
- **Map pin** next to each source whose place is known. Click it to see the place on the map. For a dungeon, the pin shows the entrance. For trainers and vendors, it shows the nearest one. The game does not allow this in combat.
- **Links:** hover over the plans, pattern or schematic that teaches a recipe, or over a price in a currency, to see its tooltip. Shift-click it to link it in chat.
- `/formularium` (or `/fm`) prints a summary of the data for your professions.
- Only the data of your character's professions stays in memory. After learning a new profession, type `/reload` once.

## Install

1. Download `Formularium-<version>.zip` from the [newest release](https://github.com/Rakirnd/Formularium/releases/latest) and open it.
2. Copy the `Formularium` folder into `World of Warcraft\_forever_\Interface\AddOns`.
3. Restart the game, open a profession and scroll down to **Unlearned**.

It works in World of Warcraft: Forever only.

## Help

Is a source wrong or missing, or does something not work? [Open an issue](https://github.com/Rakirnd/Formularium/issues/new/choose). See also [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md).

## How the data works

| Files | What they hold | Changed by |
|---|---|---|
| `data/professions.tsv` | Supported professions | hand |
| `data/recipes/` | Recipes from the game files | `build-recipes.sh` only |
| `data/maps.tsv` | The game's map ID of each zone | `build-recipes.sh` only |
| `data/factions.tsv` | Recipes that only one faction can learn | `build-recipes.sh` only |
| `data/entrances.tsv` | One entrance for each dungeon | `fill-gaps.py`, or by hand |
| `data/instances.tsv` | Dungeons and raids, and whether players can enter them yet | hand |
| `data/trainers.tsv` | Every trainer and where they are | `fill-gaps.py`, or by hand |
| `data/lessons.tsv` | Which trainers teach each recipe, by NPC ID | `fill-gaps.py`, or by hand |
| `data/drop-levels.tsv` | The levels of most creatures that drop a recipe, for widespread drops | `fill-gaps.py`, or by hand |
| `data/ranks.tsv` | How to learn Journeyman, Expert and Artisan in each profession | `fill-gaps.py`, or by hand |
| `data/specializations.tsv` | Which recipes need a specialization, such as Goblin Engineer | `fill-gaps.py`, or by hand |
| `data/reputations.tsv` | The reputation that a recipe needs, or one per vendor if they differ | `fill-gaps.py` adds missing ones, or hand |
| `data/specialization-sources.tsv` | Each specialization and where to learn it | hand |
| `data/review.tsv` | Whether doubtful recipes are included, and why | `review-recipe.sh`, and `hide-closed.py` for closed raids |
| `data/sources/` | Where recipes are obtained, and how we know | `add-source.sh`, `import-sources.py` after confirmation, or hand for corrections |
| `data/open/` | Sources found in a dataset but not accepted yet, if there are any | `import-sources.py` only |
| `professions/README.md` | **The overview of all professions**, with links to everything about each | `write-professions.py` only |
| `professions/<profession>/INCOMPLETE.md` | Everything that is still missing or doubtful | `write-professions.py` only |
| `professions/<profession>/HIDDEN.md` | Every recipe hidden from the addon, and why | `write-professions.py` only |
| `professions/<profession>/CHANGELOG.md` | The changes of this profession, by version | `write-professions.py` only, from `CHANGELOG.md` |
| `professions/<profession>/TESTING.md` | What to test in game | hand |
| `Formularium/Icons/` | The addon's own icons | `draw-icons.py` only |
| `Formularium/Data/` | **The readable overview**, and the data the addon loads | `generate-lua.sh` only |

Game tables come from [wago.tools](https://wago.tools). They describe recipes but not who teaches, sells or drops them, so sources are recorded separately, each with its origin, game build and date. An unknown source stays unknown.

## Updating after a patch

Needs Git Bash (with `gawk` and `curl`). Run from this folder with the new build number:

```bash
bash tools/fetch-db2.sh 1.60.1.71619
bash tools/build-recipes.sh 1.60.1.71619
bash tools/generate-lua.sh
bash tools/check-coverage.sh
python tools/write-professions.py
bash tools/test.sh
```

Needs Python 3 as well, to propose sources from [Danpiel's Forever Data](https://github.com/Danpiel/foreverdata):

```bash
python tools/import-sources.py first-aid --cross-check
```

With Claude Code, use the skills instead: `/update-recipes`, `/add-source`, `/import-sources` and `/check-coverage`.

## Releasing

The steps for CurseForge are in [RELEASING.md](RELEASING.md).

## License

Copyright (C) 2026 Yearberry. Free software under the [GNU General Public License](LICENSE), version 3 or later. Data from others is credited in [NOTICE.md](NOTICE.md).

World of Warcraft and its content belong to Blizzard Entertainment. This project is not affiliated with Blizzard.
