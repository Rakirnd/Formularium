## ADDED Requirements

### Requirement: Every profession with recipes
The addon SHALL have recipe data for every profession that has recipes in the game files, and SHALL release a profession's data when its window closes or another profession opens.

#### Scenario: Tailoring window
- **WHEN** the player opens Tailoring
- **THEN** the Unlearned section lists the Tailoring recipes the character lacks, with their sources

### Requirement: Only the character's professions stay in memory
Shortly after login, the addon SHALL drop the data of professions the character does not have. It SHALL keep all data when it cannot tell which professions the character has.

#### Scenario: Tailor
- **WHEN** a character with Tailoring and Enchanting has been logged in for 10 seconds
- **THEN** the data of the other primary professions is no longer held

#### Scenario: Profession learned later
- **WHEN** the player learns Alchemy after that and opens its window
- **THEN** the window works as usual without the Unlearned section, and one chat message says to reload
