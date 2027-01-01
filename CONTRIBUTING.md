# Contributing

The most useful help is **telling us where a recipe comes from**. [Open an issue](https://github.com/Rakirnd/Formularium/issues/new/choose) with the recipe and where you got it. [The overview of professions](professions/README.md) leads to what is missing or doubtful in each.

## Changing the code or data

Please open an issue before a larger change, so that no work is wasted.

- Do not edit `Formularium/Data/`, `data/recipes/` or the lists in `professions/` by hand: scripts write them. The table in [README.md](README.md#how-the-data-works) says which files are edited, and how.
- Every source needs an origin: seen in game, or a dataset whose license can be combined with the GPL. Do not copy from other addons or from websites such as Wowhead. An unknown source stays unknown.
- Give credit where credit is due, in [NOTICE.md](NOTICE.md).
- The addon is for World of Warcraft: Forever only, and should look like the game's own interface and use little memory and CPU.
- Run `bash tools/test.sh`, and say what you tested in game.

Contributions are shared under the project's license, the GNU General Public License, version 3 or later.
