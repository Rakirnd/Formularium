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
