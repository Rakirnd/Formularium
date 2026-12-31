## ADDED Requirements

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
