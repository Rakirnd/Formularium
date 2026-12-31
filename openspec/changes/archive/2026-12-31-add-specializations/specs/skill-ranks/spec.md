## ADDED Requirements

### Requirement: Specializations in the Skills group
The Skills group SHALL also list, after the ranks, every specialization of the profession that the character lacks and that is open to it. Selecting one SHALL show its name, what it needs, and its sources for the player's faction, with map pins like those of ranks. The search SHALL find it by name, and it SHALL count in the header of the section.

#### Scenario: No specialization yet
- **WHEN** a leatherworker without a specialization opens Leatherworking
- **THEN** the Skills group lists Dragonscale, Elemental and Tribal Leatherworking after the missing ranks

#### Scenario: Specialization with a quest
- **WHEN** a Horde player selects Armorsmith
- **THEN** the view shows the quest and its place in Orgrimmar with a pin, and not the one in Ironforge

#### Scenario: Specialization known
- **WHEN** a Goblin Engineer opens Engineering
- **THEN** the Skills group lists neither Goblin Engineer nor Gnomish Engineer

#### Scenario: Next step
- **WHEN** a Weaponsmith without a further specialization opens Blacksmithing
- **THEN** the Skills group lists the three Masters

#### Scenario: Source not known
- **WHEN** nobody has confirmed where a specialization is learned
- **THEN** it is listed, and its source is shown as unknown

## MODIFIED Requirements

### Requirement: Missing ranks are listed
The Skills group SHALL list every rank from Journeyman to Artisan that the character has not learned in the open profession, lowest first.

#### Scenario: Journeyman engineer
- **WHEN** a character whose Engineering can reach 150 opens Engineering
- **THEN** the group lists Expert Engineering and Artisan Engineering

#### Scenario: All ranks learned
- **WHEN** the profession can already reach 300, and no specialization is open to the character
- **THEN** there is no Skills group

#### Scenario: Learning a rank
- **WHEN** the character learns Expert Engineering and the window refreshes
- **THEN** its row is gone
