## ADDED Requirements

### Requirement: Season of Discovery leftovers are doubtful
The system SHALL treat a recipe in the game's "SEASON OF DISCOVERY" category as doubtful, and SHALL NOT include it until the user has decided.

#### Scenario: Leftover recipe
- **WHEN** the Cooking catalogue is built and contains Prowler Steak in that category
- **THEN** it is reported for review, with the category as the reason, and is not in the addon's data
