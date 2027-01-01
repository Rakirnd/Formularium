# profession-blacksmithing Specification

## Purpose

What is special about Blacksmithing in the addon. Everything else is in the shared specs.

## Requirements

### Requirement: Specializations of Blacksmithing
The addon SHALL know five specializations: Armorsmith and Weaponsmith, and for a Weaponsmith also Master Swordsmith, Master Hammersmith and Master Axesmith.

#### Scenario: Weaponsmith
- **WHEN** a Weaponsmith without a further specialization opens Blacksmithing
- **THEN** the groups of Weaponsmith and of the three Masters are shown, and that of Armorsmith is not

### Requirement: Elemental Sharpening Stone
Elemental Sharpening Stone SHALL be shown as a drop in Hyjal Summit and The Barrow Deeps, according to the user, although Molten Core is closed.

#### Scenario: Opening the recipe
- **WHEN** the player opens Elemental Sharpening Stone
- **THEN** both raids are shown, each with a pin at its entrance

### Requirement: Recipes of Molten Core
Recipes that need Fiery Core, Lava Core or Core Leather SHALL be hidden until Molten Core opens, even if a vendor outside sells them.

#### Scenario: Dark Iron Reaver
- **WHEN** the player searches for "dark iron reaver" while Molten Core is closed
- **THEN** nothing is found under Unlearned

### Requirement: Old recipes that nobody found
Rough Bronze Bracers, Ironforge Chain, Ironforge Gauntlets, Mithril Plate Gloves, Thorium Greatsword, Bleakwood Hew, Inlaid Thorium Hammer, Blood Talon and Darkspear SHALL be hidden, as decided by the user: the game files mark their plans as unused, and nobody found them.

#### Scenario: Search
- **WHEN** the player searches for "bleakwood"
- **THEN** Bleakwood Hew is not found under Unlearned

### Requirement: Ornate Mithril recipes
Ornate Mithril Breastplate, Boots and Helm SHALL name the quest The Mithril Order as their source, as the user wants. The recipes come from the quests of Galvan the Ancient that follow it, so the pin leads to him.

#### Scenario: Opening one
- **WHEN** the player opens Ornate Mithril Helm
- **THEN** the source says "Quest: The Mithril Order", and its pin leads to Galvan the Ancient in Stranglethorn Vale
