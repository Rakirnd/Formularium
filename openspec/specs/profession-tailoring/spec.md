# profession-tailoring Specification

## Purpose

What is special about Tailoring in the addon. Everything else is in the shared specs.

## Requirements

### Requirement: Faction Banner
Each faction SHALL see only its own version of Faction Banner, the one recipe that exists once per faction.

#### Scenario: Horde character
- **WHEN** a Horde character opens Tailoring
- **THEN** one Faction Banner is listed, and it is the one that the Horde can learn

### Requirement: Recipes of Cenarion Hold
Patterns that Mishta and Kania sell in Silithus SHALL be shown with the reputation that the pattern asks for, if any.

#### Scenario: Cenarion Herb Bag
- **WHEN** the player opens Cenarion Herb Bag
- **THEN** the source names Mishta and Cenarion Circle - Friendly

#### Scenario: No reputation needed
- **WHEN** the player opens Enchanted Runecloth Bag
- **THEN** the source names Kania and no reputation

### Requirement: Recipes of Molten Core
Recipes that need Fiery Core or Lava Core SHALL be hidden until Molten Core opens, such as Flarecore Robe.

#### Scenario: Flarecore Robe
- **WHEN** the player searches for "flarecore" while Molten Core is closed
- **THEN** nothing is found under Unlearned
