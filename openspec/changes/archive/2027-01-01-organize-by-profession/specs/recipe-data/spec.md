## MODIFIED Requirements

### Requirement: List of hidden recipes
Every recipe that is hidden from the addon SHALL be listed in the file for hidden recipes of its profession, with the reason and the date.

#### Scenario: Recipe hidden by the user
- **WHEN** the user says that Restorative Potion is not in the game yet
- **THEN** the addon does not show it, and the list of hidden recipes of Alchemy names it with that reason

### Requirement: Trainers and what they teach
Each generated data file SHALL hold the name, zone, coordinates and faction of the trainers its sources need, once per trainer, and which of them teach each recipe. The generation SHALL stop, changing nothing, when a recipe names a trainer that is not recorded.

#### Scenario: Recipe that few trainers teach
- **WHEN** the Alchemy data is generated
- **THEN** Lesser Invisibility Potion leads to the 4 trainers who teach it, and not to all 25

#### Scenario: Teachers not known
- **WHEN** no trainer is recorded for a recipe that trainers teach
- **THEN** its source stays without trainers, and the list of incomplete records of its profession names it

#### Scenario: Unknown trainer
- **WHEN** a recipe names a trainer ID that is not in `data/trainers.tsv`
- **THEN** the generation stops and names the recipe and the ID
