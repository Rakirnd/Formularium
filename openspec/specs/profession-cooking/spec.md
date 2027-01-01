# profession-cooking Specification

## Purpose

What is special about Cooking in the addon. Everything else is in the shared specs.

## Requirements

### Requirement: Ranks of Cooking
The addon SHALL show that Expert Cooking is learned from a book that a vendor of the player's faction sells, and Artisan Cooking from the quest "Clamlette Surprise".

#### Scenario: Expert Cooking
- **WHEN** a player who lacks Expert Cooking selects it
- **THEN** the view shows the icon of the book and the vendor: Wulan for the Horde, Shandrina for the Alliance

#### Scenario: Artisan Cooking
- **WHEN** a player who lacks Artisan Cooking selects it
- **THEN** the source is the quest "Clamlette Surprise"

### Requirement: Recipes known from the game
Basic Campfire and Herb Baked Egg SHALL be in the addon, although the game files suggest that they are unused. The user knows them from the game: Basic Campfire is learned together with Cooking.

#### Scenario: Basic Campfire
- **WHEN** the recipes of Cooking are generated again
- **THEN** Basic Campfire is still in the addon, learned automatically

### Requirement: Recipes not found yet
Soaring Pamplona and Spinefin Halibut SHALL be shown with an unknown source until somebody finds them.

#### Scenario: Nobody has found it
- **WHEN** the player opens Spinefin Halibut
- **THEN** the source is shown as unknown

### Requirement: Smoked Desert Dumplings
The source of Smoked Desert Dumplings SHALL be the quest "Sharing the Knowledge", according to the user.

#### Scenario: Opening the recipe
- **WHEN** the player opens Smoked Desert Dumplings
- **THEN** the quest is shown, and its pin leads to Calandrath in Silithus
