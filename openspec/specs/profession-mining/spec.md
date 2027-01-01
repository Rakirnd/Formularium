# profession-mining Specification

## Purpose

What is special about Mining in the addon. Everything else is in the shared specs.

## Requirements

### Requirement: Smelting and camping
The addon SHALL list the recipes for smelting and for camping that the character lacks. Other uses of Mining are not recipes.

#### Scenario: Smelting not learned
- **WHEN** a miner who has not learned to smelt tin opens the window of Mining
- **THEN** Smelt Tin is listed under Unlearned with a trainer as its source

#### Scenario: Drop in a dungeon
- **WHEN** the player opens Molten Foundry
- **THEN** the source is Ambassador Flamelash in Blackrock Depths, with a pin at the entrance
