## ADDED Requirements

### Requirement: Ranks of a profession
The import SHALL record, for each rank of each supported profession, the skill, level and price it needs and every known way to learn it, with the origin. A way that no source states outright SHALL be recorded only after the user confirms it.

#### Scenario: Rank from trainers
- **WHEN** the import runs for Engineering
- **THEN** the trainers who teach Expert Engineering are recorded for that rank

#### Scenario: Quest that teaches a rank
- **WHEN** the user has confirmed that a quest teaches a rank, and ForeverDB holds its place
- **THEN** the quest is recorded with that place, and its origin names both

#### Scenario: Correction by the user
- **WHEN** the user has corrected how a rank is learned and the import runs again
- **THEN** the correction stays, and a difference is shown as an `ask` line
