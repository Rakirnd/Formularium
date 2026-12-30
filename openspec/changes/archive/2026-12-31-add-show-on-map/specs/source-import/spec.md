## ADDED Requirements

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
