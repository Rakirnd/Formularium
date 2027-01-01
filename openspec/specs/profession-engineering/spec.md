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
