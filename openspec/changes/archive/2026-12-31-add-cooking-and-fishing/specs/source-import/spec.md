## ADDED Requirements

### Requirement: Factions can be confirmed together
The import SHALL summarise the proposed sources by faction hint, listing each vendor, creature and quest once. When the user has confirmed the summary, or accepted the import as a whole, hinted factions SHALL be fillable in one step. Sources without a hint SHALL then get Both, and their origin SHALL say that this is assumed.

#### Scenario: Confirming hints
- **WHEN** the user confirms the summary and the hints are accepted
- **THEN** every hinted source gets its faction, and the others get Both, marked as assumed

#### Scenario: Nothing is recorded by accepting hints
- **WHEN** hints are accepted
- **THEN** only the proposal changes, and `data/` stays as it was

### Requirement: Professions missing from the dataset
When the main dataset does not have a profession, the import SHALL say so and propose nothing, and the cross-check SHALL still list its unconfirmed leads.

#### Scenario: Fishing
- **WHEN** the import runs for Fishing with the cross-check
- **THEN** it says the dataset has no Fishing, lists the leads for its recipes, and proposes no source

## MODIFIED Requirements

### Requirement: Missing facts are not filled in
The import SHALL leave a faction empty in its proposal when the dataset does not give one, and SHALL NOT import drop chances. A faction that is still unknown when the source is accepted SHALL be recorded as Both and marked as assumed.

#### Scenario: Vendor without a faction
- **WHEN** the dataset names a vendor but not their faction
- **THEN** the proposal shows the faction as unknown, and once accepted without a known faction it is recorded as Both, marked as assumed
