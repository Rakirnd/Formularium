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
