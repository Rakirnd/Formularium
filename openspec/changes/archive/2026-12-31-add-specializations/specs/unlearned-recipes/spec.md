## MODIFIED Requirements

### Requirement: Unlearned section
The professions window SHALL show an "Unlearned" section at the very bottom of the recipe list, listing every recipe in the addon's data for the open profession that the character has not learned. Recipes that only the other faction can learn, and recipes of specializations that are closed to the character, SHALL be left out, also from the count and the search.

#### Scenario: Recipe of the other faction
- **WHEN** a Horde character opens Tailoring, where Faction Banner has one version per faction
- **THEN** the Alliance version is not listed, counted or found by the search

#### Scenario: Character lacks some recipes
- **WHEN** a character with First Aid opens the First Aid page and has not learned 12 of the listed recipes
- **THEN** the Unlearned section shows those 12 recipes, grouped by category, with the total in its title

#### Scenario: Everything is learned
- **WHEN** the character knows every listed recipe
- **THEN** no Unlearned section is shown

#### Scenario: Profession without data
- **WHEN** a profession is opened that the addon has no data for
- **THEN** the window looks the same as without the addon

## ADDED Requirements

### Requirement: Groups for specializations
Recipes that need a specialization SHALL be listed in a group with the name of that specialization, in the player's language, and not in their normal category. These groups SHALL come after Skills and before the categories, and SHALL collapse and expand like them.

#### Scenario: No specialization yet
- **WHEN** an engineer without a specialization opens Engineering
- **THEN** there is one group for Gnomish Engineer and one for Goblin Engineer

#### Scenario: Every recipe of a specialization is learned
- **WHEN** no recipe of a specialization is missing
- **THEN** it has no group

### Requirement: Other specializations are hidden
Once the character has a specialization of the profession, the recipes of those that are closed to it SHALL be hidden. A specialization that builds on a known one SHALL stay visible until the character has chosen between those that build on it.

#### Scenario: Goblin Engineer
- **WHEN** a Goblin Engineer opens Engineering or searches in it
- **THEN** no recipe that needs Gnomish Engineer is listed, counted or found

#### Scenario: Weaponsmith
- **WHEN** a Weaponsmith without a further specialization opens Blacksmithing
- **THEN** the groups of Weaponsmith and of the three Masters are shown, and that of Armorsmith is not

#### Scenario: Master Swordsmith
- **WHEN** a Master Swordsmith opens Blacksmithing
- **THEN** only the groups of Weaponsmith and Master Swordsmith are shown

#### Scenario: Specialization learned
- **WHEN** the character learns a specialization and the window refreshes or is opened again
- **THEN** the recipes of the others are gone
