# unlearned-recipes Specification

## Purpose

Lets players see, open and search the recipes their character has not learned, inside the game's professions window.

## Requirements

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

### Requirement: Section can be collapsed
The player SHALL be able to collapse and expand the Unlearned section, and it SHALL stay that way until the player changes it or the interface is reloaded.

#### Scenario: List refreshes while collapsed
- **WHEN** the section is collapsed and the list refreshes, for example after crafting
- **THEN** the section stays collapsed

### Requirement: Open an unlearned recipe
Selecting an unlearned recipe SHALL show it in the game's own recipe view, with its materials and how many of each the character has. No crafting controls (Create, Create All or the amount box) SHALL be shown for it, and neither SHALL the field that selects an item to enchant.

#### Scenario: Selecting an unlearned recipe
- **WHEN** the player clicks an unlearned recipe
- **THEN** it is highlighted in the list and shown on the right with its materials, and no crafting button is shown

#### Scenario: Enchanting
- **WHEN** the player opens an unlearned Enchanting recipe, and the view refreshes
- **THEN** "Optional Target: Select Item to Enchant" is not shown, and the Source field is right below the materials

#### Scenario: Learned enchant afterwards
- **WHEN** the player opens a learned enchant after an unlearned one
- **THEN** the field that selects an item to enchant is shown and works as without the addon

#### Scenario: List refreshes while it is open
- **WHEN** the list refreshes while an unlearned recipe is shown
- **THEN** the same recipe stays shown and highlighted

### Requirement: Learning a recipe
When the character learns a recipe, it SHALL leave the Unlearned section without a reload.

#### Scenario: Recipe learned with the window open
- **WHEN** the character learns a listed recipe while the window is open
- **THEN** it moves from the Unlearned section to the learned recipes

### Requirement: Search includes unlearned recipes
Searching in the professions window SHALL find unlearned recipes by everything the game's own search box accepts: recipe name, material name, and item level. It SHALL ignore upper and lower case, and SHALL use the game's own search box.

#### Scenario: By name
- **WHEN** the player searches for text found only in an unlearned recipe's name
- **THEN** that recipe is listed under Unlearned, and no "no results" message is shown

#### Scenario: By material
- **WHEN** the player searches for "Mageweave Cloth", or clicks that material in a recipe in the way that searches for it
- **THEN** unlearned recipes that use it are listed under Unlearned

#### Scenario: By item level
- **WHEN** the player searches for an item level or range, such as "30-40" or "~35"
- **THEN** only unlearned recipes whose item level is in that range are listed under Unlearned, and the learned recipes stay as the game lists them

#### Scenario: Nothing matches
- **WHEN** no recipe matches the search
- **THEN** the game's usual "no results" message is shown

### Requirement: Looks like part of the game
Everything the addon adds to the professions window SHALL look like Blizzard's own interface: the game's own row styles, fonts, colours and, where they exist, its own texts. The addon SHALL NOT add its name, logo, buttons, pop-ups, sounds or chat messages to the window, and SHALL NOT move or resize anything of Blizzard's.

#### Scenario: Window with the addon
- **WHEN** the professions window is compared with and without the addon
- **THEN** the only differences are the Unlearned section at the bottom of the list, the Source field when an unlearned recipe is open, and the missing choice of an item to enchant for unlearned recipes

### Requirement: Filters are respected
The Unlearned section SHALL be hidden while a list filter is active that an unlearned recipe cannot satisfy, such as showing only recipes that can be made now.

#### Scenario: Only recipes with materials
- **WHEN** the player turns on the filter for recipes they can make
- **THEN** the Unlearned section is hidden until the filter is off

### Requirement: Only the player's own professions
The Unlearned section SHALL only appear when the player views their own profession, not one linked by another player or a guild.

#### Scenario: Linked profession
- **WHEN** the player opens another player's profession link
- **THEN** no Unlearned section is shown

### Requirement: Normal crafting is unaffected
The addon SHALL NOT interfere with crafting, favorites or other features of the professions window, in or out of combat.

#### Scenario: Crafting after viewing an unlearned recipe
- **WHEN** the player opens an unlearned recipe, then a learned one, and crafts it
- **THEN** the item is crafted with no error or blocked action message

### Requirement: No cost when unused
The addon SHALL do no work while the professions window is closed, and SHALL give up its recipe data one minute after closing. Reopening the window within that minute SHALL reuse the data. The addon SHALL hold no recipe data after that, and its memory SHALL NOT keep growing as the window is used.

#### Scenario: Window closed
- **WHEN** the professions window has been opened and closed again, and a minute has passed
- **THEN** CPU use is about 0, and the recipe data and the rows of the section are released

#### Scenario: Repeated use
- **WHEN** the window is opened and closed, or recipes are changed, many times
- **THEN** memory after a garbage collection levels off instead of rising each time

#### Scenario: Window reopened at once
- **WHEN** the window is closed and opened again within a minute
- **THEN** the recipe data is not built again

### Requirement: Supported professions
The addon SHALL support First Aid, Cooking and, if its window has a recipe list, Fishing. Each profession SHALL have its own data, and only the open profession's data SHALL be loaded.

#### Scenario: Cooking window
- **WHEN** the player opens Cooking
- **THEN** the Unlearned section lists the Cooking recipes the character lacks, and search and the Source field work as for First Aid

#### Scenario: Switching professions
- **WHEN** the player switches from Cooking to First Aid
- **THEN** the section shows only First Aid recipes, and the Cooking data is released

### Requirement: Every profession with recipes
The addon SHALL have recipe data for every profession that has recipes in the game files, and SHALL release a profession's data when its window closes or another profession opens.

#### Scenario: Tailoring window
- **WHEN** the player opens Tailoring
- **THEN** the Unlearned section lists the Tailoring recipes the character lacks, with their sources

### Requirement: Only the character's professions stay in memory
Shortly after login, the addon SHALL drop the data of professions the character does not have. It SHALL keep all data when it cannot tell which professions the character has.

#### Scenario: Tailor
- **WHEN** a character with Tailoring and Enchanting has been logged in for 10 seconds
- **THEN** the data of the other primary professions is no longer held

#### Scenario: Profession learned later
- **WHEN** the player learns Alchemy after that and opens its window
- **THEN** the window works as usual without the Unlearned section, and one chat message says to reload

### Requirement: Skills come first
When ranks are missing, the Unlearned section SHALL start with the Skills group, above all recipe categories. The group SHALL collapse and expand like the others, and its ranks SHALL be counted in the section's header.

#### Scenario: Ranks and recipes missing
- **WHEN** two ranks and thirty recipes are missing
- **THEN** the header says 32, and the Skills group is the first below it

#### Scenario: Only ranks missing
- **WHEN** every recipe is learned but a rank is not
- **THEN** the section is shown with only the Skills group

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
