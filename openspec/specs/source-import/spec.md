# source-import Specification

## Purpose

Fills gaps in the knowledge base from open datasets, without letting unchecked data in.

## Requirements

### Requirement: Import proposes and does not save
The import SHALL compare an approved dataset with the knowledge base and list, per recipe, sources that are new, already recorded or in conflict, and recipes without any. It SHALL NOT change recorded sources by itself.

#### Scenario: New sources found
- **WHEN** the import is run for First Aid
- **THEN** it lists the proposed sources, and `data/` is unchanged

#### Scenario: Source already recorded
- **WHEN** the dataset has a source with the same recipe, type and name as a recorded one, but slightly different coordinates
- **THEN** it is listed as already recorded, and the recorded one is kept

### Requirement: Only matching data is used
The import SHALL use a fixed version of the dataset and SHALL stop with a clear message when the dataset's game build differs from the catalogue's, or when expected fields are missing.

#### Scenario: Dataset from another build
- **WHEN** the dataset was made for a different game build than the catalogue
- **THEN** the import stops and names both builds

### Requirement: Missing facts are not filled in
The import SHALL leave a faction empty in its proposal when the dataset does not give one, and SHALL NOT import drop chances. A faction that is still unknown when the source is accepted SHALL be recorded as Both and marked as assumed.

#### Scenario: Vendor without a faction
- **WHEN** the dataset names a vendor but not their faction
- **THEN** the proposal shows the faction as unknown, and once accepted without a known faction it is recorded as Both, marked as assumed

### Requirement: Review decisions win
The import SHALL NOT propose sources for recipes the review has excluded.

#### Scenario: Excluded recipe in the dataset
- **WHEN** the dataset lists Crystal Infused Bandage
- **THEN** no source is proposed for it

### Requirement: Cross-check
The import SHALL be able to compare its proposals with a second dataset, showing disagreements and leads for recipes that have no source. Leads SHALL be marked as unconfirmed, and nothing from the second dataset SHALL be written to the repository.

#### Scenario: Lead for a missing recipe
- **WHEN** only the second dataset has a source for a recipe
- **THEN** it is shown as an unconfirmed lead for the user to check

### Requirement: Factions can be confirmed together
The import SHALL summarise the proposed sources by faction hint, listing each vendor, creature and quest once. When the user has confirmed the summary, or accepted the import as a whole, hinted factions SHALL be fillable in one step. Sources without a hint SHALL then get Both, and their origin SHALL say that this is assumed.

#### Scenario: Confirming hints
- **WHEN** the user confirms the summary and the hints are accepted
- **THEN** every hinted source gets its faction, and the others get Both, marked as assumed

#### Scenario: Nothing is recorded by accepting hints
- **WHEN** hints are accepted
- **THEN** only the proposal changes, and `data/` stays as it was

### Requirement: Professions missing from the dataset
When the main dataset does not have a profession, the import SHALL say so and propose nothing, and the cross-check SHALL still list its unconfirmed leads.

#### Scenario: Fishing
- **WHEN** the import runs for Fishing with the cross-check
- **THEN** it says the dataset has no Fishing, lists the leads for its recipes, and proposes no source

### Requirement: Kinds of source
The import SHALL propose trainers, vendors, quests, creatures, objects such as chests, drops of many creatures, and drops of a whole dungeon. A dungeon SHALL NOT be proposed when one of its creatures already is.

#### Scenario: Chest
- **WHEN** the dataset says that a recipe is found in a Solid Chest
- **THEN** a source of the type object with that name is proposed

#### Scenario: Dungeon without a named creature
- **WHEN** the dataset only says that ordinary enemies in Blackrock Depths drop a recipe
- **THEN** a drop with that dungeon as its zone is proposed

### Requirement: Recording is all or nothing
The import SHALL check every accepted source by the same rules as a source recorded by hand, and SHALL record none of them if one fails.

#### Scenario: One line without a faction
- **WHEN** one accepted source has no faction
- **THEN** the import names it and records nothing

