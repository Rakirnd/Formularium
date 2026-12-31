# Design

## Context

Checked on 2026-12-31, build 1.60.1.71619, ForeverDB commit `818581c`. Nothing here has been checked in game.

| Rank | Raises the skill to | Needs, from trainers | How |
|---|---|---|---|
| Journeyman | 150 | Skill 50, usually level 10 | Trainers, in all 12 professions |
| Expert | 225 | Skill 125, usually level 20 | Trainers in 9 professions; a book in Cooking, First Aid and Fishing |
| Artisan | 300 | Skill 200, usually level 35 | Trainers in 9 professions; a quest in Cooking, First Aid and Fishing |

- **Books**, 1 gold each, skill 125: Expert Cookbook (Shandrina, Alliance; Wulan, Horde), Expert First Aid - Under Wraps (Deneb Walker, Alliance; Balai Lok'Wein, Horde), Expert Fishing - The Bass and You (Old Man Heming, both).
- **Quests**, skill 225, level 35: Clamlette Surprise (Cooking), Triage (First Aid, one per faction), Nat Pagle, Angler Extreme (Fishing). ForeverDB lists these quests with their givers and places, but not that they teach the rank. The user confirmed that they do. The books for Artisan have no name in the game files, so they are probably unused.
- Trainers of Fishing (20), Herbalism (20) and Skinning (14) are still missing from `data/trainers.tsv`, because it was built from recipes.
- Every rank that trainers teach has at least one trainer for each faction.
- Selecting a row in Blizzard's list makes its recipe view ask the game for the recipe's materials, which a rank does not have.

## Goals / Non-Goals

**Goals:** see the next ranks and find who teaches them, looking like the rest of the window.

**Non-Goals:** specialisations, advice on when to learn.

## Decisions

### All missing ranks, not only the next one
At most three rows, and the player can plan ahead. The requirement tells which one is next.

### Which ranks are missing
A rank is missing if the profession's maximum skill is below the one it gives. No list of learned spells is needed, and the row disappears when the game refreshes the window after learning.

### Rows
They use Blizzard's normal recipe row. When Blizzard has set up such a row, the addon replaces its click with its own, so that a rank never reaches Blizzard's recipe view. Blizzard sets the click again each time it reuses a button, so nothing is left behind.

### View
On a click, Blizzard's view is emptied with `Init(nil)`, which Blizzard itself uses when there is no recipe. This also hides the Create button. The addon then shows its own small view there, using the existing Source field and pins. Selecting any recipe hides it.
Blizzard selects a recipe on every refresh of the list. While a rank is open, the addon shows it again right after, as it already does with the rows.
*Alternative:* a tooltip on the row instead of a view. Much lighter and safer, but without a place for a pin.

### Books
A rank taught by a book shows the book's icon beside the rank's name, and the Source field with the vendor, price and pin. There are no separate lines for the skill and level it needs. Hovering over the icon shows the game's own tooltip of the book, which holds these.

### Data
`data/ranks.tsv` holds one line per source of a rank, in the format of the recipe sources. Who teaches a rank goes into `data/lessons.tsv` under the rank's spell ID. The generated files get `ranks = { [150] = {...}, [225] = {...}, [300] = {...} }`. Rows that come from the user are never overwritten.

## Risks / Trade-offs

- **Blizzard's list or view may react badly to our rows** → tested with script errors on. If it cannot be made reliable, the tooltip alternative remains.
- **More code that depends on Blizzard's window** → it checks that the parts exist and otherwise leaves the ranks out.
- **Rank data comes from Classic servers and may differ in Forever** → marked as not checked in game; the user can correct it.

## Open Questions

- Is `maxSkillLevel` the current rank's maximum in the professions window? Task 1.1 answers this.
