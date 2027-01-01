## ADDED Requirements

### Requirement: View of an unlearned recipe
Selecting an unlearned recipe SHALL show it in the game's own recipe view, with its materials and how many of each the character has. No crafting controls (Create, Create All or the amount box) SHALL be shown for it.

#### Scenario: Selecting an unlearned recipe
- **WHEN** the player clicks an unlearned recipe
- **THEN** it is highlighted in the list and shown on the right with its materials, and no crafting button is shown

#### Scenario: List refreshes while it is open
- **WHEN** the list refreshes while an unlearned recipe is shown
- **THEN** the same recipe stays shown and highlighted

## REMOVED Requirements

### Requirement: Open an unlearned recipe
**Reason**: Replaced by "View of an unlearned recipe", which is the same without the rule about choosing an item to enchant. That rule concerns only Enchanting.
**Migration**: The rule and its scenarios are in `profession-enchanting`, under "No choice of an item to enchant". Nothing changes in the addon.

### Requirement: Supported professions
**Reason**: It names only First Aid, Cooking and Fishing. All twelve professions are supported, which "Every profession with recipes" already says, including that a profession's data is released when another one opens.
**Migration**: None. Nothing changes in the addon.
