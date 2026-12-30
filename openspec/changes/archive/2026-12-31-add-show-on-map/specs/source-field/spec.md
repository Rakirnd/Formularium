## ADDED Requirements

### Requirement: Icon for sources with a location
Each shown source with coordinates, or in a dungeon with a known entrance, in a zone that accepts map pins SHALL have a map pin icon. Other sources SHALL have none.

#### Scenario: Trainer
- **WHEN** a recipe is taught by trainers without a recorded place
- **THEN** the source is shown without an icon

### Requirement: Sources with a location come first
The field SHALL list sources with coordinates first, then those in dungeons with a known entrance, then the others.

#### Scenario: Four sources, one with coordinates
- **WHEN** three dungeon drops come before a vendor with coordinates in the data
- **THEN** the vendor is shown first, with its icon

## MODIFIED Requirements

### Requirement: Teaching item
When an item teaches the recipe, the field SHALL name it in the player's language, with the skill it needs in brackets on the same line.

#### Scenario: Recipe taught by a manual
- **WHEN** Mageweave Bandage is shown
- **THEN** the field shows "Manual: Mageweave Bandage (210)"