### Requirement: Fill gaps from ForeverDB
The project SHALL be able to add what the knowledge base lacks from ForeverDB: sources of recipes without any, missing prices and places of recorded sources, dungeon entrances and trainers. It SHALL NOT replace a recorded fact, except the game's own entrance points that lie inside a mountain or city. Without an explicit request to record, it SHALL change nothing.

#### Scenario: Recipe without a source
- **WHEN** ForeverDB knows a vendor for a recipe that has no source
- **THEN** the vendor is recorded with its place, and its origin names ForeverDB and says that it was not checked in game

#### Scenario: Recipe with a source
- **WHEN** ForeverDB knows another source for a recipe that already has one
- **THEN** no source is added

#### Scenario: Second run
- **WHEN** the gaps are filled twice
- **THEN** the second run adds nothing

### Requirement: The user's data is protected
No import SHALL change a record that comes from the user. When a dataset disagrees with one, the import SHALL show both, for the user to decide.

#### Scenario: Another entrance
- **WHEN** the user gave a dungeon's entrance and ForeverDB has another place for it
- **THEN** the user's entrance stays, and the difference is shown

### Requirement: Credit
`NOTICE.md` SHALL credit every project whose data is used, including those that a used dataset is itself built from.

#### Scenario: Data from ForeverDB
- **WHEN** a record comes from ForeverDB
- **THEN** `NOTICE.md` names ForeverDB, its sources and their licenses

### Requirement: Who teaches a recipe
The import SHALL record which trainers teach each recipe, with their origin, and SHALL mark them as not checked in game.

#### Scenario: Import from ForeverDB
- **WHEN** the gaps are filled from ForeverDB
- **THEN** each recipe with trainers there has their IDs recorded, with the commit they come from

### Requirement: Trainers from the user are kept
The import SHALL NOT change or remove a trainer, or a record of who teaches a recipe, that comes from the user. When the other source differs, it SHALL show both for the user to decide.

#### Scenario: Corrected place
- **WHEN** the user has corrected a trainer's coordinates and the import runs again
- **THEN** the user's coordinates stay, and the difference is shown as an `ask` line

### Requirement: Ranks of a profession
The import SHALL record, for each rank of each supported profession, the skill, level and price it needs and every known way to learn it, with the origin. A way that no source states outright SHALL be recorded only after the user confirms it.

#### Scenario: Rank from trainers
- **WHEN** the import runs for Engineering
- **THEN** the trainers who teach Expert Engineering are recorded for that rank

#### Scenario: Quest that teaches a rank
- **WHEN** the user has confirmed that a quest teaches a rank, and ForeverDB holds its place
- **THEN** the quest is recorded with that place, and its origin names both

#### Scenario: Correction by the user
- **WHEN** the user has corrected how a rank is learned and the import runs again
- **THEN** the correction stays, and a difference is shown as an `ask` line

### Requirement: Sources of specializations
The knowledge base SHALL record where each specialization is learned, in the same way as the sources of ranks. A quest that is not known to teach it SHALL not be recorded until the user has confirmed it.

#### Scenario: Unconfirmed quest
- **WHEN** a dataset has a quest named after a specialization, but does not say what it teaches
- **THEN** it is shown to the user, and recorded only after a yes

### Requirement: Specializations of recipes
The knowledge base SHALL record which specialization a recipe needs, with the origin of that fact. It SHALL be taken from the game files, or from trainers if all who teach the recipe need the same specialization. A recipe that can also be learned without one SHALL not be assigned.

#### Scenario: Item needs a specialization
- **WHEN** the item that teaches a recipe requires Armorsmith in the game files
- **THEN** the recipe is recorded for Armorsmith

#### Scenario: Trainers of two specializations
- **WHEN** Goblin and Gnomish trainers teach the same recipe
- **THEN** it is not assigned to a specialization

#### Scenario: Another way to learn it
- **WHEN** Goblin trainers teach a recipe that a schematic also teaches without asking for a specialization
- **THEN** it is not assigned, and the case is shown to the user

#### Scenario: Fact from the user
- **WHEN** the user has said which specialization a recipe needs, and another source disagrees
- **THEN** the user's record is kept, and both are shown
