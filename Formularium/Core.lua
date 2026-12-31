local addonName, ns = ...

local function HasSourceFor(recipe, faction)
    if recipe.sources then
        for _, source in ipairs(recipe.sources) do
            if ns.IsForFaction(source, faction) then
                return true
            end
        end
    end
    return false
end

-- Prints what the data files hold for the character's professions and faction. The data is built only
-- for this command and not kept, so that it can be garbage collected afterwards.
SLASH_FORMULARIUM1 = "/formularium"
SLASH_FORMULARIUM2 = "/fm"
SlashCmdList.FORMULARIUM = function()
    local faction, factionName = UnitFactionGroup("player")
    for skillLineID, load in pairs(ns.DataLoaders) do
        if load then -- false: not one of the character's professions
            local data = load()
            local recipes, sourced = 0, 0
            for _, recipe in pairs(data.recipes) do
                if ns.IsForFaction(recipe, faction) then
                    recipes = recipes + 1
                    if HasSourceFor(recipe, faction) then
                        sourced = sourced + 1
                    end
                end
            end
            print(ns.L.SUMMARY:format(addonName, C_TradeSkillUI.GetTradeSkillDisplayName(skillLineID), recipes, sourced, factionName, data.build))
        end
    end
end
