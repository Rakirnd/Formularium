# profession-enchanting Specification

## Purpose

What is special about Enchanting in the addon. Everything else is in the shared specs.

## Requirements

### Requirement: No choice of an item to enchant
For an unlearned recipe, the field that selects an item to enchant SHALL NOT be shown. For learned recipes, it SHALL stay as it is without the addon.

#### Scenario: Unlearned
- **WHEN** the player opens an unlearned enchant, and the view refreshes
- **THEN** "Optional Target: Select Item to Enchant" is not shown, and the Source field is right below the materials

#### Scenario: Learned enchant afterwards
- **WHEN** the player opens a learned enchant after an unlearned one
- **THEN** the field that selects an item to enchant is shown and works

### Requirement: Weapon enchants of the open raids
Enchant Weapon - Spell Power and Enchant Weapon - Healing Power SHALL be shown as drops in Hyjal Summit and The Barrow Deeps, according to the user.

#### Scenario: Opening one
- **WHEN** the player opens Enchant Weapon - Healing Power
- **THEN** both raids are shown, each with a pin at its entrance

### Requirement: Enchants of Ahn'Qiraj
Enchants that only drop in Ahn'Qiraj SHALL be hidden until it opens, such as Enchant Gloves - Shadow Power.

#### Scenario: Ahn'Qiraj is closed
- **WHEN** the player searches for "shadow power"
- **THEN** Enchant Gloves - Shadow Power is not found

### Requirement: Resistance enchants of Kania
Enchant Cloak - Greater Fire Resistance and Enchant Cloak - Greater Nature Resistance SHALL be shown as sold by Kania in Silithus, as seen in game by the user, with the reputation that each needs.

#### Scenario: Fire resistance
- **WHEN** the player opens Enchant Cloak - Greater Fire Resistance
- **THEN** the source names Kania, the price of 10 gold is shown, and "Cenarion Circle - Friendly" is shown under "Requires:"

### Requirement: Recipes of Lokhtos Darkbargainer
Recipes that only Lokhtos Darkbargainer sells SHALL be hidden until Molten Core opens, such as Enchant Weapon - Mighty Spirit. The user did not find him in the game on 2027-01-01.

#### Scenario: Molten Core is closed
- **WHEN** the player searches for "mighty spirit"
- **THEN** Enchant Weapon - Mighty Spirit is not found under Unlearned

### Requirement: Crusader does not drop from the Scarlet Archmage
Enchant Weapon - Crusader (20034) SHALL NOT name the Scarlet Archmage (9451) as a source. According to the user (2027-01-02), he does not drop it in WoW Forever yet. ForeverDB lists him without a drop rate. He can be added again once someone has seen him drop it.

#### Scenario: Crusader
- **WHEN** Enchant Weapon - Crusader is shown
- **THEN** it names the Scarlet Spellbinder in Western Plaguelands and not the Scarlet Archmage

### Requirement: Major Stamina is a drop
Enchant Chest - Major Stamina (20026) SHALL name the Blackrock Sorcerer (7026) in Burning Steppes as its source, and no vendor. The user said so on 2027-01-02. Both datasets list Qia (11189) in Winterspring as its vendor, which is wrong in WoW Forever.

#### Scenario: Major Stamina
- **WHEN** Enchant Chest - Major Stamina is shown
- **THEN** it names the Blackrock Sorcerer in Burning Steppes, with a pin, and not Qia

### Requirement: Greater Stats drops in endgame dungeons
Enchant Chest - Greater Stats (20025) SHALL say that it drops in various endgame dungeons, as the user said on 2027-01-02. Single dungeons SHALL NOT be named until someone confirms them: the creatures that ForeverDB lists are mostly in raids, closed ones among them, or world bosses.

#### Scenario: Greater Stats
- **WHEN** Enchant Chest - Greater Stats is shown
- **THEN** its source is "Drop: Various endgame dungeons", without a pin
