# Proposal

## Why

The Source field works, but only Mageweave Bandage has a recorded source: the other 29 First Aid recipes tell the player nothing about where to get them. An open dataset, Danpiel's Forever Data, has a source for 22 of our 30 recipes, and matched the vendors the user had looked up for Mageweave Bandage.

Taking in data from others also means the project needs a license and proper credit, which it does not have yet.

## What Changes

- Add an import script that compares Danpiel's professions data with our knowledge base and lists what is new, already known or in conflict. It never saves anything by itself.
- The user confirms the list, including the faction of each source, before it is recorded. Entries go through the existing `add-source.sh`, with their origin.
- Record the First Aid sources this gives: 11 recipes taught by trainers, 1 known automatically, and 9 taught by an item that is sold, dropped or given by a quest. With Mageweave Bandage, that makes 22 of 30. The user then confirmed trainers for 3 more, which makes 25.
- Use ForeverDB only to cross-check: point out disagreements, and list leads for the 8 recipes Danpiel has no source for. Leads are not recorded unless the user confirms them.
- Add a license, and credit for the imported data, both in the repository and in the addon folder that players download.
- Add an `/import-sources` skill, so the import can be repeated after a patch.
- Release as version `0.2.1` (a data update).

Not in this change:

- Other professions, although the data covers eight more.
- The location of every trainer. Trainer recipes say "Trainer" with the price and skill. The list of trainers belongs with the "Show on map" button.
- Drop chances. The two datasets disagree too much (8.5% against 50% for Manual: Greater Healing Potion).
- Publishing the addon or putting it on GitHub.

## Capabilities

### New Capabilities

- `source-import`: comparing an outside dataset with our knowledge base and proposing sources for review.
- `licensing`: what the project may be used for, and credit for other people's data.

### Modified Capabilities

- `recipe-sources`: an imported source needs the user's confirmation, and names the dataset and its version.

## Impact

- **Decision changed:** `CLAUDE.md` says never to copy data from other addons, even where the license allows it. On 2026-12-30 the user approved this import. The rule becomes: our own knowledge base stays the only thing the addon reads; outside data comes in only from datasets the user approved, after review, and with credit.
- **Data:** `data/sources/first-aid.tsv` grows, and `Formularium/Data/FirstAid.lua` is generated again. The recipe catalogue does not change.
- **Tools:** one new Python script (standard library only) and its tests. Downloads go to `.cache/`, which is not committed.
- **Addon code, APIs, secret values, combat:** no change. Only the data file, the version and the license files differ.
- **CPU and memory:** no new work in game. The First Aid data grows by about 25 short entries, loaded only while the professions window is open. Checked in game against the 0.2.0 numbers.
- **Testing in game:** a few recipes of each source type, on the user's faction.
