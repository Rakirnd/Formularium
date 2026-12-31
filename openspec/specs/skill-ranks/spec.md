# skill-ranks Specification

## Purpose

Show the profession ranks that the character still lacks (Journeyman, Expert, Artisan) in the Unlearned section, with what each one needs and where to learn it.

## Requirements

### Requirement: Missing ranks are listed
The Skills group SHALL list every rank from Journeyman to Artisan that the character has not learned in the open profession, lowest first.

#### Scenario: Journeyman engineer
- **WHEN** a character whose Engineering can reach 150 opens Engineering
- **THEN** the group lists Expert Engineering and Artisan Engineering

#### Scenario: All ranks learned
- **WHEN** the profession can already reach 300
- **THEN** there is no Skills group

#### Scenario: Learning a rank
- **WHEN** the character learns Expert Engineering and the window refreshes
- **THEN** its row is gone

### Requirement: View of a rank
Selecting a rank that no book teaches SHALL show its name, the maximum skill it gives, the skill and level it needs, its price and its sources, and SHALL NOT offer to craft it. Details that are not recorded SHALL be left out.

#### Scenario: Expert Engineering
- **WHEN** the player selects Expert Engineering
- **THEN** the view says that it raises the skill to 225 and needs Engineering 125 and level 20

#### Scenario: Back to a recipe
- **WHEN** the player then selects a recipe
- **THEN** the recipe is shown as usual, and a learned one can be crafted

#### Scenario: The list refreshes
- **WHEN** the game refreshes the list while a rank is open
- **THEN** the rank stays open and selected

### Requirement: Rank taught by a book
Selecting a rank taught by a book SHALL show the rank's name, the book's icon and the source with its pin, without separate lines for requirements. The icon's tooltip SHALL be the game's own for that book.

#### Scenario: Expert Cooking
- **WHEN** a Horde player selects Expert Cooking
- **THEN** the view shows the icon of the Expert Cookbook, and the vendor Wulan in Desolace with price and pin

### Requirement: Where to learn a rank
The sources of a rank SHALL follow the same rules as those of recipes: only those the player's faction can use, with a map pin where the place is known. For trainers, the pin SHALL show the nearest one who teaches that rank.

#### Scenario: Trainer who only teaches lower ranks
- **WHEN** the nearest trainer of the profession does not teach the rank
- **THEN** the pin shows the nearest one who does

### Requirement: Search finds ranks
A search SHALL show the missing ranks whose name contains the text, ignoring case.

#### Scenario: Search for a rank
- **WHEN** the player types "artisan" with Artisan Engineering missing
- **THEN** the results include it
