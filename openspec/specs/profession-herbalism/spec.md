# profession-herbalism Specification

## Purpose

What is special about Herbalism in the addon. Everything else is in the shared specs.

## Requirements

### Requirement: Camping recipes
The addon SHALL list the three recipes that Herbalism has: Incense Candle, Greenhouse and Seed Hybridizer.

#### Scenario: None is learned
- **WHEN** a character who has learned none of them opens Herbalism
- **THEN** all three are listed under Unlearned

#### Scenario: Drop in a dungeon
- **WHEN** the player opens Seed Hybridizer
- **THEN** the source is Tendris Warpwood in Dire Maul, with a pin at the entrance
