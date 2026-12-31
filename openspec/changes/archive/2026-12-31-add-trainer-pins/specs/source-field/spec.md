## MODIFIED Requirements

### Requirement: Icon for sources with a location
Each shown source with coordinates, with a known trainer for the player's faction, or in a dungeon with a known entrance, in a zone that accepts map pins SHALL have a map pin icon. Other sources SHALL have none.

#### Scenario: Trainer
- **WHEN** a recipe is taught by trainers without a recorded place
- **THEN** the source is shown without an icon

#### Scenario: Known trainers
- **WHEN** a recipe is taught by trainers whose places are recorded
- **THEN** the source shows its price and skill as before, with an icon

#### Scenario: Trainers of the other faction only
- **WHEN** all recorded trainers of a recipe belong to the other faction
- **THEN** the source is shown without an icon

### Requirement: Sources with a location come first
The field SHALL list sources with coordinates or known trainers first, then those in dungeons with a known entrance, then the others.

#### Scenario: Four sources, one with coordinates
- **WHEN** three dungeon drops come before a vendor with coordinates in the data
- **THEN** the vendor is shown first, with its icon
