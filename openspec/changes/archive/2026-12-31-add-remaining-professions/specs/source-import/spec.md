## ADDED Requirements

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
