local _, ns = ...

-- Every text of the addon that the game does not already supply in the player's language
ns.L = {
    SUMMARY = "%s: %s, %d recipes, %d with a known %s source (game build %s)",
    RELOAD_NEEDED = "%s: type /reload to see the unlearned recipes of %s.",

    SOURCE = "Source:",
    SOURCE_MORE = "%d more",
    SOURCE_UNKNOWN_FOR_FACTION = "No source known for the %s",
    ITEM_SOURCE_UNKNOWN = "Where to get it is unknown",
    -- The game's own tooltip text, already translated
    REQUIRES_SKILL = ITEM_MIN_SKILL or "Requires %s (%d)",

    -- By source type in the data files. "other" has no label.
    SOURCE_TYPES = {
        trainer = "Trainer",
        vendor = "Vendor",
        drop = "Drop",
        world = "Dropped by various creatures",
        object = "Found in",
        quest = "Quest",
        automatic = "Learned automatically",
    },
}
