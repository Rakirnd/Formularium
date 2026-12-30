# recipe-sources Specification

## Purpose

Records where each recipe can be obtained and how we know it, so players can trust the Source field and maintainers can see what is missing.

## Requirements

### Requirement: Source types
The system SHALL support these source types: trainer, vendor, drop, quest, known automatically, and other. A recipe SHALL be able to have several sources.

#### Scenario: Several sources
- **WHEN** a recipe is sold by two vendors and also drops from a creature
- **THEN** all three sources are recorded for it

### Requirement: Source details
A source SHALL hold the details a player needs to find it, where they apply: name, zone, coordinates, price, and required reputation or skill. Missing details SHALL stay empty.

#### Scenario: Partly known vendor
- **WHEN** a vendor's name and zone are known but the price is not
- **THEN** the source is recorded with the price left empty

### Requirement: Sources are faction-specific
Every source SHALL state which faction can use it: Alliance, Horde or both. The addon SHALL only count and show sources the player's faction can use, and coverage SHALL be reported per faction.

#### Scenario: Vendor of one faction
- **WHEN** a recipe's only source is a Horde vendor
- **THEN** it is known for Horde, and not known for Alliance

#### Scenario: Missing faction
- **WHEN** a source is added without a faction
- **THEN** it is rejected with a message naming the missing information

### Requirement: Every source has evidence
Every source SHALL record where the information came from, the game build it applies to, and the date it was recorded.

#### Scenario: Missing evidence
- **WHEN** a source is added without saying where it came from
- **THEN** it is rejected with a message naming the missing information

### Requirement: Unknown is stated, not guessed
The system SHALL classify each recipe's source as known, partial or unknown. Partial SHALL mean the teaching item is known but not where to get it.

#### Scenario: Only the teaching item is known
- **WHEN** a recipe has a teaching item and no recorded source
- **THEN** it is classified as partial

#### Scenario: Nothing is known
- **WHEN** a recipe has no teaching item and no recorded source
- **THEN** it is classified as unknown, not assumed to be taught by a trainer

### Requirement: Source entries are checked
The system SHALL reject a source for a recipe that is not in the catalogue, an unsupported source type, invalid coordinates, or an exact duplicate.

#### Scenario: Unknown recipe
- **WHEN** a source is added for a recipe ID that is not in the catalogue
- **THEN** it is rejected and nothing is saved

### Requirement: Updates keep sources
Updating the catalogue SHALL NOT change or remove recorded sources. Sources whose recipe has disappeared SHALL be reported.

#### Scenario: Recipe removed by a patch
- **WHEN** an update removes a recipe that has a recorded source
- **THEN** the source stays on record and the report lists it for review

### Requirement: Coverage report
The system SHALL report, per profession and faction, how many recipes are known, partial and unknown, and SHALL list those that are not known.

#### Scenario: Before any source is recorded
- **WHEN** coverage is checked for First Aid with no recorded sources
- **THEN** no recipe counts as known, and every accepted recipe is listed as partial or unknown

### Requirement: Imported sources are confirmed
A source taken from an outside dataset SHALL be recorded only after the user has confirmed it, and its evidence SHALL name the dataset and the version used.

#### Scenario: Confirmed import
- **WHEN** the user confirms a proposed vendor
- **THEN** it is recorded with the dataset's name and version as its origin

#### Scenario: Rejected import
- **WHEN** the user rejects a proposed source
- **THEN** it is not recorded, and the recipe's source stays as it was

### Requirement: Sources shared by all trainers
A recipe that every trainer of its profession teaches SHALL be recorded as one trainer source, with price and required skill, instead of one per trainer.

#### Scenario: Trainer recipe
- **WHEN** Heavy Linen Bandage is taught by First Aid trainers of both factions
- **THEN** it has one trainer source for both factions, stating the price and the skill needed

### Requirement: Incomplete records are listed
Missing or doubtful information SHALL NOT keep an included recipe out of the addon. The system SHALL generate one list, per profession, of recipes not confirmed to exist, recipes without a source, sources whose faction is assumed, and sources with missing details, and SHALL detect when that list is out of date.

#### Scenario: Recipe without a source
- **WHEN** no source is recorded for an included recipe
- **THEN** the addon shows the recipe with an unknown source, and the list names it

#### Scenario: Source with an assumed faction
- **WHEN** an imported source has no known faction
- **THEN** it is recorded for both factions and named in the list

#### Scenario: Data changed afterwards
- **WHEN** a source is recorded and the list is not generated again
- **THEN** the tests report that the list is out of date

### Requirement: Objects and widespread drops
The system SHALL support sources that are objects, and drops of many creatures without a name or place. The Source field SHALL label both.

#### Scenario: Widespread drop
- **WHEN** a recipe is dropped by many creatures and none is known by name
- **THEN** the Source field says that various creatures drop it
