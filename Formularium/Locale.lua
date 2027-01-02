local _, ns = ...

-- Every text of the addon that the game does not already supply in the player's language
ns.L = {
    SUMMARY = "%s: %s, %d recipes, %d with a known %s source (game build %s)",
    RELOAD_NEEDED = "%s: type /reload to see the unlearned recipes of %s.",

    RANK_NAME = "%s %s", -- the rank and the profession: "Expert Engineering"
    RANK_MAX_SKILL = "Raises your maximum skill to %d",
    REQUIRES = "Requires %s",
    LEVEL = "level %d",

    SOURCE = "Source:",
    REPUTATIONS = "Requires:", -- below it, one per line: "Argent Dawn - Honored"
    SHOW_ON_MAP = "Show on map",
    SHOW_ENTRANCE_ON_MAP = "Show the entrance on the map",
    SHOW_ZONE_ON_MAP = "Show the zone on the map",
    SHOW_TRAINER_ON_MAP = "Show the nearest trainer on the map",
    DROP_LEVEL = "mostly level %d", -- of the creatures that drop it
    DROP_LEVELS = "mostly level %d to %d",
    SOURCE_REQUIRES = "requires %s", -- a skill or an event
    SOURCE_MORE = "%d more",
    SOURCE_UNKNOWN_FOR_FACTION = "No source known for the %s",
    ITEM_SOURCE_UNKNOWN = "Where to get it is unknown",
    -- The game's own tooltip text, already translated
    TEACHING_ITEM = "%s (%d)", -- the item and the skill it needs
    SELLABLE = "Can be bought and sold on the auction house",
    NOT_SELLABLE = "Cannot be sold on the auction house",

    -- By source type in the data files. "other" has no label.
    SOURCE_TYPES = {
        trainer = "Trainer",
        vendor = "Vendor",
        drop = "Drop",
        zone = "Zone Drop", -- many creatures, all in one zone
        world = "Dropped by various creatures",
        object = "Found in",
        quest = "Quest",
        automatic = "Learned automatically",
    },
}
