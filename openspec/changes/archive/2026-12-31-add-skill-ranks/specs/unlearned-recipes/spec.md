## ADDED Requirements

### Requirement: Skills come first
When ranks are missing, the Unlearned section SHALL start with the Skills group, above all recipe categories. The group SHALL collapse and expand like the others, and its ranks SHALL be counted in the section's header.

#### Scenario: Ranks and recipes missing
- **WHEN** two ranks and thirty recipes are missing
- **THEN** the header says 32, and the Skills group is the first below it

#### Scenario: Only ranks missing
- **WHEN** every recipe is learned but a rank is not
- **THEN** the section is shown with only the Skills group
