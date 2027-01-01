# profession-engineering Specification

## Purpose

What is special about Engineering in the addon. Everything else is in the shared specs.

## Requirements

### Requirement: Specializations of Engineering
The addon SHALL know two specializations: Goblin Engineer and Gnomish Engineer.

#### Scenario: No specialization yet
- **WHEN** an engineer without a specialization opens Engineering
- **THEN** there is one group for each of the two

### Requirement: Recipes without a specialization
Goblin Rocket Boots and Goblin Mining Helmet SHALL stay in their normal category, because a schematic teaches them without asking for Goblin Engineer. So SHALL Inlaid Mithril Cylinder Plans, which trainers of both sides teach.

#### Scenario: Gnomish Engineer
- **WHEN** a Gnomish Engineer opens Engineering without having learned Goblin Rocket Boots
- **THEN** the recipe is listed in its normal category

### Requirement: Gadgets that nobody found
Explosive Arrow, Goblin "Boom" Box, Goblin Radio, Mobile Alarm and Gnomish Ham Radio SHALL be hidden, as decided by the user: no source is known, and the user found nothing on them. Goblin Mortar SHALL be shown with an unknown source, because a master engineer might teach it.

#### Scenario: Hidden gadget
- **WHEN** the player searches for "goblin radio"
- **THEN** Goblin Radio is not found under Unlearned

#### Scenario: Goblin Mortar
- **WHEN** the player opens Goblin Mortar
- **THEN** the source is shown as unknown

### Requirement: Transporters
Dimensional Ripper - Everlook SHALL be shown in the group of Goblin Engineer, taught by Zap Farflayer in Winterspring, and Ultrasafe Transporter - Gadgetzan in that of Gnomish Engineer, taught by Jhordy Lapforge in Tanaris, as confirmed by the user.

#### Scenario: Ultrasafe Transporter
- **WHEN** an engineer without a specialization opens Ultrasafe Transporter - Gadgetzan
- **THEN** it is in the group of Gnomish Engineer, and its pin leads to Jhordy Lapforge in Tanaris

### Requirement: Engineering recipes that are not in the game
Gnomish Army Knife and Loot-A-Rang SHALL be hidden, as decided by the user: Fizzlefuse does not sell them, although the datasets say so.

#### Scenario: Search
- **WHEN** the player searches for "loot-a-rang"
- **THEN** nothing is found under Unlearned
