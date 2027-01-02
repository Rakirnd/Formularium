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
- **THEN** the source names Mishta, and "Cenarion Circle - Friendly" is shown under "Requires:"

#### Scenario: No reputation needed
- **WHEN** the player opens Enchanted Runecloth Bag
- **THEN** the source names Kania, and no reputation is shown

### Requirement: Recipes of Molten Core
Recipes that need Fiery Core or Lava Core SHALL be hidden until Molten Core opens, such as Flarecore Robe.

#### Scenario: Flarecore Robe
- **WHEN** the player searches for "flarecore" while Molten Core is closed
- **THEN** nothing is found under Unlearned

### Requirement: Gordok Ogre Suit
The source of Gordok Ogre Suit SHALL be the quest The Gordok Ogre Suit in Dire Maul (North), given by Knot Thimblejack, according to the user.

#### Scenario: Opening it
- **WHEN** the player opens Gordok Ogre Suit
- **THEN** the source names the quest and Dire Maul (North)

### Requirement: Old Tailoring recipes
Green Woolen Robe and Boots of Darkness SHALL be hidden, because they are unused according to the user. Felcloth Bag SHALL stay visible with Jandice Barov's room in Scholomance as its source, which another player reported and nobody has confirmed yet.

#### Scenario: Search
- **WHEN** the player searches for "green woolen"
- **THEN** Green Woolen Robe is not found under Unlearned

#### Scenario: Felcloth Bag
- **WHEN** the player opens Felcloth Bag
- **THEN** the source is "Found in: Jandice Barov's room, Scholomance"

### Requirement: Tailoring recipes not found yet
Stormcloth Vest and Mooncloth Boots SHALL stay visible with an unknown source until one is found, as decided by the user.

#### Scenario: Mooncloth Boots
- **WHEN** the player opens Mooncloth Boots
- **THEN** the source is shown as unknown
