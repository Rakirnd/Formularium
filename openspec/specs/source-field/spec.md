# source-field Specification

## Purpose

Tells players where they can get a recipe they have not learned, and says so plainly when it is not known.

## Requirements

### Requirement: Source field
The recipe view SHALL show a Source field for every unlearned recipe in the addon's data, and SHALL NOT show it for learned recipes.

#### Scenario: Known vendor
- **WHEN** a Horde character opens Mageweave Bandage (10840), not learned
- **THEN** the field shows the vendor Balai Lok'Wein, Dustwallow Marsh, 36.6, 30.6, and the price of 47 silver 64 copper

#### Scenario: Switching to a learned recipe
- **WHEN** the player then selects a learned recipe
- **THEN** the Source field disappears

### Requirement: Only usable sources are shown
The field SHALL show only sources that the player's faction can use.

#### Scenario: Vendors for both factions
- **WHEN** an Alliance character opens Mageweave Bandage
- **THEN** the field shows Deneb Walker and not Balai Lok'Wein

#### Scenario: Known only for the other faction
- **WHEN** a recipe's recorded sources all belong to the other faction
- **THEN** the field says that no source is known for the player's faction

### Requirement: Missing information is stated
The field SHALL say "Unknown" when no source is recorded, and SHALL leave out details that are not recorded instead of showing empty values.

#### Scenario: Nothing recorded
- **WHEN** a recipe has no recorded source and no teaching item
- **THEN** the field says "Unknown"

#### Scenario: Only the teaching item is known
- **WHEN** a recipe has a teaching item and no recorded source
- **THEN** the field names that item and its required skill, and says that where to get it is unknown

### Requirement: Price next to the teaching item
When one item teaches the recipe and every vendor the player can use asks for the same price, the price SHALL be shown once, after the name and skill of that item, and not at the vendors. When prices differ or one is unknown, or when several items teach the recipe, each price SHALL stay with its vendor. Prices of trainers and ranks SHALL stay with their source.

#### Scenario: One vendor
- **WHEN** Elixir of Nature Power is shown
- **THEN** the field shows "Recipe: Elixir of Nature Power (285), 180" and the icon of Merchant's Favor, and the vendor is shown without a price

#### Scenario: Different prices
- **WHEN** Greater Frenzy Potion is shown
- **THEN** Gorhak shows 15 and Molkar 60, each with the icon of the Carved Centaur Totem, and nothing is added to the name of the recipe item

### Requirement: Price in another currency
When a vendor wants a currency or items instead of money, the amount SHALL be shown with the icon of what is wanted, without its name. When the mouse is over the amount or the icon, the game's own tooltip of that currency or item SHALL be shown. The tooltip that lists all sources SHALL add the name. If the game does not know it, the price SHALL be left out.

#### Scenario: Malleable Essence of Nature
- **WHEN** Justice Leggings is shown, and the mouse is over its price
- **THEN** the price is 8 with an icon next to the plans, and the tooltip is that of Malleable Essence of Nature

#### Scenario: Merchant's Favor
- **WHEN** Elixir of Lesser Spirit is shown to a Horde character
- **THEN** the price next to the recipe item is 45 with the icon of Merchant's Favor

### Requirement: Required reputation
The reputations that a recipe needs SHALL be shown in a section "Requires:" below the "Source:" section and in the same style, one per line as "<faction> - <standing>". The sources SHALL NOT repeat them. If only one class can learn the recipe, the section SHALL name that class. When vendors ask for different reputations, each SHALL have its own line, with the vendor in brackets. Without a required reputation, there SHALL be no such section.

#### Scenario: One reputation for all vendors
- **WHEN** Enchant Bracer - Healing Power is shown
- **THEN** the section "Requires:" holds one line, "Argent Dawn - Revered", and no source names a reputation

#### Scenario: Vendors with different reputations
- **WHEN** Enchant Bracer - Lesser Healing Power is shown
- **THEN** the section holds "Magram Clan Centaur - Exalted (Gorhak)" and "Gelkis Clan Centaur - Honored (Molkar)"

#### Scenario: Only for one class
- **WHEN** Thistle Tea is shown
- **THEN** the section "Requires:" holds one line, "Rogue"

#### Scenario: No reputation needed
- **WHEN** Enchant Chest - Major Stamina is shown after a recipe that needs a reputation
- **THEN** there is no section "Requires:"

### Requirement: Required event
When a source is only there during an event, it SHALL name the event as the game does, like a required reputation. When nothing but the event is known, the source SHALL start with "Requires".

#### Scenario: Vendor of an event
- **WHEN** Egg Nog is shown to a Horde character
- **THEN** the source of Penney Copperpinch ends with "requires Feast of Winter Veil"

#### Scenario: Only the event is known
- **WHEN** a recipe is known to come from an event, but not from whom
- **THEN** the source says "Requires" and the name of the event, without a pin

### Requirement: Teaching item
When an item teaches the recipe, the field SHALL name it in the player's language, with the skill it needs in brackets on the same line.

#### Scenario: Recipe taught by a manual
- **WHEN** Mageweave Bandage is shown
- **THEN** the field shows "Manual: Mageweave Bandage (210)"

### Requirement: Links to items and currencies
When the mouse is over the name of a teaching item, the game's own tooltip of that item SHALL be shown. A Shift-click on a teaching item, or on a price in a currency or in items, SHALL put its link into the open chat, as everywhere in the game. Without an open chat, nothing SHALL be sent or opened.

#### Scenario: Link a recipe item
- **WHEN** the player types a message and Shift-clicks the plans in the source field
- **THEN** the link of the plans is added to the message

#### Scenario: Link a currency
- **WHEN** the player types a message and Shift-clicks a price in Merchant's Favor
- **THEN** the link of Merchant's Favor is added to the message, without the amount

