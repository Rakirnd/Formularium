# Proposal

## Why

For 417 recipes the Source field only says "Trainer", with the price and the skill. It does not say who or where, and there is no pin. ForeverDB, already approved and credited, knows which trainers teach 383 of them and where those stand.

## What Changes

- A map pin next to "Trainer: 1s, First Aid 40". One click shows the **nearest trainer who teaches that recipe** and serves the player's faction.
- The pin's tooltip lists those trainers with their zone, nearest first: up to five, then "7 more".
- The text of the source stays as it is. Trainers that are already named, such as the Trauma Surgeons, keep their own line and pin.
- The knowledge base records which trainers teach each recipe. Not every trainer teaches everything: 25 trainers teach Minor Mana Potion, but only 4 teach Lesser Invisibility Potion.
- `data/trainers.tsv` gets the same protection as the sources: what comes from the user is never overwritten, and disagreements are shown.
- Release as version `0.5.0`.

Not in this change:

- **34 recipes whose trainers ForeverDB does not know**, such as Mana Well and Smelt Heavy Thorium. They stay without a pin, because a guess could send the player to the wrong trainer. They are noted in `data/INCOMPLETE.md`.
- Choosing another trainer than the nearest with a click, pins for several trainers at once, a route.
- A pin for learning the profession itself or its next rank.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `map-pin`: the pin of a trainer source shows the nearest suitable trainer.
- `source-field`: trainer sources with known trainers have an icon.
- `recipe-data`: the data files hold the trainers and who teaches what.
- `source-import`: recording who teaches what, and protecting trainers that come from the user.

## Impact

- **APIs:** new are `C_Map.GetBestMapForUnit`, `C_Map.GetPlayerMapPosition` and `C_Map.GetWorldPosFromMapPos`. All three are in Blizzard's Forever source. They have not been tried in game by us yet, so that is the first task.
- **Secret values:** the documentation of these functions has no flag that makes their results secret. They do not accept secret arguments from addons, and we only pass our own numbers and `"player"`. The first task checks this in game too.
- **Combat:** unchanged. A click in combat only shows the game's message.
- **CPU:** nothing runs until the pin is hovered or clicked. Then the distance to at most 14 trainers is worked out once. No events, no timers.
- **Memory:** estimated at 6 to 10 KB for the largest profession, loaded and freed with its data. To be measured.
- **Credit:** ForeverDB and the projects behind it are already named in `NOTICE.md`. The entry will also mention who teaches what.
- **Testing in game:** nearest trainer in a city and in the wild, on the other continent, inside a dungeon, for a recipe with few trainers, in combat, and memory after closing.
