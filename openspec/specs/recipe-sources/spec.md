# recipe-sources Specification

## Purpose

Records where each recipe can be obtained and how we know it, so players can trust the Source field and maintainers can see what is missing.

## Requirements

### Requirement: Source types
The system SHALL support these source types: trainer, vendor, drop, quest, known automatically, and other. A recipe SHALL be able to have several sources.

#### Scenario: Several sources
- **WHEN** a recipe is sold by two vendors and also drops from a creature
- **THEN** all three sources are recorded for it

### Requirement: Source details
A source SHALL hold the details a player needs to find it, where they apply: name, zone, coordinates, price, and required skill or event. Missing details SHALL stay empty. A required reputation SHALL be recorded once per recipe in `data/reputations.tsv`, not in a source, or once per vendor if vendors ask for different ones.

#### Scenario: Partly known vendor
- **WHEN** a vendor's name and zone are known but the price is not
- **THEN** the source is recorded with the price left empty

### Requirement: Prices in a currency
A price in a currency or in items instead of money SHALL be recorded per recipe and vendor, with what is wanted, the amount and the origin, apart from the sources, so that an import cannot change it. It SHALL NOT be assumed for another vendor who sells the same recipe, unless the user says that it is the same.

#### Scenario: Same cost for the other faction
- **WHEN** the user has seen the cost at Apothecary Durelle, and says that Nina Surefire charges the same
- **THEN** both sources have the cost, each with its own origin

### Requirement: Sources are faction-specific
Every source SHALL state which faction can use it: Alliance, Horde or both. The addon SHALL only count and show sources the player's faction can use, and coverage SHALL be reported per faction.

#### Scenario: Vendor of one faction
- **WHEN** a recipe's only source is a Horde vendor
- **THEN** it is known for Horde, and not known for Alliance

#### Scenario: Missing faction
- **WHEN** a source is added without a faction
- **THEN** it is rejected with a message naming the missing information

### Requirement: Every source has evidence
Every source SHALL record where the information came from, the game build it applies to, and the date it was recorded.

#### Scenario: Missing evidence
- **WHEN** a source is added without saying where it came from
- **THEN** it is rejected with a message naming the missing information

### Requirement: Unknown is stated, not guessed
The system SHALL classify each recipe's source as known, partial or unknown. Partial SHALL mean the teaching item is known but not where to get it.

#### Scenario: Only the teaching item is known
- **WHEN** a recipe has a teaching item and no recorded source
- **THEN** it is classified as partial

#### Scenario: Nothing is known
- **WHEN** a recipe has no teaching item and no recorded source
- **THEN** it is classified as unknown, not assumed to be taught by a trainer

### Requirement: Source entries are checked
The system SHALL reject a source for a recipe that is not in the catalogue, an unsupported source type, invalid coordinates, or an exact duplicate.

#### Scenario: Unknown recipe
- **WHEN** a source is added for a recipe ID that is not in the catalogue
- **THEN** it is rejected and nothing is saved

### Requirement: Updates keep sources
Updating the catalogue SHALL NOT change or remove recorded sources. Sources whose recipe has disappeared SHALL be reported.

#### Scenario: Recipe removed by a patch
- **WHEN** an update removes a recipe that has a recorded source
- **THEN** the source stays on record and the report lists it for review

### Requirement: Coverage report
The system SHALL report, per profession and faction, how many recipes are known, partial and unknown, and SHALL list those that are not known.

#### Scenario: Before any source is recorded
- **WHEN** coverage is checked for First Aid with no recorded sources
- **THEN** no recipe counts as known, and every accepted recipe is listed as partial or unknown

### Requirement: Imported sources are confirmed
A source taken from an outside dataset SHALL be recorded only after the user has confirmed it, and its evidence SHALL name the dataset and the version used.

#### Scenario: Confirmed import
- **WHEN** the user confirms a proposed vendor
- **THEN** it is recorded with the dataset's name and version as its origin

#### Scenario: Rejected import
- **WHEN** the user rejects a proposed source
- **THEN** it is not recorded, and the recipe's source stays as it was

