local addonName, ns = ...

local L = {
    SUMMARY = "%s: %s, %d recipes, %d with a known %s source (game build %s)",
}

-- True if a character of this faction ("Alliance" or "Horde") can use the source
local function IsForFaction(source, faction)
    return source.faction == "Both" or source.faction == faction
end

local function HasSourceFor(recipe, faction)
    if recipe.sources then
        for _, source in ipairs(recipe.sources) do
            if IsForFaction(source, faction) then
                return true
            end
        end
    end
    return false
end

-- Prints what the data files hold for the player's faction. The data is built only
-- for this command and not kept, so that it can be garbage collected afterwards.
SLASH_FORMULARIUM1 = "/formularium"
SLASH_FORMULARIUM2 = "/fm"
SlashCmdList.FORMULARIUM = function()
    local faction, factionName = UnitFactionGroup("player")
    for skillLineID, load in pairs(ns.DataLoaders) do
        local data = load()
        local recipes, sourced = 0, 0
        for _, recipe in pairs(data.recipes) do
            recipes = recipes + 1
            if HasSourceFor(recipe, faction) then
                sourced = sourced + 1
            end
        end
        print(L.SUMMARY:format(addonName, C_TradeSkillUI.GetTradeSkillDisplayName(skillLineID), recipes, sourced, factionName, data.build))
    end
end
