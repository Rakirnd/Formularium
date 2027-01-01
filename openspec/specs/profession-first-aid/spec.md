# profession-first-aid Specification

## Purpose

What is special about First Aid in the addon. Everything else is in the shared specs.

## Requirements

### Requirement: Ranks of First Aid
The addon SHALL show that Expert First Aid is learned from a book that a vendor of the player's faction sells, and Artisan First Aid from the quest "Triage".

#### Scenario: Expert First Aid
- **WHEN** a player who lacks Expert First Aid selects it
- **THEN** the view shows the icon of the book and the vendor: Balai Lok'Wein for the Horde, Deneb Walker for the Alliance

#### Scenario: Artisan First Aid
- **WHEN** a player who lacks Artisan First Aid selects it
- **THEN** the source is the quest "Triage"

### Requirement: Bandages that do not exist
Crystal Infused Bandage and Dense Runecloth Bandage SHALL be hidden. They are in the game files, but not in the game, according to the user.

#### Scenario: Search for a hidden bandage
- **WHEN** the player searches for "dense runecloth"
- **THEN** Dense Runecloth Bandage is not found
