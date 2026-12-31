# Design

## Context

Counted on 2026-12-31, build 1.60.1.71619, ForeverDB commit `818581c`.

| Profession | Trainers | Unnamed trainer sources | Teachers unknown | Different groups of teachers |
|---|---|---|---|---|
| First Aid | 15 | 11 | 1 | 2 |
| Cooking | 17 | 9 | 1 | 2 |
| Alchemy | 25 | 35 | 4 | 5 |
| Blacksmithing | 27 | 86 | 9 | 6 |
| Enchanting | 18 | 52 | 0 | 4 |
| Engineering | 23 | 58 | 0 | 6 |
| Leatherworking | 31 | 72 | 12 | 6 |
| Mining | 13 | 12 | 3 | 1 |
| Tailoring | 27 | 82 | 4 | 5 |

- Fishing, Herbalism and Skinning have one trainer source each, already named.
- One faction has at most 14 trainers for a recipe.
- 15 recipes are only taught by Horde trainers according to ForeverDB, but our sources say "Both". This may be a gap in the data.
- 199 trainers: 94 Alliance, 90 Horde, 15 for both. Two are inside dungeons and have no coordinates: Annora in Uldaman, one of the few who teach 25 Enchanting recipes, and Henry Stern in Razorfen Downs. One is recorded on the continent map "Kalimdor", which may not accept pins.

## Goals / Non-Goals

**Goals:** one click to a trainer who really teaches the recipe; no cost while unused; small data.

**Non-Goals:** a choice between trainers, routes, profession ranks.

## Decisions

### The nearest trainer, not a menu
Players nearly always want the closest one. A menu would add a click every time. The tooltip shows the others, so nothing is hidden.
*Alternatives:* one per city (often not the closest, and in 139 of 751 combinations of recipe and faction no trainer is in a capital); a menu on right-click (can be added later without changing the data).

### Who teaches what is recorded per recipe, stored per group
`data/lessons.tsv` holds the recipe ID and the IDs of its trainers. The addon's data has one list of trainers per profession and one list of groups (37 in all), and a trainer source only names its group:

```lua
trainers = { [1386] = { "Rogvar", "Swamp of Sorrows", 48.4, 55.6, "Horde" }, ... },
teachers = { { 1386, 7948, ... }, ... },
{ type = "trainer", teachers = 2, price = 450, requires = "Alchemy 90" }
```

(The names and numbers are examples.) A source with `teachers` has no `faction`, because each trainer has its own. That keeps it at four fields: with a fifth, Lua would double the space for the fields of every such source.

### Distance
On hover or click, the player's place and each trainer's place are turned into world coordinates with `GetWorldPosFromMapPos`, which also returns the continent. Trainers on the player's continent come first, by straight-line distance. The rest follow in the order of the data, where capital cities come first. That order alone is used where the game gives no position, as may happen in dungeons.
Nothing is worked out while the recipe is only being looked at, and nothing is kept after the tooltip closes. A click works it out again, because the player may have moved.

### Faction
Only trainers of the player's faction and neutral ones count. If none are left, as with the 15 recipes above on the Alliance side, the source is shown as today, without a pin. Our "Both" is not changed on that evidence alone; the recipes are noted in `data/INCOMPLETE.md`.

### Trainers in dungeons
They count with the place of the dungeon's entrance, as drops already do. The tooltip names the dungeon as their zone.

### Trainers from the user
`fill-gaps.py` now rewrites `data/trainers.tsv` in full. It will keep every row whose origin names the user, and print an `ask` line where ForeverDB differs.

## Risks / Trade-offs

- **Straight-line distance ignores mountains and flight paths** → the tooltip shows the next ones too.
- **ForeverDB may be wrong about who teaches a recipe** → marked as not checked in game, and corrected with `/add-source`.
- **The nearest trainer changes while the player moves** → worked out at each hover and click.

## Open Questions

- Do the three map functions give correct places in capital cities, in the new zones and on both continents? Task 1.1 answers this.
