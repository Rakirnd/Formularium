# licensing Specification

## Purpose

Keeps the project open source, and gives other people credit for the data it uses.

## Requirements

### Requirement: The project has an open-source license
The repository and the addon folder SHALL contain the full text of the project's open-source license, and the README SHALL name it.

#### Scenario: Player downloads only the addon
- **WHEN** someone receives only the `Formularium` addon folder
- **THEN** they can read the license and the credits in it

### Requirement: Outside data is credited
Every outside dataset used SHALL be credited with its name, authors, link, license and what was changed, in the form its license asks for.

#### Scenario: Imported First Aid sources
- **WHEN** the addon ships sources from Danpiel's Forever Data
- **THEN** the credits name Danpiel's libraries, EG Link by Efficient Games and AllTheThings, with their licenses

### Requirement: Only compatible data is included
Data SHALL be included only when its license allows it to be shared under the project's license.

#### Scenario: Unclear license
- **WHEN** a dataset does not say what license it has or where its data comes from
- **THEN** none of its data is included
