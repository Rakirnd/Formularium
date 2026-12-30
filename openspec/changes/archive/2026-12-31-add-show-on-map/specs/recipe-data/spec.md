## ADDED Requirements

### Requirement: Map IDs of zones
Each generated data file SHALL hold the game's map ID for every zone in which one of its sources has coordinates. The IDs SHALL come from the game's own table, and the generation SHALL stop, changing nothing, when a zone does not match exactly one map.

#### Scenario: Dungeon entrance
- **WHEN** a source is in a dungeon with a recorded entrance
- **THEN** the data file holds the map ID and coordinates of that entrance

#### Scenario: Name used by two maps
- **WHEN** a source is in Zephras Isle, which two maps are named after
- **THEN** the map of the normal world is used

#### Scenario: Misspelled zone
- **WHEN** a source has coordinates in a zone that the game does not know
- **THEN** the generation stops and names the zone

### Requirement: List of hidden recipes
Every recipe that is hidden from the addon SHALL be listed in one file of its own, by profession, with the reason and the date.

#### Scenario: Recipe hidden by the user
- **WHEN** the user says that Restorative Potion is not in the game yet
- **THEN** the addon does not show it, and `data/HIDDEN.md` lists it under Alchemy with that reason
