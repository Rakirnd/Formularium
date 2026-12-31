## ADDED Requirements

### Requirement: Sources of specializations
The knowledge base SHALL record where each specialization is learned, in the same way as the sources of ranks. A quest that is not known to teach it SHALL not be recorded until the user has confirmed it.

#### Scenario: Unconfirmed quest
- **WHEN** a dataset has a quest named after a specialization, but does not say what it teaches
- **THEN** it is shown to the user, and recorded only after a yes

### Requirement: Specializations of recipes
The knowledge base SHALL record which specialization a recipe needs, with the origin of that fact. It SHALL be taken from the game files, or from trainers if all who teach the recipe need the same specialization. A recipe that can also be learned without one SHALL not be assigned.

#### Scenario: Item needs a specialization
- **WHEN** the item that teaches a recipe requires Armorsmith in the game files
- **THEN** the recipe is recorded for Armorsmith

#### Scenario: Trainers of two specializations
- **WHEN** Goblin and Gnomish trainers teach the same recipe
- **THEN** it is not assigned to a specialization

#### Scenario: Another way to learn it
- **WHEN** Goblin trainers teach a recipe that a schematic also teaches without asking for a specialization
- **THEN** it is not assigned, and the case is shown to the user

#### Scenario: Fact from the user
- **WHEN** the user has said which specialization a recipe needs, and another source disagrees
- **THEN** the user's record is kept, and both are shown
