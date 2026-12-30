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