### Requirement: Whether the recipe can be sold
Before the name of each item that teaches the recipe, the field SHALL show a golden gavel if the item can be sold on the auction house, or a gray gavel with a red slash if it cannot, because it binds when picked up. The tooltip of the icon SHALL say so. The text "Binds when picked up" SHALL NOT be shown.

#### Scenario: Binds on pickup
- **WHEN** Enchant Bracer - Healing Power is shown, and the mouse is over the gray gavel before the name of its formula
- **THEN** the tooltip says "Cannot be sold on the auction house"

#### Scenario: Can be sold
- **WHEN** Greater Arcane Elixir is shown, and the mouse is over the golden gavel before the name of its recipe item
- **THEN** the tooltip says "Can be bought and sold on the auction house"

#### Scenario: No teaching item
- **WHEN** a recipe is only taught by trainers
- **THEN** neither icon is shown

### Requirement: Long source lists stay readable
When a recipe has more sources than fit, the field SHALL show the first ones and say how many more there are, and SHALL list all of them in its tooltip.

#### Scenario: Many vendors
- **WHEN** a recipe has six usable sources and three fit
- **THEN** three are shown with "3 more", and the tooltip lists all six

### Requirement: Icon for sources with a location
Each shown source with coordinates, with a known trainer for the player's faction, or that stands for several vendors, or in a dungeon with a known entrance, in a zone that accepts map pins SHALL have a map pin icon. So SHALL a zone drop. Other sources SHALL have none.

#### Scenario: Trainer
- **WHEN** a recipe is taught by trainers without a recorded place
- **THEN** the source is shown without an icon

#### Scenario: Known trainers
- **WHEN** a recipe is taught by trainers whose places are recorded
- **THEN** the source shows its price and skill as before, with an icon, and its tooltip names the nearest trainer with its zone, and the others below

#### Scenario: Trainers of the other faction only
- **WHEN** all recorded trainers of a recipe belong to the other faction
- **THEN** the source is shown without an icon

### Requirement: Place in the tooltip of the pin
A source with a name and a pin SHALL leave out its zone and coordinates, to save room. The tooltip of this pin SHALL show the zone instead, or for a dungeon or raid its name and the zone of its entrance on one line, as in "Gnomeregan, Dun Morogh". No tooltip SHALL show coordinates (the user's decision, 2027-01-02): the pin on the map shows the spot. A source without a name or without a pin SHALL keep its zone in the text. The tooltip that lists all sources SHALL show their zones.

#### Scenario: Vendor with a pin
- **WHEN** Hot Smoked Bass is shown
- **THEN** the source reads "Vendor: Kelsey Yance", and the tooltip of its pin shows "Stranglethorn Vale"

#### Scenario: Drop that only names a dungeon
- **WHEN** Cloak of Earth and Sky is shown
- **THEN** the sources still read "Drop: Hyjal Summit" and "Drop: The Barrow Deeps"

### Requirement: Same first line for every pin
The tooltip of every pin SHALL start with "Show on map", in the gold of the game's headings.

#### Scenario: Vendors and trainers
- **WHEN** the mouse is over the pin of several vendors, or of trainers
- **THEN** the first line is "Show on map", as for any other source

### Requirement: Several vendors become one source
When the player can use several vendors with the same price and requirements, and all of them have a place, the field SHALL show them as one source, "Vendor", without a name. Its pin SHALL lead to the nearest one. The pin's tooltip SHALL name the nearest vendor with its zone, and below it the others, up to five in all. Vendors on another continent SHALL come last. The distances SHALL be worked out only when the pin is used. Otherwise each vendor SHALL stay a source of its own.

#### Scenario: Same price
- **WHEN** Enchant Bracer - Healing Power is shown to a Horde character in Eastern Plaguelands
- **THEN** one source reads "Vendor", and its pin leads to Quartermaster Miranda Breechlock. The tooltip also names Argent Quartermaster Hasana

#### Scenario: Different prices
- **WHEN** Greater Frenzy Potion is shown
- **THEN** Gorhak and Molkar stay two sources, each with its price (the user's decision, 2027-01-02)

#### Scenario: One vendor
- **WHEN** the player can use only one vendor
- **THEN** the source names that vendor

### Requirement: Several named trainers become one source
Several trainers that are recorded by name, such as the teachers of a specialization, SHALL be shown as one source, "Trainer", under the same rules as several vendors.

#### Scenario: Teachers of Goblin Engineering
- **WHEN** The Big One is shown
- **THEN** one source reads "Trainer", and its pin leads to the nearer of Nixx Sprocketspring and Vazario Linkgrease

### Requirement: Order of sources
The field SHALL list trainers first, then vendors, then quests, then all other sources. Within each of these, sources with coordinates or known trainers SHALL come first, then zone drops and those in dungeons with a known entrance, then the rest.

#### Scenario: Several types
- **WHEN** a recipe comes from a drop, a quest, a vendor and a trainer
- **THEN** the order is trainer, vendor, quest, drop

#### Scenario: Two vendors, one with coordinates
- **WHEN** a vendor without coordinates comes before one with coordinates in the data
- **THEN** the vendor with coordinates is shown first, with its icon

### Requirement: Recipes of the legendary questline
The six recipes for the ritual components of Elaren Stargrove, one each in Alchemy, Blacksmithing, Enchanting, Engineering, Leatherworking and Tailoring, SHALL name the Letter of Recommendation of their profession as the source and the legendary questline as what it requires, according to the user.

#### Scenario: Dark Iron Brazier
- **WHEN** Dark Iron Brazier is shown
- **THEN** the source is the quest "Letter of Recommendation: Blacksmithing", and says that it requires the legendary questline
