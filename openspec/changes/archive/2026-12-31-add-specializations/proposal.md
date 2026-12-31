# Proposal

## Why

Blacksmithing, Engineering and Leatherworking have specializations, such as Goblin and Gnomish Engineering. Some recipes can only be learned with the right one. The Unlearned section mixes them with all others, so a player cannot see what a specialization offers. After choosing one, the list keeps showing recipes that the character cannot learn.

## What Changes

- In the Unlearned section, the recipes of each specialization get **a group of their own**, titled with its name in the player's language. These groups come after Skills and before the normal categories.
- Once the character **has a specialization**, the recipes of the others are hidden: from the list, the count and the search.
- Without a specialization, all groups are shown, so that the player can compare them.
- The **Skills** group also lists the specializations that the character lacks and can still learn, after the ranks. A click shows what one needs and its **Source** (quest or trainer) with a map pin, as for ranks.
- Weaponsmith has three further specializations: Master Swordsmith, Master Hammersmith and Master Axesmith. A Weaponsmith sees these three until one is learned, and never sees Armorsmith.
- The knowledge base records which specialization a recipe needs, and how we know.
- Release as version `0.6.0`.

Not in this change:

- The later steps of a quest line. The source is where it starts.
- Shadoweave Tailoring. Its five recipes come from a special trainer, but the data names no specialization that a character could have.
- Recipes that are already learned. Blizzard lists those, and the addon leaves them as they are.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `unlearned-recipes`: groups per specialization, and hiding those of the others.
- `skill-ranks`: the Skills group also holds specializations.
- `source-import`: recording which specialization a recipe needs, and where a specialization is learned.

## Impact

- **APIs:** `C_SpellBook.IsSpellKnown` (is the specialization learned) and `C_Spell.GetSpellName` (title of the group). Both exist in the Forever source.
- **Secret values:** none expected. The documentation of `IsSpellKnown` marks no secret return value, and we only pass it our own fixed numbers.
- **Combat:** nothing new. No protected frames.
- **CPU:** at most five `IsSpellKnown` calls when the list refreshes, only in the three professions. No new events or timers.
- **Memory:** 121 recipe IDs and about 25 sources, about 8 to 10 KB by estimate, spread over three professions. The view of a rank is reused. To be measured.
- **Credit:** ForeverDB, already named in `NOTICE.md`. The entry will mention the specializations.
- **Testing in game:** a character with a specialization and one without, the rows and pins in Skills, the count, search, learning a recipe of the own specialization, and memory.
