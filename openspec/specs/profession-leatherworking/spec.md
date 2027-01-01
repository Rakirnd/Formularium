# profession-leatherworking Specification

## Purpose

What is special about Leatherworking in the addon. Everything else is in the shared specs.

## Requirements

### Requirement: Specializations of Leatherworking
The addon SHALL know three specializations: Dragonscale, Elemental and Tribal Leatherworking.

#### Scenario: Tribal Leatherworking
- **WHEN** a character with Tribal Leatherworking opens Leatherworking
- **THEN** its recipes are shown in a group, and those of the other two are not listed, counted or found

### Requirement: Recipes of Molten Core
Recipes that need Core Leather, Fiery Core or Lava Core SHALL be hidden until Molten Core opens, such as Corehound Belt.

#### Scenario: Corehound Belt
- **WHEN** the player searches for "corehound" while Molten Core is closed
- **THEN** nothing is found under Unlearned

### Requirement: Gordok Ogre Suit
The source of Gordok Ogre Suit SHALL be the quest The Gordok Ogre Suit in Dire Maul (North), given by Knot Thimblejack, according to the user.

#### Scenario: Opening it
- **WHEN** the player opens Gordok Ogre Suit
- **THEN** the source names the quest and Dire Maul (North)

### Requirement: Onyxia Scale Cloak
Onyxia Scale Cloak SHALL be hidden until Blackwing Lair opens, because it cannot be crafted before, according to the user.

#### Scenario: Blackwing Lair is closed
- **WHEN** the player searches for "onyxia scale cloak" while Blackwing Lair is closed
- **THEN** nothing is found under Unlearned

### Requirement: Onyxia Scale Breastplate
Onyxia Scale Breastplate SHALL be hidden, because it is not in the game according to the user.

#### Scenario: Search
- **WHEN** the player searches for "onyxia scale breastplate"
- **THEN** nothing is found under Unlearned
