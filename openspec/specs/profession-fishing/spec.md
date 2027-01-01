# profession-fishing Specification

## Purpose

What is special about Fishing in the addon. Everything else is in the shared specs.

## Requirements

### Requirement: Ranks of Fishing
The addon SHALL show that Expert Fishing is learned from a book that a vendor of the player's faction sells, and Artisan Fishing from the quest "Nat Pagle, Angler Extreme".

#### Scenario: Expert Fishing
- **WHEN** a player who lacks Expert Fishing selects it
- **THEN** the view shows the icon of the book and the vendor: Old Man Heming, for both factions

#### Scenario: Artisan Fishing
- **WHEN** a player who lacks Artisan Fishing selects it
- **THEN** the source is the quest "Nat Pagle, Angler Extreme"

### Requirement: Camping recipes
The addon SHALL list the three recipes that Fishing has: Fish Bowl, Fishing Rack and Fishing Hut.

#### Scenario: None is learned
- **WHEN** a character who has learned none of them opens Fishing
- **THEN** all three are listed under Unlearned

#### Scenario: Drop in a dungeon
- **WHEN** the player opens Fishing Rack
- **THEN** the source is Gelihast in Blackfathom Deeps, with a pin at the entrance
