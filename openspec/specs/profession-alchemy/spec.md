# profession-alchemy Specification

## Purpose

What is special about Alchemy in the addon. Everything else is in the shared specs.

## Requirements

### Requirement: Recipes with few trainers
The pin of a recipe SHALL lead to a trainer who teaches that recipe. This matters most in Alchemy, where many trainers teach only the simple ones.

#### Scenario: Lesser Invisibility Potion
- **WHEN** the player hovers over the pin of Lesser Invisibility Potion
- **THEN** only trainers who teach it are named

### Requirement: Restorative Potion
Restorative Potion SHALL be hidden until it is in the game. According to the user, it is not yet.

#### Scenario: Search
- **WHEN** the player searches for "restorative"
- **THEN** Restorative Potion is not found

### Requirement: Zandalar recipes
The recipes that Rin'wosho the Trader sells SHALL be hidden until Zul'Gurub opens, such as Mageblood Elixir.

#### Scenario: Zul'Gurub is closed
- **WHEN** the player searches for "mageblood"
- **THEN** nothing is found under Unlearned

#### Scenario: Zul'Gurub opens
- **WHEN** the raid is marked as open and the data is generated again
- **THEN** his recipes are in the addon, if nothing else keeps them hidden

### Requirement: Recipes of Lokhtos Darkbargainer
Recipes that only Lokhtos Darkbargainer sells SHALL be hidden until Molten Core opens, such as Transmute: Elemental Fire. The user did not find him in the game on 2027-01-01.

#### Scenario: Molten Core is closed
- **WHEN** the player searches for "elemental fire"
- **THEN** Transmute: Elemental Fire is not found under Unlearned

### Requirement: Discolored Healing Potions
The Lesser, normal, Greater, Superior and Major Discolored Healing Potion SHALL be shown as taught by Apothecary Renferrel in Silverpine Forest for the Horde, and by the Odd Child in Westfall for the Alliance, according to the user.

#### Scenario: Horde character
- **WHEN** a Horde player opens Discolored Healing Potion
- **THEN** the source is Apothecary Renferrel, with a pin, and the Odd Child is not shown

### Requirement: Alchemy recipes that are not in the game
Greater Holy Protection Potion and Refined Scale of Onyxia SHALL be hidden, as decided by the user.

#### Scenario: Search
- **WHEN** the player searches for "holy protection"
- **THEN** Greater Holy Protection Potion is not found under Unlearned

### Requirement: Greater Mender's Potion
The source of Greater Mender's Potion SHALL be the quest Badlands Reagent Run, according to the user, given by Jarkal Mossmeld to the Horde and by Ghak Healtouch to the Alliance.

#### Scenario: Alliance character
- **WHEN** an Alliance player opens Greater Mender's Potion
- **THEN** the quest is shown with a pin in Loch Modan
