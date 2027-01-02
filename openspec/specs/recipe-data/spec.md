# recipe-data Specification

## Purpose

Provides an accurate, repeatable catalogue of the profession recipes that exist in WoW Forever, so the addon can show recipes the character has not learned.

## Requirements

### Requirement: Catalogue is built from an exact game build
The system SHALL build the catalogue from Forever's game files for one explicitly named, complete build version, and SHALL record that version with the result.

#### Scenario: Building for a named build
- **WHEN** the catalogue is updated for build 1.60.1.71619
- **THEN** all data comes from that build and the result states 1.60.1.71619

#### Scenario: Build is not available
- **WHEN** the requested build has no published data
- **THEN** the update stops with an error naming the build, and existing data is unchanged

### Requirement: Recipe facts
Each catalogue entry SHALL hold the recipe ID, profession, category, crafted item, reagents with quantities, skill thresholds, and any items that teach the recipe.

#### Scenario: Recipe taught by an item
- **WHEN** Mageweave Bandage (10840) is in the catalogue
- **THEN** its entry shows 1 Mageweave Cloth (4338) as reagent, and Manual: Mageweave Bandage (16113), requiring skill 210, as teaching item

#### Scenario: Deprecated teaching item
- **WHEN** the game files mark an item that teaches a recipe as deprecated, as with Recipe: Thistle Tea (7678)
- **THEN** the entry leaves that item out, and keeps the other one (18160)

#### Scenario: Recipe with no teaching item
- **WHEN** Heavy Linen Bandage (3276) is in the catalogue
- **THEN** its entry shows 2 Linen Cloth (2589) as reagents and no teaching item

### Requirement: Only recipes are listed
The system SHALL leave out entries that are not craftable recipes, such as profession ranks.

#### Scenario: Profession rank
- **WHEN** the game files list "First Aid" rank spells next to First Aid recipes
- **THEN** the rank spells are not in the catalogue

### Requirement: Doubtful recipes are reviewed
The system SHALL flag recipes that look unused, SHALL keep flagged recipes out of the addon until the user decides, and SHALL remember each decision with its reason.

#### Scenario: Suspicious recipe found
- **WHEN** a recipe's teaching item has no name in the game files, as with Crystal Infused Bandage (30021)
- **THEN** it is listed for review and is not in the addon data

#### Scenario: Decision is remembered
- **WHEN** the user has excluded a recipe and the catalogue is updated later
- **THEN** the recipe stays excluded without being asked about again

### Requirement: Updates report changes
Each update SHALL report which recipes were added, removed or changed compared with the previous catalogue.

#### Scenario: New patch
- **WHEN** the catalogue is updated to a build with one new recipe
- **THEN** the report names that recipe as added

#### Scenario: Nothing changed
- **WHEN** the catalogue is updated twice for the same build
- **THEN** the second update reports no changes and leaves the data files identical

### Requirement: Failed updates are harmless
An update that fails or receives incomplete data SHALL leave the existing catalogue and addon data unchanged.

#### Scenario: Unexpected data layout
- **WHEN** a downloaded table lacks a needed column
- **THEN** the update stops, names the table and column, and existing files are unchanged

### Requirement: Addon data is generated
The system SHALL generate the addon's recipe data from the catalogue and recorded sources. It SHALL use IDs for recipes and items, so the game can show their names in the player's language.

#### Scenario: Addon data for First Aid
- **WHEN** the addon data is generated
- **THEN** it holds every accepted First Aid recipe with its recorded sources and the build version

#### Scenario: Data is readable by people
- **WHEN** a person opens the generated data file
- **THEN** each recipe shows its name, reagents and source status in plain text, and this adds no memory use in game

### Requirement: Permitted access only
The system SHALL download game data only from services that allow automated access, and SHALL reuse earlier downloads of the same build.

#### Scenario: Repeated update
- **WHEN** an update runs again for a build that was already downloaded
- **THEN** no table is downloaded again

### Requirement: Season of Discovery leftovers are doubtful
The system SHALL treat a recipe in the game's "SEASON OF DISCOVERY" category as doubtful, and SHALL NOT include it until the user has decided.

#### Scenario: Leftover recipe
- **WHEN** the Cooking catalogue is built and contains Prowler Steak in that category
- **THEN** it is reported for review, with the category as the reason, and is not in the addon's data

### Requirement: One decision for all undecided recipes
The system SHALL let one decision, with its reason, be recorded for every undecided recipe of a profession, and SHALL keep earlier decisions.

