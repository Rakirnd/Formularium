## ADDED Requirements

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