### Requirement: Sources shared by all trainers
A recipe that every trainer of its profession teaches SHALL be recorded as one trainer source, with price and required skill, instead of one per trainer.

#### Scenario: Trainer recipe
- **WHEN** Heavy Linen Bandage is taught by First Aid trainers of both factions
- **THEN** it has one trainer source for both factions, stating the price and the skill needed

### Requirement: Incomplete records are listed
Missing or doubtful information SHALL NOT keep an included recipe out of the addon. The system SHALL generate one list for each profession, of recipes not confirmed to exist, recipes without a source, sources whose faction is assumed, and sources with missing details, and SHALL detect when a list is out of date.

#### Scenario: Recipe without a source
- **WHEN** no source is recorded for an included recipe
- **THEN** the addon shows the recipe with an unknown source, and the list of its profession names it

#### Scenario: Source with an assumed faction
- **WHEN** an imported source has no known faction
- **THEN** it is recorded for both factions and named in the list

#### Scenario: Data changed afterwards
- **WHEN** a source is recorded and the lists are not generated again
- **THEN** the tests report that the list is out of date

### Requirement: Objects and widespread drops
The system SHALL support sources that are objects, and drops of many creatures without a name or place. The Source field SHALL label both. A drop of more than five creatures, of which at least 90% are in one zone, SHALL be recorded as one zone drop, without the creatures.

#### Scenario: Widespread drop
- **WHEN** a recipe is dropped by many creatures and none is known by name
- **THEN** the Source field says that various creatures drop it

#### Scenario: Levels of the creatures
- **WHEN** the levels of at least half of those creatures are known
- **THEN** the Source field adds the range of the middle half of them, for example "Dropped by various creatures: mostly level 14 to 20"

#### Scenario: One creature far above the others
- **WHEN** 39 creatures are between level 11 and 29, and one is level 58
- **THEN** the level 58 does not widen the range

#### Scenario: Best dropper
- **WHEN** a creature of a widespread drop has a drop rate of at least 10%, recorded from at least two drops
- **THEN** it is also shown as a source of its own, with its place

#### Scenario: Raid boss
- **WHEN** both a raid boss and other creatures drop a recipe
- **THEN** the raid boss is not named, whatever its drop rate

#### Scenario: High rate from a single drop
- **WHEN** a creature dropped the item once in two recorded corpses
- **THEN** it is not named

#### Scenario: Levels mostly unknown
- **WHEN** fewer than half of the levels are known
- **THEN** no level is shown

#### Scenario: Zone drop
- **WHEN** many creatures drop a recipe and 39 of the 40 known ones are in The Barrens
- **THEN** the Source field shows "Zone Drop: The Barrens" and names no creature

### Requirement: Recipes of raid trash
The 28 recipes from Torch of Light (1306520) to Hyper Deluxe Sniper Rifle Mk XVII (1306547) SHALL be recorded as drops in Hyjal Summit and in The Barrow Deeps, without naming creatures and not as widespread drops. The user confirmed it for Cloak of Earth and Sky, and Dungeon Journal by Exehn for the others. Only Elderwild Pants in Hyjal Summit comes from ForeverDB alone.

#### Scenario: Cloak of Earth and Sky
- **WHEN** Cloak of Earth and Sky is shown
- **THEN** its sources are a drop in Hyjal Summit and a drop in The Barrow Deeps, each with a pin at the entrance

### Requirement: Argent Dawn quartermasters
The recipes of the Argent Dawn SHALL name Argent Quartermaster Hasana in Tirisfal Glades for the Horde, Argent Quartermaster Lightspark in Western Plaguelands for the Alliance, and Quartermaster Miranda Breechlock at Light's Hope Chapel in Eastern Plaguelands for both (the user's decision, 2027-01-02).

#### Scenario: Horde character
- **WHEN** Enchant Bracer - Healing Power is shown to a Horde character
- **THEN** its vendors are Argent Quartermaster Hasana and Quartermaster Miranda Breechlock

#### Scenario: Alliance character
- **WHEN** Enchant Bracer - Healing Power is shown to an Alliance character
- **THEN** its vendors are Argent Quartermaster Lightspark and Quartermaster Miranda Breechlock
