# source-import Specification

## Purpose

Fills gaps in the knowledge base from open datasets, without letting unchecked data in.

## Requirements

### Requirement: Import proposes and does not save
The import SHALL compare an approved dataset with the knowledge base and list, per recipe, sources that are new, already recorded or in conflict, and recipes without any. It SHALL NOT change recorded sources by itself.

#### Scenario: New sources found
- **WHEN** the import is run for First Aid
- **THEN** it lists the proposed sources, and `data/` is unchanged

#### Scenario: Source already recorded
- **WHEN** the dataset has a source with the same recipe, type and name as a recorded one, but slightly different coordinates
- **THEN** it is listed as already recorded, and the recorded one is kept

### Requirement: Only matching data is used
The import SHALL use a fixed version of the dataset and SHALL stop with a clear message when the dataset's game build differs from the catalogue's, or when expected fields are missing.

#### Scenario: Dataset from another build
- **WHEN** the dataset was made for a different game build than the catalogue
- **THEN** the import stops and names both builds

### Requirement: Missing facts are not filled in
The import SHALL leave a faction empty when the dataset does not give one, and SHALL NOT import drop chances.

#### Scenario: Vendor without a faction
- **WHEN** the dataset names a vendor but not their faction
- **THEN** the proposal marks the faction as needing the user's answer

### Requirement: Review decisions win
The import SHALL NOT propose sources for recipes the review has excluded.

#### Scenario: Excluded recipe in the dataset
- **WHEN** the dataset lists Crystal Infused Bandage
- **THEN** no source is proposed for it

### Requirement: Cross-check
The import SHALL be able to compare its proposals with a second dataset, showing disagreements and leads for recipes that have no source. Leads SHALL be marked as unconfirmed, and nothing from the second dataset SHALL be written to the repository.

#### Scenario: Lead for a missing recipe
- **WHEN** only the second dataset has a source for a recipe
- **THEN** it is shown as an unconfirmed lead for the user to check
