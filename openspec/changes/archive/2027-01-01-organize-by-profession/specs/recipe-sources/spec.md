## MODIFIED Requirements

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
