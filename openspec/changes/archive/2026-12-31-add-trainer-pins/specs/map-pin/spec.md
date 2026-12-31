## ADDED Requirements

### Requirement: Nearest trainer
Clicking the icon of a source with several trainers SHALL show the nearest trainer who teaches the recipe and serves the player's faction. Trainers on the player's continent SHALL come before all others. When the player's position is not available, a trainer SHALL still be shown, in a capital city if one teaches the recipe.

#### Scenario: Trainer in the same city
- **WHEN** a Horde player in Orgrimmar clicks the icon of a recipe that a trainer in Orgrimmar teaches, outside combat
- **THEN** the map of Orgrimmar opens with a pin at that trainer

#### Scenario: Nearest trainer does not teach the recipe
- **WHEN** the nearest trainer of the profession does not teach the recipe
- **THEN** the pin shows the nearest one who does

#### Scenario: Trainers only on the other continent
- **WHEN** nobody on the player's continent teaches the recipe
- **THEN** the pin shows a trainer on the other continent

#### Scenario: The player has moved
- **WHEN** the player travels with the window open and clicks again
- **THEN** the trainer nearest to the new place is shown

### Requirement: Trainer inside a dungeon
A trainer inside a dungeon whose entrance is known SHALL be treated as standing at that entrance.

#### Scenario: Annora in Uldaman
- **WHEN** Annora is the nearest trainer for a recipe and the player clicks the icon, outside combat
- **THEN** the pin is placed at the entrance of Uldaman

### Requirement: Trainers in the tooltip
The tooltip of such an icon SHALL list the suitable trainers with their zones, nearest first. It SHALL show at most five and say how many more there are.

#### Scenario: Twelve trainers
- **WHEN** twelve trainers teach the recipe to the player's faction
- **THEN** the tooltip lists the five nearest and "7 more"
