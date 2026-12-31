# Proposal

## Why

To learn higher recipes, a player first needs the next rank of the profession: Journeyman, Expert, Artisan. The window does not show these ranks, nor who teaches them. Few trainers teach the higher ones: a single trainer in the data teaches Artisan Enchanting, inside Uldaman.

## What Changes

- A **Skills** group at the top of the Unlearned section, with the ranks the character still lacks, for example "Expert Engineering" and "Artisan Engineering".
- Clicking one shows it on the right: the skill it raises the profession to, what it needs (skill and level), the price, and a **Source** with a map pin.
- For trainers, the pin works as it does for recipes: the nearest one who teaches **that rank**, with the others in the tooltip.
- Not every rank comes from a trainer. In Cooking, First Aid and Fishing, Expert is taught by a book from a vendor. Artisan comes from a quest (confirmed by the user).
- For a rank taught by a book, the view is simpler: the book's icon, and a source with the pin. (The user's decision.)
- The search box finds ranks by name.
- Release as version `0.5.0`, together with the trainer pins, whose code it uses. (The user tests both together.)

Not in this change:

- Apprentice, because the window only exists once the profession is learned.
- Specialisations such as Armorsmith or Gnomish Engineering.
- Riding and weapon skills.

## Capabilities

### New Capabilities

- `skill-ranks`: the ranks a character lacks, what they need and where to learn them.

### Modified Capabilities

- `unlearned-recipes`: the section starts with the Skills group.
- `source-import`: recording the ranks and who teaches them.

## Impact

- **APIs:** nothing new for data. The learned rank comes from `maxSkillLevel` of the window's own profession info. The rank names come from the game (`PROFESSION_RANKS`), so they are translated.
- **Blizzard's recipe view cannot show a rank**, because a rank is not a recipe. The rank gets a small view of its own in the same place. This is the largest part of the work and the main risk.
- **Secret values:** none involved.
- **Combat:** as for the other pins.
- **CPU:** the rows are built together with the unlearned recipes. No new events or timers.
- **Memory:** up to three rows and one reused view, and about 6 KB of trainers for Fishing, Herbalism and Skinning, which have none in the data yet. To be measured.
- **Credit:** ForeverDB, already named in `NOTICE.md`. The entry will mention the ranks.
- **Testing in game:** a profession with ranks missing and one without, clicking between ranks and recipes, crafting afterwards, learning a rank with the window open, search, and memory.
