# map-pin Specification

## Purpose

Lets the player see on the world map where a recipe can be obtained, with the game's own map pin.

## Requirements

### Requirement: Show a source on the map
Clicking the icon of a source SHALL open the world map on the source's zone and place the game's map pin at its coordinates.

#### Scenario: Vendor
- **WHEN** a Horde player clicks the icon of Balai Lok'Wein, outside combat
- **THEN** the map of Dustwallow Marsh opens with a pin at 36.6, 30.6

#### Scenario: The player already has a pin
- **WHEN** a pin is set elsewhere and the player clicks the icon
- **THEN** the new pin replaces it

### Requirement: Dungeon entrance
For a source in a dungeon or raid whose entrance is known, the pin SHALL be placed at the entrance, and the icon's tooltip SHALL say so. With several entrances, one of them SHALL be used.

#### Scenario: Boss in the Deadmines
- **WHEN** the player clicks the icon of a drop in the Deadmines, outside combat
- **THEN** the map of Westfall opens with a pin at the entrance

#### Scenario: Entrance not known
- **WHEN** a recipe drops in a dungeon whose entrance is not recorded
- **THEN** the source is shown without an icon

### Requirement: Zone drop
Clicking the icon of a zone drop SHALL open the map of that zone. It SHALL NOT set a map pin or change one that is set.

#### Scenario: Savory Deviate Delight
- **WHEN** the player clicks the icon of this recipe's zone drop, outside combat
- **THEN** the map of The Barrens opens, and a pin set earlier stays where it was

### Requirement: Combat
In combat, a click SHALL NOT try to open the map or change the pin, and SHALL show the game's message that this is not possible in combat.

#### Scenario: Click in combat
- **WHEN** the player clicks the icon in combat
- **THEN** the message appears, the pin stays as it was, and no error occurs

### Requirement: No cost while unused
The feature SHALL NOT register events or run code until a recipe with a location is shown or an icon is used.

#### Scenario: Window closed
- **WHEN** the professions window is closed
- **THEN** nothing of the feature runs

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