#### Scenario: Earlier decision
- **WHEN** a recipe is already excluded and all undecided recipes are included
- **THEN** that recipe stays excluded

### Requirement: Recipes that probably do not exist are hidden
A recipe that looks unused in the game files and is missing from the main dataset SHALL be left out of the addon, with the reason recorded, unless the user decides otherwise. Every recipe in the "SEASON OF DISCOVERY" category SHALL be left out in the same way, and SHALL stay in the catalogue.

#### Scenario: Leftover without a dataset entry
- **WHEN** a Tailoring recipe is in the Season of Discovery group and not in Danpiel's data
- **THEN** the addon does not list it, and `data/review.tsv` says why

### Requirement: Recipes for one faction
The build of the catalogue SHALL read from the game files which recipes only the races of one faction can learn, and the addon's data SHALL name that faction.

#### Scenario: Recipe with a race restriction
- **WHEN** the game files allow a recipe only for Orc, Undead, Tauren and Troll
- **THEN** it is recorded for the Horde

### Requirement: Map IDs of zones
Each generated data file SHALL hold the game's map ID for every zone in which one of its sources has coordinates. The IDs SHALL come from the game's own table, and the generation SHALL stop, changing nothing, when a zone does not match exactly one map.

#### Scenario: Dungeon entrance
- **WHEN** a source is in a dungeon with a recorded entrance
- **THEN** the data file holds the map ID and coordinates of that entrance

#### Scenario: Name used by two maps
- **WHEN** a source is in Zephras Isle, which two maps are named after
- **THEN** the map of the normal world is used

#### Scenario: Misspelled zone
- **WHEN** a source has coordinates in a zone that the game does not know
- **THEN** the generation stops and names the zone

### Requirement: List of hidden recipes
Every recipe that is hidden from the addon SHALL be listed in the file for hidden recipes of its profession, with the reason and the date.

#### Scenario: Recipe hidden by the user
- **WHEN** the user says that Restorative Potion is not in the game yet
- **THEN** the addon does not show it, and the list of hidden recipes of Alchemy names it with that reason

### Requirement: Trainers and what they teach
Each generated data file SHALL hold the name, zone, coordinates and faction of the trainers its sources need, once per trainer, and which of them teach each recipe. The generation SHALL stop, changing nothing, when a recipe names a trainer that is not recorded.

#### Scenario: Recipe that few trainers teach
- **WHEN** the Alchemy data is generated
- **THEN** Lesser Invisibility Potion leads to the 4 trainers who teach it, and not to all 25

#### Scenario: Teachers not known
- **WHEN** no trainer is recorded for a recipe that trainers teach
- **THEN** its source stays without trainers, and the list of incomplete records of its profession names it

#### Scenario: Unknown trainer
- **WHEN** a recipe names a trainer ID that is not in `data/trainers.tsv`
- **THEN** the generation stops and names the recipe and the ID

### Requirement: Recipes of closed raids
Recipes that can only be obtained in a raid that is not open to players, or that need a material found only there, SHALL be hidden. They SHALL come back when the raid is marked as open, with the decision they had before. When it is not certain that something comes only from there, the recipe SHALL stay visible.

#### Scenario: Material from a closed raid
- **WHEN** Molten Core is closed
- **THEN** Corehound Belt is not in the addon, because Core Leather and Fiery Core only drop there

#### Scenario: Also found elsewhere
- **WHEN** a recipe drops in Molten Core and from a creature that is not in a closed raid
- **THEN** it stays in the addon

#### Scenario: Drops in an open raid
- **WHEN** a recipe drops in a raid that is open
- **THEN** it stays in the addon, whatever materials it needs

#### Scenario: The raid opens
- **WHEN** Molten Core is marked as open and the script runs again
- **THEN** the recipes that were hidden only for that reason are in the addon again

### Requirement: Recipes of events that are not confirmed
Recipes that are only obtainable during an event that is not confirmed to be in Forever SHALL be hidden, with their sources kept in the knowledge base. This applies to the Lunar Festival, as decided by the user on 2027-01-01.

#### Scenario: Lunar Festival
- **WHEN** the player searches for "rocket cluster" in Engineering, or "festival" in Tailoring
- **THEN** no recipe of the Lunar Festival is found under Unlearned

#### Scenario: The event is confirmed
- **WHEN** the user confirms the event and its recipes are included again
- **THEN** they are in the addon with the sources recorded before, which name the event
