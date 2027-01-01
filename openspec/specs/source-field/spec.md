# source-field Specification

## Purpose

Tells players where they can get a recipe they have not learned, and says so plainly when it is not known.

## Requirements

### Requirement: Source field
The recipe view SHALL show a Source field for every unlearned recipe in the addon's data, and SHALL NOT show it for learned recipes.

#### Scenario: Known vendor
- **WHEN** a Horde character opens Mageweave Bandage (10840), not learned
- **THEN** the field shows the vendor Balai Lok'Wein, Dustwallow Marsh, 36.6, 30.6, and the price of 47 silver 64 copper

#### Scenario: Switching to a learned recipe
- **WHEN** the player then selects a learned recipe
- **THEN** the Source field disappears

### Requirement: Only usable sources are shown
The field SHALL show only sources that the player's faction can use.

#### Scenario: Vendors for both factions
- **WHEN** an Alliance character opens Mageweave Bandage
- **THEN** the field shows Deneb Walker and not Balai Lok'Wein

#### Scenario: Known only for the other faction
- **WHEN** a recipe's recorded sources all belong to the other faction
- **THEN** the field says that no source is known for the player's faction

### Requirement: Missing information is stated
The field SHALL say "Unknown" when no source is recorded, and SHALL leave out details that are not recorded instead of showing empty values.

#### Scenario: Nothing recorded
- **WHEN** a recipe has no recorded source and no teaching item
- **THEN** the field says "Unknown"

#### Scenario: Only the teaching item is known
- **WHEN** a recipe has a teaching item and no recorded source
- **THEN** the field names that item and its required skill, and says that where to get it is unknown

### Requirement: Price in another currency
When a vendor wants a currency or items instead of money, the source SHALL show the amount with the icon and the name of what is wanted. If the game does not know it, the price SHALL be left out.

#### Scenario: Malleable Essence of Nature
- **WHEN** Justice Leggings is shown
- **THEN** the source of Aisarra Nightmeadow shows a price of 8 Malleable Essence of Nature

#### Scenario: Merchant's Favor
- **WHEN** Elixir of Lesser Spirit is shown to a Horde character
- **THEN** the source of Apothecary Durelle shows a price of 45 Merchant's Favor

### Requirement: Required reputation
When the item that a source gives asks for a reputation, the source SHALL name the faction and the standing, also for drops.

#### Scenario: Vendor of a faction
- **WHEN** Enchant Cloak - Greater Fire Resistance is shown, sold by Kania
- **THEN** the source ends with "requires Cenarion Circle - Friendly"

#### Scenario: Several teaching items
- **WHEN** a source could give different items, and only some of them ask for a reputation
- **THEN** no reputation is shown for that source

### Requirement: Required event
When a source is only there during an event, it SHALL name the event as the game does, like a required reputation. When nothing but the event is known, the source SHALL start with "Requires".

#### Scenario: Vendor of an event
- **WHEN** Egg Nog is shown to a Horde character
- **THEN** the source of Penney Copperpinch ends with "requires Feast of Winter Veil"

#### Scenario: Only the event is known
- **WHEN** a recipe is known to come from an event, but not from whom
- **THEN** the source says "Requires" and the name of the event, without a pin

### Requirement: Teaching item
When an item teaches the recipe, the field SHALL name it in the player's language, with the skill it needs in brackets on the same line.

#### Scenario: Recipe taught by a manual
- **WHEN** Mageweave Bandage is shown
- **THEN** the field shows "Manual: Mageweave Bandage (210)"

### Requirement: Items that cannot be traded
When the item that teaches the recipe binds on pickup, the field SHALL say so below its name, in the game's own words. It SHALL say nothing about other items.

#### Scenario: Binds on pickup
- **WHEN** Powerful Anti-Venom is shown
- **THEN** "Binds when picked up" is shown below the name of its formula

#### Scenario: Can be traded
- **WHEN** Greater Arcane Elixir is shown
- **THEN** nothing is said about binding

### Requirement: Long source lists stay readable
When a recipe has more sources than fit, the field SHALL show the first ones and say how many more there are, and SHALL list all of them in its tooltip.

#### Scenario: Many vendors
- **WHEN** a recipe has six usable sources and three fit
- **THEN** three are shown with "3 more", and the tooltip lists all six

### Requirement: Icon for sources with a location
Each shown source with coordinates, with a known trainer for the player's faction, or in a dungeon with a known entrance, in a zone that accepts map pins SHALL have a map pin icon. So SHALL a zone drop. Other sources SHALL have none.

#### Scenario: Trainer
- **WHEN** a recipe is taught by trainers without a recorded place
- **THEN** the source is shown without an icon

#### Scenario: Known trainers
- **WHEN** a recipe is taught by trainers whose places are recorded
- **THEN** the source shows its price and skill as before, with an icon

#### Scenario: Trainers of the other faction only
- **WHEN** all recorded trainers of a recipe belong to the other faction
- **THEN** the source is shown without an icon

### Requirement: Order of sources
The field SHALL list trainers first, then vendors, then quests, then all other sources. Within each of these, sources with coordinates or known trainers SHALL come first, then zone drops and those in dungeons with a known entrance, then the rest.

#### Scenario: Several types
- **WHEN** a recipe comes from a drop, a quest, a vendor and a trainer
- **THEN** the order is trainer, vendor, quest, drop

#### Scenario: Two vendors, one with coordinates
- **WHEN** a vendor without coordinates comes before one with coordinates in the data
- **THEN** the vendor with coordinates is shown first, with its icon

### Requirement: Recipes of the legendary questline
The six recipes for the ritual components of Elaren Stargrove, one each in Alchemy, Blacksmithing, Enchanting, Engineering, Leatherworking and Tailoring, SHALL name the Letter of Recommendation of their profession as the source and the legendary questline as what it requires, according to the user.

#### Scenario: Dark Iron Brazier
- **WHEN** Dark Iron Brazier is shown
- **THEN** the source is the quest "Letter of Recommendation: Blacksmithing", and says that it requires the legendary questline
