# Design

## Context

Build 1.60.1.71619, Danpiel's Forever Data at commit 690479d.

Before hiding any recipe:

| Profession | Recipes | With a source | Sources |
|---|---|---|---|
| Alchemy | 197 | 117 | 178 |
| Blacksmithing | 507 | 304 | 427 |
| Enchanting | 263 | 156 | 237 |
| Engineering | 276 | 155 | 218 |
| Herbalism | 3 | 0 | 0 |
| Leatherworking | 594 | 385 | 582 |
| Mining | 18 | 15 | 15 |
| Skinning | 3 | 0 | 0 |
| Tailoring | 472 | 310 | 460 |

## Goals / Non-Goals

**Goals:** every profession with recipes works like First Aid, and gaps are listed.

**Non-Goals:** complete or checked sources.

## Decisions

### Same rules as for Cooking
The user's earlier decisions apply: doubtful recipes are included and listed, and an unknown faction becomes Both and is marked as assumed.

### Hiding what probably does not exist
Of the 353 doubtful recipes in all professions, 254 are also missing from Danpiel's data. The user decided to hide them, and then brought back Basic Campfire, which every cook learns with the profession. The other 42 recipes of the Season of Discovery group, which no dataset has a source for, are hidden as well. The hidden ones stay in `data/recipes/`, with the reason in `data/review.tsv`.

### Only the character's professions
The addon gives up its only reference to the data of the other professions 10 seconds after login, and the game frees the memory. If the skills have not arrived, or a profession is not recognised, everything is kept.
*Alternative:* one load-on-demand addon per profession. It would not read the files at all, but adds twelve entries to the addon list and twelve folders to link.
*Cost of this choice:* data that was dropped only comes back with `/reload`. Learning a profession is rare, and the addon says it when the window opens.

### New kinds of source
- `object`: a chest or similar, shown as "Found in".
- `world`: the dataset only says that more creatures drop it than it lists. Shown without a name.
- A dungeon's shared or trash drops become a `drop` with only a zone, unless a creature from that dungeon is already named.

### Vendors in capital cities
A vendor hinted as Both, or without a hint, who stands in a capital city gets that city's faction. For Cooking this was done by hand.

### Recording without add-source.sh
One script call per source is too slow for 2117 sources. The import now checks every line by the same rules and writes the file once. Rebuilding Cooking this way gave the same facts for all 186 sources.

## Risks / Trade-offs

- **Memory of dropped data is not freed** → measured in game before release. Load-on-demand addons remain the fallback.
- **Stutter with long lists** → tested in Leatherworking. If it shows, the work is split over several frames.
- **A hidden recipe exists after all** → `review-recipe.sh` includes it again.

## Open Questions

- Do the Fishing, Herbalism and Skinning windows show a recipe list? Fishing and Herbalism do, confirmed by the user. Skinning was not checked.
