## ADDED Requirements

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
