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
