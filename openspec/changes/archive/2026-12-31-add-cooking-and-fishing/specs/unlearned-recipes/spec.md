## ADDED Requirements

### Requirement: Supported professions
The addon SHALL support First Aid, Cooking and, if its window has a recipe list, Fishing. Each profession SHALL have its own data, and only the open profession's data SHALL be loaded.

#### Scenario: Cooking window
- **WHEN** the player opens Cooking
- **THEN** the Unlearned section lists the Cooking recipes the character lacks, and search and the Source field work as for First Aid

#### Scenario: Switching professions
- **WHEN** the player switches from Cooking to First Aid
- **THEN** the section shows only First Aid recipes, and the Cooking data is released
