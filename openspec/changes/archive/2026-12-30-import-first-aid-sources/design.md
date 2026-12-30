# Design

## Context

Checked on 2026-12-30, build 1.60.1.71619:

| | Danpiel's Forever Data | ForeverDB |
|---|---|---|
| File | `professions.json` in `github.com/Danpiel/foreverdata` | `ForeverDB/*.lua` in `github.com/foreverfraddons/forever-db` |
| License | MIT, with EG Link data under CC BY 4.0 (credit required) | GPL-3.0 as a whole |
| Built from | Game files, players' recordings, AllTheThings | Game files, players' recordings, and Classic server databases, among others |
| First Aid recipes | The same 32 as ours, including the 2 the user excluded | Has all of the recipes compared |
| Vendor factions | Not given | Given |
| Other addons' data | Yes (AllTheThings) | Yes (Questie, pfQuest and more) |

## Goals / Non-Goals

**Goals:** fill the Source field for as many First Aid recipes as the evidence allows; make the import repeatable for later professions; get licensing right before anything is published.

**Non-Goals:** importing everything, automatic updates, or depending on another addon at run time.

## Decisions

### Danpiel's data is the main source
It has only professions, is plain JSON, uses permissive licenses, and says where its data comes from. The build field in the file must match our catalogue's build, or the script stops.
*Alternative:* ForeverDB, which knows more, but mixes in Classic server data that may be wrong for Forever, and brings GPL terms.

### The script proposes, the user decides
`tools/import-sources.py <profession>` downloads the data at a fixed commit, compares, and prints a table: new, already recorded, conflicting, and no source found. It writes the candidates to `.cache/`, never to `data/`. After the user confirms, each entry is recorded with `add-source.sh`, which keeps its checks.

### Factions
Faction is required, and Danpiel does not give it for vendors, trainers or creatures. The script leaves it empty and shows ForeverDB's value as a hint. The user confirms the factions as one list, not one question per entry. For First Aid that is 13 vendor, drop and quest entries.

### One entry for all trainers
Danpiel lists 13 First Aid trainers for the profession, not per recipe. They cover both factions. Recording each one would add 143 entries that all say the same. So a trainer recipe gets one entry: type `trainer`, faction Both, price, and the skill needed (for example "First Aid 40"), with no name.
*Consequence:* the field shows "Trainer" without a place. The map button can add a shared trainer list later.

### Same source, slightly different coordinates
Balai Lok'Wein is at 36.6, 30.6 in our data and 36.5, 30.4 in theirs. An entry with the same recipe, type and name counts as already recorded, and ours is kept.

### Zones
The data gives map IDs. Names come from the game's `UiMap` table, already an approved source. For creatures inside a dungeon, the dungeon's name is used and coordinates stay empty.

### ForeverDB is only compared
It is downloaded to `.cache/` when a comparison is asked for. Its data is not copied into the repository. A lead becomes a source only when the user has checked it, and is then recorded with the user's own evidence.

### License: GPL-3.0-or-later (chosen by the user on 2026-12-30)
The user wants the project fully open source and has no commercial intent. The GPL fits best: anyone who shares a changed version must share its source under the same terms, so nobody can turn it into a closed product.

| License | Others may close their version? | Forbids selling? | Open source? |
|---|---|---|---|
| MIT | Yes | No | Yes |
| **GPL-3.0-or-later** | **No** | No | **Yes** |
| CC BY-NC-SA 4.0 | No | Yes | No |

- No open-source license can forbid commercial use: that is part of the definition. A non-commercial license would also not combine with GPL material.
- Blizzard's addon policy already requires addons to be free.
- MIT and CC BY 4.0 material may be included in a GPL-3.0 project, as long as the credit stays.
- The license covers our code and our own collected data. Names and game content belong to Blizzard.

`LICENSE` and `NOTICE.md` go in the repository root and are copied into `Formularium/`, because players only receive that folder. `tools/test.sh` checks that the copies match.

## Risks / Trade-offs

- **The dataset may be wrong or incomplete** → every entry records its origin and version, the user confirms the list, and ForeverDB disagreements are shown.
- **A listed recipe may not exist in the game** → our own review decisions win. The two excluded bandages stay excluded.
- **The file or repository may disappear or change shape** → the commit is fixed, the script checks the fields it needs, and our data does not depend on it afterwards.
- **8 recipes stay without a source** → they keep saying so. The leads are listed for the user to check.

## Open Questions

None. The user chose the license, and the name Yearberry for the copyright line.
