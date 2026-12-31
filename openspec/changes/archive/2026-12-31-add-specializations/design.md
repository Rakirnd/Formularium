# Design

## Context

Checked on 2026-12-31, build 1.60.1.71619, ForeverDB commit `818581c`. In game, the user has checked only that the ten names and `IsSpellKnown` work, on a character without a specialization (all ten names shown, all false).

| Profession | Specialization | Spell | Recipes |
|---|---|---|---|
| Blacksmithing | Armorsmith | 9788 | 20 |
| Blacksmithing | Weaponsmith | 9787 | 9 |
| Blacksmithing | Master Swordsmith (after Weaponsmith) | 17039 | 7 |
| Blacksmithing | Master Hammersmith (after Weaponsmith) | 17040 | 6 |
| Blacksmithing | Master Axesmith (after Weaponsmith) | 17041 | 5 |
| Engineering | Gnomish Engineer | 20219 | 11 |
| Engineering | Goblin Engineer | 20222 | 10, and 2 doubtful |
| Leatherworking | Dragonscale | 10656 | 15 |
| Leatherworking | Elemental | 10658 | 17 |
| Leatherworking | Tribal | 10660 | 21 |

How we know, for these 123:

- **89 from the item that teaches the recipe:** `RequiredAbility` in `ItemSparse`, a game file.
- **32 from the trainers:** ForeverDB records the spell that a trainer's pupils must know (`need`). Counted only if every trainer of the recipe needs the same one.
- **2 from the item that is made**, which only that specialization can use: Dimensional Ripper - Everlook and Ultrasafe Transporter - Gadgetzan.

A name says nothing: Goblin Jumper Cables and Gnomish Cloaking Device need no specialization.

### Where a specialization is learned

From ForeverDB, which has the quests, their givers and places, but **not** that they teach the specialization. **The user confirmed on 2026-12-31 that these are the right quests.**

| Specialization | Quest (level) | Alliance | Horde |
|---|---|---|---|
| Armorsmith | The Art of the Armorsmith (40) | Grumnus Steelshaper, Ironforge | Okothos Ironrager, Orgrimmar |
| Weaponsmith | The Way of the Weaponsmith (40) | Ironus Coldsteel, Ironforge | Borgosh Corebender, Orgrimmar |
| Gnomish Engineer | Gnome Engineering (30) | Springspindle Fizzlegear, Ironforge; Lilliam Sparkspindle, Stormwind; Tinkerwiz, The Barrens | Graham Van Talen, Undercity; Tinkerwiz, The Barrens |
| Goblin Engineer | Goblin Engineering (30) | Springspindle Fizzlegear, Ironforge; Lilliam Sparkspindle, Stormwind; Tinkerwiz, The Barrens | Graham Van Talen, Undercity; Tinkerwiz, The Barrens |
| Dragonscale | Dragonscale Leatherworking (40) | Peter Galen, Azshara | Thorkaf Dragoneye, Badlands |
| Elemental | Elemental Leatherworking (40) | Sarah Tanner, Searing Gorge | Brumn Winterhoof, Arathi Highlands |
| Tribal | Tribal Leatherworking (40) | Caryssia Moonhunter, Feralas | Se'Jib, Stranglethorn Vale |

No dataset says where the three Masters are learned. **The user confirmed on 2026-12-31** that it is from three NPCs in Winterspring: Lilith the Lithe (Hammersmith), Kilram (Axesmith) and Seril Scourgebane (Swordsmith). They are recorded as trainers, for both factions.

The skill that each one needs is not in our data either. It is left out unless the user knows it.

## Goals / Non-Goals

**Goals:** see what each specialization offers and where to learn it, and no longer see what the character cannot learn.

**Non-Goals:** every step of a quest line, advice on which to choose.

## Decisions

### Which groups are shown
A specialization counts as known if its spell is known, or that of one that builds on it. If none of the profession is known, all are shown. Otherwise one is shown only if:

- it is known, or
- it builds on a known one, and no other that builds on the same one is known.

| Character | Sees |
|---|---|
| Goblin Engineer | Goblin |
| Weaponsmith | Weaponsmith and the three Masters |
| Master Swordsmith | Weaponsmith and Master Swordsmith |
| No specialization | All |

### Specializations in the Skills group
They follow the ranks, in the order of the table in Context, and use the row, view, Source field and pins that ranks already have. The view shows the name, what is needed (level, and Weaponsmith for the Masters) and the source, but no maximum skill. A row is shown if the specialization is not known but open to the character, by the same rule as the groups. So a Goblin Engineer sees no specialization there, and a Weaponsmith sees the three Masters.
If the same quest has several givers, each is a source of its own, as elsewhere.

### When in doubt, show
Hiding a recipe that can be learned is worse than showing one that cannot. So a recipe is only assigned if nothing speaks against it. Not assigned:

- Inlaid Mithril Cylinder Plans: taught by Goblin and Gnomish trainers.
- Goblin Rocket Boots and Goblin Mining Helmet: taught by Goblin trainers, but also by a schematic that asks for no specialization. The user decided on 2026-12-31 to leave them in their normal category for now.

### Groups instead of categories
A recipe is listed once: in the group of its specialization, not also under its normal category. Inside the group, recipes have the same order as elsewhere. The groups use the same rows and can be collapsed like the others.

### Data
`data/specializations.tsv` holds one line per recipe: profession, recipe ID, spell ID, origin, build, date. `fill-gaps.py` writes it from the game files and ForeverDB. Rows with "user" in the origin are kept, and disagreements are printed as `ask` lines.
`data/specialization-sources.tsv` holds one line per source of a specialization, in the format of `data/ranks.tsv`, with the user's rows protected in the same way.
The generated files get one list per specialization, instead of a field in each recipe, because that takes less memory:
`specializations = { { spell = 9788, recipes = { ... } }, { spell = 17039, parent = 9787, level = 50, recipes = { ... }, sources = { ... } } }`

### Noticing a new specialization
The list is only built again when its key changes (profession and skill). The known specializations become part of the key. So the groups are right at the next refresh of the window, without a new event.

## Risks / Trade-offs

- **`IsSpellKnown` may not report specializations in Forever** → it works and says "false" without one. A character that has one has not been tested yet (task 1.1). If it fails there, no character counts as having one: everything stays visible, and nothing is hidden wrongly.
- **Forever may have changed the rules of Classic** → 89 of the 123 come from Forever's own game files. The trainers' come from Classic servers and are marked as not checked in game.
- **A character may switch its specialization** → it is looked up again at each refresh and never saved.

## Open Questions

- Does `IsSpellKnown` say "true" on a character that has a specialization? Nobody has tested this. The hiding depends on it, and until then it counts as not tested in game.
- Do Goblin Rocket Boots and Goblin Mining Helmet need Goblin Engineer when learned from a schematic? Left open by the user for now.
