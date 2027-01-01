# profession-skinning Specification

## Purpose

What is special about Skinning in the addon. Everything else is in the shared specs.

## Requirements

### Requirement: Camping recipes
The addon SHALL list the three recipes that Skinning has, if the game shows a recipe list for it: Camp Chair, Trapper's Workbench and Field Guide.

#### Scenario: None is learned
- **WHEN** a character who has learned none of them opens the recipe list of Skinning
- **THEN** all three are listed under Unlearned

#### Scenario: Two creatures
- **WHEN** the player opens Trapper's Workbench
- **THEN** Houndmaster Loksey in Scarlet Monastery and The Beast in Blackrock Spire are shown, each with a pin at the entrance
